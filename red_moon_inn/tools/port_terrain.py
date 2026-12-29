"""Ports a terrain of a level of Vermintide 1 as a terrain unit of Vermintide 2: <name>.unit, .bsi and .physics, its
heightmap and material blend map (raw images, with their .texture), and its material, with the textures Vermintide 2
doesn't have.

A compiled terrain unit of either game has its terrain after the unit's node: half its size along x and y, half its height
range, 1, the length of its samples, and the samples, 4 bytes each: the height, from 0 to 65535 less 32768, and the index of
the physics material of the two triangles of the cell. The heights are above the unit's place. After the samples are the
number of rows and of columns, the height of a step (the height range / 65535) and the size of a cell. This was found by
compiling Vermintide 2's terrain units with the SDK and comparing them with their source. Vermintide 1's samples are rows
along y and columns along x: with them so, 366 of Well Watch's units stand on the terrain within 10 cm, and at most 98 with
them turned or flipped.

Vermintide 1 spans the size with the samples, a cell being size / (samples - 1); Vermintide 2 divides it into as many cells
as samples. The Vermintide 2 terrain is made a cell larger, and its node moved half a cell, so that its samples are where
Vermintide 1's are.

The blend map is Vermintide 1's own, a texture that the end of the compiled terrain unit names. Its bytes are blue, green, red
and alpha. Vermintide 2's raw blend maps are in the same order, though their .texture calls them R8G8B8A8: this was found by
decoding a compiled one. The alpha is left at 0, as in Vermintide 2's own terrains. The cells' physics materials are the red,
green and blue layers and the base, in that order.

The material is Vermintide 2's shaders/honduras_terrain_3_blend_simple. It blends the layers with the same formula as
Vermintide 1's terrain shaders: a layer shows first where the base is low, as between cobblestones. It reads the heights
from the same texture, with the red, green and blue layers' in those channels and the base's in the alpha. Vermintide 1's
textures of the layers' metalness and ambient occlusion are left out, as the shader has no slots for them.

In one of Vermintide 1's two terrain shaders the blue layer is water: the ground under it, smooth, darker and partly
metallic. Vermintide 2's shader can't make one layer metallic, so the blue layer gets a darkened copy of the base's texture.

Usage:
  port_terrain.py <Vermintide 1 dir> <Content dir> <package> <terrain unit hash> <mod dir> <resource folder> <name>
"""
import argparse, functools, os, struct, zlib

import convert_level
import port_unit
import sjson
import vt1_bundles
from vt1_bundles import name_hash, name_hash32

PARENT = 'shaders/honduras_terrain_3_blend_simple'

# Vermintide 1's terrain shader whose blue layer is water. It is 0.7 metallic, which leaves 0.3 of the ground's color.
WATER_PARENT = 0xcd3f515bdd8a1664
WATER_BRIGHTNESS = 0.3

# What the files of a kind of texture end with, where the game's own texture of the slot ends with something else
KINDS = {'height': 'hm'}

BASE_COLOR_SLOT = 'texture_map_6d5b9f11'
BLUE_COLOR_SLOT = 'texture_map_26f3387c'

# Vermintide 2's terrain shader has Vermintide 1's material variables, under the same names
UV_TILE = 'material_variable'
SCALARS = [
    'material_variable_db04c364',  # Red Sharpness
    'material_variable_2768b54a',  # Green Sharpness
    'material_variable_0e94d982',  # Blue Sharpness
    'material_variable_f473fe5f',  # Roughness
]

# The names of the surfaces that Vermintide 1's terrains give their layers
SURFACES = {name_hash32(name): name for name in (
    'dirt', 'forest_grass', 'grass', 'mud', 'snow', 'stone', 'stone_dirt', 'stone_wet', 'water')}


def read_terrain(data):
    """(half size x, half size y, half height, rows, columns, [height 0..65535], [physics material index]). The terrain's
    corner is at minus half its size."""
    corner_x, corner_y, half_height = struct.unpack_from('<3f', data, 0xf4)
    half_x, half_y = -corner_x, -corner_y
    length = struct.unpack_from('<I', data, 0x104)[0]
    count = length // 4
    samples = [struct.unpack_from('<hBB', data, 0x108 + 4 * k) for k in range(count)]
    _, rows, columns, step, cell, _ = struct.unpack_from('<IIIfff', data, 0x108 + length)

    if rows * columns != count:
        raise ValueError('%d samples for %d rows of %d' % (count, rows, columns))

    return half_x, half_y, half_height, rows, columns, [s[0] + 32768 for s in samples], [s[1] for s in samples]


def read_material(data):
    """(parent hash, [(slot hash32, texture hash)], {Vermintide 2's variable: (type, value)})."""
    parent, textures, _, old_variables = port_unit.read_material(data)
    values = {name_h: floats for name_h, _, floats in old_variables}
    variables = {}

    if name_hash32(UV_TILE) in values:
        variables[UV_TILE] = ('vector2', values[name_hash32(UV_TILE)])

    for name in SCALARS:
        if name_hash32(name) in values:
            variables[name] = ('scalar', values[name_hash32(name)][0])

    return parent, textures, variables


