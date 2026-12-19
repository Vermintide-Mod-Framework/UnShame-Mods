import argparse, copy, os, re, struct

import compiled_flow
import sjson
import vt1_bundles
from vt1_bundles import name_hash, name_hash32

# Converts Vermintide 1's inn environment (environment/red_moon_inn, a compiled shading environment) to a source
# .shading_environment for Vermintide 2, made from Vermintide 2's outdoor template.
#
# A compiled shading environment is:
#   a version, the template's name (64 bit hash) and the number of variables
#   for each variable: its type, a count, its name (32 bit hash) and where its value is in a setting's values
#   the number of settings, and for each: its name (32 bit hash), the size of its values, the values, and a weight for
#   each variable (0 when the setting leaves that variable to the others)
#   then a table for the shaders, which the source doesn't have
# A resource's value is its name's 64 bit hash and 8 more bytes. An integer's value is stored as a float.
#
# Variables the template doesn't have are left out and listed in the report, unless Vermintide 2 only renamed them.
#
# Usage:
#   convert_environment.py <Vermintide 1 dir> <Content dir> <SDK dir> <vt1 strings file> <out .shading_environment> <out report>

INN_PACKAGE = 'resource_packages/levels/inn'
ENVIRONMENT = 'environment/red_moon_inn'
TEMPLATE = 'core/stingray_renderer/environments/outdoor.shading_environment_template'

# Bytes of a value of each type, and the template's name for the type
TYPES = {0: (4, 'scalar'), 1: (8, 'vector2'), 2: (12, 'vector3'), 3: (16, 'vector4'), 4: (64, 'matrix4x4'),
         6: (32, 'vector2_array'), 10: (16, 'resource'), 11: (4, 'integer')}

# Variables Vermintide 2 renamed
RENAMED = {
    'light_shaft_enabled': 'light_shafts_enabled',
    'light_shaft_settings': 'light_shafts_settings',
    'light_shaft_weigth': 'light_shafts_weigth',
}

# Textures of the inn's that are taken from Vermintide 1's bundle where Vermintide 2 doesn't have them, and the folder of the
# mod they are written to, by their resource name. The global probes give the ambient light and reflections, and the inn's
# ambient_tint is set for the inn's own. They are 8 bit cubemaps encoded as RGBM, as Vermintide 2's default probes, whose
# texture settings they get (and global_probe_rgbm_encoded is left at the template's 1).
PORTED_TEXTURES = {'global_diffuse_map', 'global_specular_map'}
TEXTURE_FOLDER = 'levels/red_moon_inn/environment/textures'
PROBE_TEXTURE = '''common = {
	input = {
		filename = "%s"
	}
	output = {
		apply_processing = false
		category = "texture_categories/cubemap_probes"
		cut_alpha_threshold = 0.5
		enable_cut_alpha_threshold = false
		format = "A8R8G8B8"
		mipmap_filter = "box"
		mipmap_filter_wrap_mode = "mirror"
		mipmap_keep_original = false
		mipmap_num_largest_steps_to_discard = 0
		mipmap_num_smallest_steps_to_discard = 0
		resident_mips = 0
		srgb = true
		streamable = false
	}
}
'''

# Vermintide 1's sky texture is RGBM, 8 bits a channel, as its probes are. Vermintide 2's sky shader reads its texture as
# colour, so the sky is decoded to 16 bit floats, with Vermintide 2's rgbm_decode (common.shader_source): (6 * rgb * a)^2.
# Its settings are those of Vermintide 2's skies (environment/textures/skydome_military), in that format.
SKYDOME_MAP = 'skydome_map'
SKY_TEXTURE = PROBE_TEXTURE.replace('cubemap_probes', 'skydome_hdr').replace('"box"', '"kaiser"').replace(
    'A8R8G8B8', 'R16G16B16A16F').replace('srgb = true', 'srgb = false')
DDS_FLOAT16 = 10


