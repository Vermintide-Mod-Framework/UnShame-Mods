"""Ports the shipped mod's shading environment from its compiled bundle, as a source .shading_environment.

The shipped environment (environment/lotr_helms_deep) has the Keep's settings, and settings of the mod's own for the
storm, the inside of the fortress and the daybreak, which night_storm.lua blends to by their names. Its settings,
variables and textures are named by hashing the scripts' words, the template's variables and the game's textures.
The settings with the Keep's names have the same values as the Keep's environment, and its editor variables.

The mod's own settings have textures only the bundle has: their light probes and a colour grading map. A probe is a
cubemap compressed as BC6H, which is decoded and written as a float DDS file, as the game's own probes are kept, with
their texture settings. The colour grading map is kept as it is, with the game's colour grading settings.

A compiled shading environment is read as convert_environment.py reads Vermintide 1's: the layout is the same. An
empty texture is 0. A weight of 0 leaves a variable to the other settings when they blend.

Usage:
  port_environment.py <source dir> <Content dir> <SDK dir>
"""
import argparse, os, re, struct, sys

import bc6h

sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', '..', 'red_moon_inn', 'tools'))

import port_unit
import sjson
import vt1_bundles
from convert_environment import EDITOR_VARIABLES, NOT_IN_SOURCE, TEMPLATE, TYPES, Environment
from import_sdk_project import ASSETS_BUNDLE, MOD_DIR
from vt1_bundles import name_hash, name_hash32

SHIPPED = 'environment/lotr_helms_deep'
ENVIRONMENT = 'levels/the_last_stronghold/environment/the_last_stronghold'
KEEP = 'environment/honduras_keep_02'
TEXTURE_FOLDER = 'levels/the_last_stronghold/environment/textures'
# The game's texture settings for a float probe and for a colour grading map
PROBE_SETTINGS = 'environment/textures/probes/weave_probes/beast_world_bake_result_beast_specular'
COLOR_GRADING_SETTINGS = 'environment/textures/color_grading_honduras_sharp_02'
# A DDS file's cubemap faces and volume, in its caps2
CUBEMAP, VOLUME = 0xfe00, 0x200000
BC6H_UF16 = 95