@functools.lru_cache(maxsize=1)
def read_bundle(vt1_dir, package):
    """{type hash: {name hash: data}} of the newest units, materials and textures in a package's bundle and its patches."""
    found = {name_hash(type_name): {} for type_name in ('unit', 'material', 'texture')}

    for path in vt1_bundles.bundle_files(os.path.join(vt1_dir, 'bundle'), '%016x' % name_hash(package)):
        for t, n, variants in vt1_bundles.resources(path):
            if t in found and variants and variants[0]:
                found[t][n] = variants[0]

    return found


def bundle_resources(vt1_dir, package, type_name):
    """{name hash: data} of the newest resources of a type in a package's bundle and its patches."""
    return read_bundle(vt1_dir, package)[name_hash(type_name)]


def read_blend_map(vt1_dir, package, tail, rows, columns):
    """The bytes of the blend map, blue, green, red and alpha, from the texture that the terrain unit names after its
    samples. The alpha is 0."""
    textures = bundle_resources(vt1_dir, package, 'texture')

    for k in range(len(tail) - 7):
        texture = textures.get(struct.unpack_from('<Q', tail, k)[0])

        if texture and struct.unpack_from('<II', texture, 12) == (rows, columns) and struct.unpack_from('<I', texture, 88)[0] == 32:
            pixels = bytearray(texture[128:128 + 4 * rows * columns])
            pixels[3::4] = bytes(rows * columns)
            return bytes(pixels)

    raise ValueError('the terrain has no blend map')


def read_surfaces(tail):
    """{layer: surface name}, from the list of the red, green and blue layers' and the base's after the samples."""
    k = tail.index(struct.pack('<I', name_hash32('surface_material'))) + 4
    red, green, blue, base = (SURFACES[h] for h in struct.unpack_from('<4I', tail, k))
    return {'alpha': 'dirt', 'base': base, 'blue': blue, 'green': green, 'red': red}


def darkened(dds, brightness):
    """A DXT1 DDS file of an sRGB texture, with this part of its brightness."""
    if dds[84:88] != b'DXT1':
        raise ValueError('only DXT1 textures can be darkened')

    scale = brightness ** (1 / 2.2)
    out = bytearray(dds)

    def darker(color):
        return round((color >> 11) * scale) << 11 | round((color >> 5 & 63) * scale) << 5 | round((color & 31) * scale)

    for k in range(128, len(out) - 7, 8):
        first, second, indices = struct.unpack_from('<HHI', out, k)
        new_first, new_second = darker(first), darker(second)

        # The order of a block's two colors says how its other two are made, so it has to stay
        if first > second and new_first < new_second:
            new_first, new_second, indices = new_second, new_first, indices ^ 0x55555555
        elif first > second and new_first == new_second:
            indices = 0

        struct.pack_into('<HHI', out, k, new_first, new_second, indices)

    return bytes(out)


def texture_file(resource, image_format, size, processed):
    return {
        'common': {
            'input': {'filename': resource, 'format': image_format, 'height': size, 'type': 'IMAGE2D', 'width': size},
            'output': {
                'apply_processing': processed,
                'format': 'BC7' if processed else image_format,
                'mipmap_filter': 'box',
                'mipmap_filter_wrap_mode': 'clamp',
                'srgb': False,
            },
        }
    }


def write_bsi(path, node_offset):
    local = [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, node_offset[0], node_offset[1], 0, 1]
    text = sjson.dumps({'nodes': {'rp': {'local': local}}}).encode()

    with open(path, 'wb') as f:
        f.write(b'bsiz' + struct.pack('<I', len(text)) + zlib.compress(text, 9))