def decode_sky(dds):
    """A DDS of R16G16B16A16 floats from Vermintide 1's sky: a DDS of 8 bit BGRA, RGBM, one mip."""
    height, width = struct.unpack_from('<II', dds, 12)
    pixels = dds[128:128 + width * height * 4]
    out = bytearray(width * height * 8)
    pack = struct.Struct('<4e').pack_into

    for k in range(width * height):
        b, g, r, a = pixels[4 * k:4 * k + 4]
        m = 6 * a / (255 * 255)
        pack(out, 8 * k, (r * m) ** 2, (g * m) ** 2, (b * m) ** 2, 1)

    header = bytearray(148)
    struct.pack_into('<4s7I', header, 0, b'DDS ', 124, 0x1007, height, width, width * 8, 0, 1)
    struct.pack_into('<2I4s', header, 76, 32, 4, b'DX10')
    struct.pack_into('<I', header, 108, 0x1000)
    struct.pack_into('<5I', header, 128, DDS_FLOAT16, 3, 0, 1, 0)
    return bytes(header) + bytes(out)


# Vermintide 2's remakes of Vermintide 1's levels (Back to Ubersreik: environment/holly_cemetery_01 and
# holly_forest_ambush_01) keep Vermintide 1's sun and sky at the same scale, but have their own camera, fog and ambient
# light: an exposure of 0.045 that the new eye adaptation holds in a narrow range, where Vermintide 1 has 0.2 to 0.5 and lets
# it range from 0.01 to 30; two height fogs with a fog colour 20 to 60 times as bright as Vermintide 1's and no volumetric
# extinction; and an ambient tint about 3 times Vermintide 1's. A level converted with a remake (--remake) takes these from
# its default setting.
REMAKE_VARIABLES = [
    'ambient_tint', 'ambient_tint_top', 'bloom_lens_dirt_amount', 'bloom_threshold_offset_falloff', 'emissive_intensity',
    'emissive_particle_intensity', 'exposure', 'eye_adaptation_enabled', 'eye_adaptation_speed_min_max',
    'eye_adaptation_use_new', 'eye_intensity', 'fog0_settings', 'fog1_settings', 'skydome_fog_height_falloff',
    'volumetric_ambient_multiplier', 'volumetric_distance', 'volumetric_extinction', 'volumetric_global_light_multiplier',
    'volumetric_local_light_multiplier', 'volumetric_phase',
]
# The setting that fades the screen to black, which keeps its own
NOT_REMADE = {'death_zone'}

# Settings Vermintide 2's game looks for that Vermintide 1's inn doesn't have, and the inn's setting that is copied for them.
# An end zone blends the level's environment to waystone_environment_01 when it opens.
ADDED_SETTINGS = {'waystone_environment_01': 'default'}

# The look of being inside the Bridge of Shadows: the variables the keep's waystone_environment_01 changes from its default,
# but for the keep's own light, sky and fog. The inn's waystone_environment_01 takes the keep's values for them.
KEEP_ENVIRONMENT = 'environment/honduras_keep_02.shading_environment'
WAYSTONE_EFFECTS = ['bloom_lens_dirt_amount', 'bloom_threshold_offset_falloff', 'color_grading_map', 'dof_enabled',
                    'dof_focal_distance', 'dof_focal_far_scale', 'dof_focal_region', 'dof_focal_region_end',
                    'dof_focal_region_start', 'global_lens_dirt_map', 'lens_quality_properties', 'motion_blur_amount',
                    'vignette_scale_falloff_opacity']

# The editor's own settings of each setting, which the compiled environment doesn't keep: those of Vermintide 2's keep
EDITOR_VARIABLES = {
    'shadow_slice_depth_ranges': [0, 80, 0.4],
    'sun_shadow_slice_depth_ranges': [0, 15, 0.202],
}

# Variables the editor works out from the editor variables above, which source files have in metres while Vermintide 1's
# compiled environment has them in other units: the keep's values, which go with the editor variables above
WORKED_OUT = {
    'sun_shadow_slice_depth_ranges': [0, 0.956971, 0.956971, 2.41255, 2.41255, 5.61306, 5.61306, 14.9202],
}

# Vermintide 1's fog is fog by distance, from fog_depth_range.x to .y metres, in fog_color. Vermintide 2's is volumetric: the
# fog_color is its albedo, and how thick it is comes from volumetric_extinction (per metre) and two height fogs, all 0 by
# default, which is no fog. The inn's fog is given as volumetric_extinction: Vermintide 2's fog grows exponentially where
# Vermintide 1's grows linearly, so it is made 95% thick (exp(-3)) where Vermintide 1's is all fog, 3 / fog_depth_range.y.
# The inn's height fog starts at z 0, below its floors, and is left out.
FOG_THICKNESS_AT_END = 3