def float_cubemap(dds):
    """A BC6H cubemap with a DX10 header as a float DDS file of half floats (A16B16G16R16F), as the game's probes: the
    same header as theirs, then each face with its mips, from the largest."""
    height, width = struct.unpack_from('<II', dds, 12)
    mips = max(1, struct.unpack_from('<I', dds, 28)[0])
    pos, out = 148, bytearray()

    for _ in range(6):
        w, h = width, height

        for _ in range(mips):
            size = max(1, (w + 3) // 4) * max(1, (h + 3) // 4) * 16
            for row in bc6h.decode(dds[pos:pos + size], w, h):
                for r, g, b in row:
                    out += struct.pack('<4H', r, g, b, 0x3c00)
            pos += size
            w, h = max(1, w // 2), max(1, h // 2)

    header = struct.pack('<4s31I', b'DDS ', 124, 0x21007 if mips > 1 else 0x1007, height, width, width * 8, 0, mips,
                         *[0] * 11, 32, 0x41, 113, 18, 0xffff, 0xffff, 0xffff, 0xffff, 0x1008, CUBEMAP, 0, 0, 0)
    return header + bytes(out)


def port_texture(content_dir, dds, name):
    """Writes a texture of the bundle that the environment uses. Returns its resource, or None for a kind that isn't
    ported."""
    caps2 = struct.unpack_from('<I', dds, 112)[0]
    resource = '%s/%s' % (TEXTURE_FOLDER, name)

    if caps2 == CUBEMAP and dds[84:88] == b'DX10' and struct.unpack_from('<I', dds, 128)[0] == BC6H_UF16:
        dds, settings = float_cubemap(dds), PROBE_SETTINGS
    elif caps2 == VOLUME and dds[84:88] == b'\0\0\0\0':
        height, width, _, depth = struct.unpack_from('<4I', dds, 12)
        dds, settings = dds[:128 + width * height * depth * 4], COLOR_GRADING_SETTINGS
    else:
        return None

    texture = sjson.loads(open(os.path.join(content_dir, settings + '.texture'), encoding='utf-8').read())
    texture['common']['input']['filename'] = resource
    os.makedirs(os.path.join(MOD_DIR, TEXTURE_FOLDER), exist_ok=True)

    with open(os.path.join(MOD_DIR, resource + '.dds'), 'wb') as f:
        f.write(dds)

    port_unit.write(os.path.join(MOD_DIR, resource + '.texture'), sjson.dumps(texture))
    return resource


def texture_names(content_dir, sdk_dir):
    """The game's textures and the SDK's, by the hash of their names."""
    names = {}

    for root, prefix in ((content_dir, ''), (os.path.join(sdk_dir, 'sdk', 'core'), 'core/')):
        for folder, _, files in os.walk(root):
            for f in files:
                if f.endswith('.texture'):
                    name = prefix + os.path.relpath(os.path.join(folder, f), root).replace(os.sep, '/')[:-len('.texture')]
                    names[name_hash(name)] = name

    return names


def script_words(source):
    words = set()

    for root, _, files in os.walk(os.path.join(source, 'scripts')):
        for f in files:
            words.update(re.findall(r'\b\w+\b', open(os.path.join(root, f), encoding='utf-8').read()))

    return words


def port(source, content_dir, sdk_dir):
    data = next(variants[0] for type_hash, name, variants in
                vt1_bundles.resources(os.path.join(source, ASSETS_BUNDLE))
                if type_hash == name_hash('shading_environment') and name == name_hash(SHIPPED))
    environment = Environment(data)
    template = sjson.loads(open(os.path.join(sdk_dir, 'sdk', TEMPLATE), encoding='utf-8').read())['variables']
    keep = sjson.loads(open(os.path.join(content_dir, KEEP + '.shading_environment'), encoding='utf-8').read())['settings']
    variable_names = {name_hash32(n): n for n in template}
    setting_names = {name_hash32(n): n for n in list(keep) + list(script_words(source))}
    textures = texture_names(content_dir, sdk_dir)
    bundle_textures = {name: variants[0] for type_hash, name, variants in
                       vt1_bundles.resources(os.path.join(source, ASSETS_BUNDLE)) if type_hash == name_hash('texture')}
    settings, report = {}, []

    for name_h, values, weights in environment.settings:
        setting = setting_names.get(name_h, '%08x' % name_h)
        variables, variable_weights = {}, {}

        for (type_id, _, variable_h, offset), weight in zip(environment.variables, weights):
            name = variable_names.get(variable_h)

            if name is None or name in NOT_IN_SOURCE:
                continue

            size = TYPES[type_id][0]
            raw = values[offset:offset + size]

            if type_id == 10:
                texture = struct.unpack_from('<Q', raw)[0]
                value = '' if texture == 0 else textures.get(texture)

                if value is None and texture in bundle_textures:
                    value = port_texture(content_dir, bundle_textures[texture], '%s_%08x' % (name, texture >> 32))
                    textures[texture] = value

                if value is None:
                    report.append('Setting %s: texture %016x of %s is not the game\'s, the template\'s is used' % (
                        setting, texture, name))
                    value = template[name].get('value', '')
            elif type_id == 11:
                value = int(round(struct.unpack('<f', raw)[0]))
            else:
                value = [float('%.7g' % x) for x in struct.unpack('<%df' % (size // 4), raw)]
                value = value[0] if type_id == 0 else value

            variables[name] = value

            if weight == 0:
                variable_weights[name] = 0

        editor_variables = keep[setting]['editor_variables'] if setting in keep else dict(EDITOR_VARIABLES)
        settings[setting] = {'editor_variables': editor_variables, 'variable_weights': variable_weights,
                             'variables': variables}

    port_unit.write(os.path.join(MOD_DIR, ENVIRONMENT + '.shading_environment'),
                    sjson.dumps({'settings': settings, 'template': TEMPLATE}))
    report.append('%d settings: %s' % (len(settings), ', '.join(sorted(settings))))
    return report


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('source', help='the folder with the SDK project and the shipped mod')
    parser.add_argument('content', help='the Modding Tools Content folder')
    parser.add_argument('sdk', help='the Modding Tools folder, which has sdk/core')
    args = parser.parse_args()

    for line in port(args.source, args.content, args.sdk):
        print(line)


if __name__ == '__main__':
    main()