def port(vt1_dir, content_dir, package, unit_hash, mod_dir, folder, name):
    data = bundle_resources(vt1_dir, package, 'unit')[unit_hash]
    half_x, half_y, half_height, rows, columns, heights, _ = read_terrain(data)

    if rows != columns or half_x != half_y:
        raise ValueError('the terrain is not square')

    tail = data[0x108 + rows * columns * 4:]
    out = os.path.join(mod_dir, folder)
    os.makedirs(out, exist_ok=True)
    report = ['%d by %d samples, %g m wide, heights 0 to %g m above the unit' % (rows, columns, 2 * half_x, 2 * half_height)]

    # Vermintide 2's cell is size / samples: the terrain is a cell larger, and its node half a cell further
    cell = 2 * half_x / (rows - 1)
    size = cell * rows
    shift = (size - 2 * half_x) / 2

    # Vermintide 2's raw images have their rows the other way along y than the compiled samples: with them so, 311 of
    # dwarf_fest's units stand on its terrain within 15 cm, and at most 70 with them turned or flipped otherwise
    def flipped(values):
        return [v for r in range(rows - 1, -1, -1) for v in values[r * columns:(r + 1) * columns]]

    with open(os.path.join(out, name + '_hmap.raw'), 'wb') as f:
        f.write(struct.pack('<%dH' % len(heights), *flipped(heights)))

    with open(os.path.join(out, name + '_mat0.raw'), 'wb') as f:
        # The texture's rows are already the way a raw image's are
        f.write(read_blend_map(vt1_dir, package, tail, rows, columns))

    resource = '%s/%s' % (folder, name)
    port_unit.write(os.path.join(out, name + '_hmap.texture'), sjson.dumps(texture_file(resource + '_hmap', 'R16UNORM', rows, False)))
    port_unit.write(os.path.join(out, name + '_mat0.texture'), sjson.dumps(texture_file(resource + '_mat0', 'R8G8B8A8', rows, True)))
    write_bsi(os.path.join(out, name + '.bsi'), [shift, shift])

    unit = {
        'materials': {'default': resource + '_mat'},
        'terrains': {
            'terrain': {
                'base_material': 'default',
                'height': [0, 2 * half_height],
                'layers': [
                    {'file': resource + '_hmap', 'resolution': rows, 'type': 'hmap'},
                    {'file': resource + '_mat0', 'materials': [], 'resolution': rows, 'type': 'material'},
                ],
                'node': 'rp',
                'size': [size, size],
                'surface_properties': {'surface_material': read_surfaces(tail)},
            }
        },
    }
    port_unit.write(os.path.join(out, name + '.unit'), sjson.dumps(unit))
    physics = {'actors': [{'name': 'terrain', 'node': 'rp', 'template': 'static', 'shapes': [
        {'material': 'default', 'shape': 'terrain', 'template': 'default', 'type': 'height_field'}]}]}
    port_unit.write(os.path.join(out, name + '.physics'), sjson.dumps(physics))

    # The material: the terrain unit's only material, found by its hash after the samples
    materials = bundle_resources(vt1_dir, package, 'material')
    material_data = next(materials[h] for h in (struct.unpack_from('<Q', tail, k)[0] for k in range(len(tail) - 7))
                         if h in materials)
    parent, textures, variables = read_material(material_data)
    content = port_unit.ContentMaterials(content_dir)
    texture_names = {h: n for h, (n, exts) in convert_level.read_resource_names(content_dir).items() if 'texture' in exts}
    slots = content.slots(PARENT)
    material = {'parent_material': PARENT, 'textures': {},
                'variables': {v: {'type': t, 'value': value} for v, (t, value) in variables.items()}}
    dds = bundle_resources(vt1_dir, package, 'texture')

    def write_texture(slot, texture_h, prefix='', brightness=None):
        # A texture the level shares with others can be in another bundle
        if texture_h not in dds:
            key = (name_hash('texture'), texture_h)
            dds[texture_h] = port_unit.resources_anywhere(vt1_dir, {key})[key]

        texture = dds[texture_h]
        texture = texture[:port_unit.dds_size(texture)]

        if brightness is not None:
            texture = darkened(texture, brightness)

        settings, kind = content.texture_settings(PARENT, slot)
        texture_resource = '%s/textures/%s_%s%s_%08x' % (folder, name, prefix, KINDS.get(kind, kind), texture_h >> 32)
        settings['common']['input']['filename'] = texture_resource
        port_unit.keep_dds_format(settings, texture)
        settings['common']['output']['streamable'] = False
        os.makedirs(os.path.dirname(os.path.join(mod_dir, texture_resource)), exist_ok=True)

        with open(os.path.join(mod_dir, texture_resource + '.dds'), 'wb') as f:
            f.write(texture)

        port_unit.write(os.path.join(mod_dir, texture_resource + '.texture'), sjson.dumps(settings))
        material['textures'][slot] = texture_resource
        report.append('Texture %016x is %s' % (texture_h, texture_resource))

    for slot_h, texture_h in textures:
        slot = slots.get(slot_h)

        if slot is None:
            report.append('Texture %016x is left out: %s has no slot for it' % (texture_h, PARENT))
        elif slot == BLUE_COLOR_SLOT and parent == WATER_PARENT:
            write_texture(slot, dict(textures)[name_hash32(BASE_COLOR_SLOT)], 'water_', WATER_BRIGHTNESS)
        elif texture_h in texture_names:
            material['textures'][slot] = texture_names[texture_h]
        else:
            write_texture(slot, texture_h)

    port_unit.write(os.path.join(out, name + '_mat.material'), sjson.dumps(material))
    return report


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('vt1_dir', help='Vermintide 1\'s folder (the one with the bundle folder)')
    parser.add_argument('content_dir', help='the Modding Tools Content\'s content folder')
    parser.add_argument('package', help='the package of the level, as resource_packages/levels/courtyard_level')
    parser.add_argument('unit', help='the hash of the terrain unit\'s name, as 16 hex digits')
    parser.add_argument('mod_dir', help='the mod\'s folder')
    parser.add_argument('folder', help='the resource folder to write to, in the mod\'s folder')
    parser.add_argument('name', help='the name to give the terrain unit')
    args = parser.parse_args()

    for line in port(args.vt1_dir, args.content_dir, args.package, int(args.unit, 16), args.mod_dir, args.folder, args.name):
        print(line)


if __name__ == '__main__':
    main()