# How much brighter the inn is made than Vermintide 1's exposure gives. With eye adaptation on, exposure is the grey the
# eye adapts to, so a higher one makes the whole level brighter.
EXPOSURE_SCALE = 1.15

# Variables the engine works out while running, which source files don't have
NOT_IN_SOURCE ={'sun_world_to_shadow_slice0', 'sun_world_to_shadow_slice1', 'sun_world_to_shadow_slice2', 'sun_world_to_shadow_slice3'}


def _float(x):
    """A float of the compiled environment, written with the 7 digits a 32 bit float has."""
    return float('%.7g' % x)


def read_names(content_dir, sdk_dir, strings_path):
    """{hash64: name} of textures Vermintide 2 has, and {hash32: word} and {hash64: string} from both games."""
    textures = {}

    for root, prefix in ((content_dir, ''), (os.path.join(sdk_dir, 'sdk', 'core'), 'core/')):
        for folder, _, files in os.walk(root):
            for f in files:
                if f.endswith('.texture'):
                    rel = os.path.relpath(os.path.join(folder, f), root).replace(os.sep, '/')
                    textures[name_hash(prefix + rel[:-len('.texture')])] = prefix + rel[:-len('.texture')]

    words, strings = {}, {}

    for line in open(strings_path, encoding='utf8'):
        h, s = line.rstrip('\n').split(' ', 1)
        strings[int(h, 16)] = s
        words.setdefault(int(h, 16) >> 32, s)

    return textures, words, strings


class Environment:

    def __init__(self, data):
        self.version, self.template, count = struct.unpack_from('<IQI', data, 0)
        self.variables = [struct.unpack_from('<4I', data, 16 + 16 * k) for k in range(count)]
        pos = 16 + 16 * count
        self.settings = []
        setting_count = struct.unpack_from('<I', data, pos)[0]
        pos += 4

        for _ in range(setting_count):
            name, size = struct.unpack_from('<2I', data, pos)
            values = data[pos + 8:pos + 8 + size]
            pos += 8 + size
            weight_count = struct.unpack_from('<I', data, pos)[0]
            weights = struct.unpack_from('<%df' % weight_count, data, pos + 4)
            pos += 4 + 4 * weight_count
            self.settings.append((name, values, weights))


def apply_remake(settings, content_dir, remake, report):
    """Gives each setting but the death zone's the camera, fog and ambient light of a Vermintide 2 remake's default setting,
    with Vermintide 1's fog colour made as bright as the remake's."""
    other = sjson.loads(open(os.path.join(content_dir, remake + '.shading_environment'), encoding='utf8').read())
    source = other['settings']['default']['variables']
    fog_brightness = sum(source['fog_color']) / 3

    for name, setting in settings.items():
        if name in NOT_REMADE:
            continue

        variables = setting['variables']

        # The remake's fog replaces Vermintide 1's. Its height fogs end above the buildings, so the sky shows through.
        # Uniform fog (volumetric_extinction) would also cover the sky, so Vermintide 1's is not kept.
        for k in REMAKE_VARIABLES:
            if k in source:
                variables[k] = copy.deepcopy(source[k])

        fog = variables.get('fog_color')

        if fog and sum(fog) > 0:
            scale = fog_brightness / (sum(fog) / 3)
            variables['fog_color'] = [_float(c * scale) for c in fog]

    report.append('The settings but %s have the camera, fog and ambient light of %s\'s default setting, with their own fog '
                  'colour made as bright as its: %s.' % (
                      ', '.join(sorted(NOT_REMADE)), remake, ', '.join(REMAKE_VARIABLES)))


def flow_strings(vt1_dir, package, vt1_level):
    """The strings a level's flow starts with: the values set on its nodes, such as the names of the environment
    settings it blends to, which Vermintide 1's strings may not have."""
    flow = compiled_flow.Flow(compiled_flow.level_data(vt1_dir, package, vt1_level))
    out = set()

    # A string can follow a number with no zero between them (" Ashipyard_burning_1" after 10.0), so each tail of a
    # run of printable bytes is taken: only those whose hash is a setting's are used
    for run in re.findall(rb'[ -~]{3,}', flow.memory):
        out.update(run[k:].decode() for k in range(len(run) - 2))

    return out


def convert(vt1_dir, content_dir, sdk_dir, strings_path, package=INN_PACKAGE, environment=ENVIRONMENT,
            texture_folder=TEXTURE_FOLDER, remake=None, vt1_level=None):
    """The inn's brighter exposure and its look in the Bridge of Shadows are for the inn's package only. vt1_level is
    the level that uses the environment: the settings its flow blends to are named from its flow."""
    inn = package == INN_PACKAGE
    data, source = vt1_bundles.newest_resource(os.path.join(vt1_dir, 'bundle'), '%016x' % name_hash(package),
                                               environment, 'shading_environment')
    env = Environment(data)
    template = sjson.loads(open(os.path.join(sdk_dir, 'sdk', TEMPLATE), encoding='utf8').read())['variables']
    textures, words, strings = read_names(content_dir, sdk_dir, strings_path)
    words.update({name_hash32(n): n for n in template})

    if vt1_level:
        for s in flow_strings(vt1_dir, package, vt1_level):
            words.setdefault(name_hash32(s), s)

    report = ['%s: what the conversion left out' % environment, '',
              'From %s, %s in %s.' % (environment, os.path.basename(source), package), '']
    left_out, missing_textures = set(), set()
    ported = {}
    settings = {}

    for name_h, values, weights in env.settings:
        setting = words.get(name_h, '%08x' % name_h)
        variables, variable_weights = {}, {}

        for (type_id, _, var_h, offset), weight in zip(env.variables, weights):
            vt1_name = words.get(var_h, '%08x' % var_h)
            name = RENAMED.get(vt1_name, vt1_name)

            if name in NOT_IN_SOURCE:
                continue

            if name == 'fog_depth_range':
                start, end = struct.unpack_from('<2f', values, offset)
                variables['volumetric_extinction'] = _float(FOG_THICKNESS_AT_END / end) if end > 0 else 0

                if weight == 0:
                    variable_weights['volumetric_extinction'] = 0

                continue

            if name not in template:
                left_out.add(vt1_name)
                continue

            size, _ = TYPES[type_id]
            raw = values[offset:offset + size]

            if type_id == 10:
                h = struct.unpack_from('<Q', raw)[0]
                value = textures.get(h)

                if value is None and (name in PORTED_TEXTURES or name == SKYDOME_MAP):
                    value = '%s/%s_%08x' % (texture_folder, name, h >> 32)
                    ported[value] = h
                elif value is None:
                    missing_textures.add((name, strings.get(h, '%016x' % h)))
                    value = template[name].get('value', '')
            elif type_id == 11:
                value = int(round(struct.unpack('<f', raw)[0]))
            elif name in WORKED_OUT:
                value = list(WORKED_OUT[name])
            else:
                value = [_float(x) for x in struct.unpack('<%df' % (size // 4), raw)]
                value = value[0] if type_id == 0 else value

            if name == 'exposure' and inn:
                value = _float(value * EXPOSURE_SCALE)

            variables[name] = value

            if weight == 0:
                variable_weights[name] = 0

        settings[setting] = {
            'editor_variables': dict(EDITOR_VARIABLES),
            'variable_weights': variable_weights,
            'variables': variables,
        }

    if inn:
        for added, copied in ADDED_SETTINGS.items():
            if added not in settings:
                settings[added] = copy.deepcopy(settings[copied])
                report.append('Setting %s, which Vermintide 2 looks for, is a copy of %s.' % (added, copied))

        keep = sjson.loads(open(os.path.join(content_dir, KEEP_ENVIRONMENT), encoding='utf8').read())
        keep_waystone = keep['settings']['waystone_environment_01']['variables']

        for name in WAYSTONE_EFFECTS:
            settings['waystone_environment_01']['variables'][name] = keep_waystone[name]

        report.append('Setting waystone_environment_01 has the keep\'s look of the Bridge of Shadows: %s.' % ', '.join(WAYSTONE_EFFECTS))

    if remake:
        apply_remake(settings, content_dir, remake, report)

    for old, new in sorted(RENAMED.items()):
        report.append('%s is %s in Vermintide 2.' % (old, new))

    for name in sorted(WORKED_OUT):
        report.append('%s is the keep\'s: Vermintide 1 has it in other units.' % name)

    report.append('%s are left to the engine, which works them out.' % ', '.join(sorted(NOT_IN_SOURCE)))
    report.append('fog_depth_range is volumetric_extinction = %g / its end: Vermintide 2\'s fog is exponential, and is made '
                  '95%% thick where Vermintide 1\'s linear fog is all fog.' % FOG_THICKNESS_AT_END)

    report.append('')
    report.append('Variables Vermintide 2\'s template doesn\'t have (left out):')
    report.extend('  ' + n for n in sorted(left_out))
    report.append('')
    report.append('Textures Vermintide 2 doesn\'t have (the template\'s default is used):')
    report.extend('  %s: %s' % kv for kv in sorted(missing_textures))
    report.append('')
    report.append('Textures taken from Vermintide 1:')
    report.extend('  %s (%016x)' % (resource, h) for resource, h in sorted(ported.items()))

    # The newest version of each ported texture, from the inn's bundle and its patches: a DDS file as it is
    wanted = {h: resource for resource, h in ported.items()}
    dds = {}

    for path in vt1_bundles.bundle_files(os.path.join(vt1_dir, 'bundle'), '%016x' % name_hash(package)):
        for type_h, name_h, variants in vt1_bundles.resources(path):
            if type_h == name_hash('texture') and name_h in wanted and variants:
                dds[wanted[name_h]] = variants[0]

    return {'settings': settings, 'template': TEMPLATE}, dds, '\n'.join(report) + '\n'


def main():
    parser = argparse.ArgumentParser(description='Converts an environment of Vermintide 1, the inn\'s by default, to a '
                                                 'Vermintide 2 source environment.')
    parser.add_argument('vt1_dir')
    parser.add_argument('content_dir')
    parser.add_argument('sdk_dir')
    parser.add_argument('strings')
    parser.add_argument('environment', help='the .shading_environment to write')
    parser.add_argument('report', help='the report of what was left out, to write')
    parser.add_argument('--mod-dir', default='..', help='the mod\'s folder, where textures taken from Vermintide 1 are written')
    parser.add_argument('--package', default=INN_PACKAGE, help='the package of Vermintide 1 that has the environment')
    parser.add_argument('--vt1-environment', default=ENVIRONMENT, help='the environment of the package to convert')
    parser.add_argument('--texture-folder', default=TEXTURE_FOLDER, help='the resource folder for textures taken from Vermintide 1')
    parser.add_argument('--remake', help='a Vermintide 2 remake\'s environment (as environment/holly_cemetery_01) to take '
                                         'the camera, fog and ambient light from')
    parser.add_argument('--vt1-level', help='the level of the package that uses the environment (as '
                                            'levels/docks_short_level/world), to name the settings its flow blends to')
    args = parser.parse_args()

    environment, dds, report = convert(args.vt1_dir, args.content_dir, args.sdk_dir, args.strings, args.package,
                                       args.vt1_environment, args.texture_folder, args.remake, args.vt1_level)
    os.makedirs(os.path.dirname(os.path.abspath(args.environment)), exist_ok=True)

    with open(args.environment, 'w', encoding='utf8', newline='\n') as f:
        f.write(sjson.dumps(environment))

    for resource, data in dds.items():
        path = os.path.join(args.mod_dir, resource)
        os.makedirs(os.path.dirname(path), exist_ok=True)
        sky = os.path.basename(resource).startswith(SKYDOME_MAP)

        with open(path + '.dds', 'wb') as f:
            f.write(decode_sky(data) if sky else data)

        with open(path + '.texture', 'w', encoding='utf8', newline='\n') as f:
            f.write((SKY_TEXTURE if sky else PROBE_TEXTURE) % resource)

    with open(args.report, 'w', encoding='utf8', newline='\n') as f:
        f.write(report)

    print(report)


if __name__ == '__main__':
    main()
