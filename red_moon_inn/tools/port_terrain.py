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

The compiled terrain has no blend map of its layers. The blend map is made from the cells' physics material indices, 0 to 3,
taken as the base and the red, green and blue layers, blurred over a cell: the indices are 4, as the layers are, and their
painted shapes show paths and patches.

The material is Vermintide 2's three-layer terrain (shaders/honduras_terrain_3_blend), which has 9 of Vermintide 1's 13
texture slots under the same names. The other 4 are given slots by what they show, which is not checked against Vermintide
1's shader: the three blend masks (the cobblestone pattern to the blue layer, whose texture is cobblestone), and the detail
normal map, to Vermintide 2's large tile.

Usage:
  port_terrain.py <Vermintide 1 dir> <Content dir> <package> <terrain unit hash> <mod dir> <resource folder> <name>
"""
import argparse, os, struct, zlib

import convert_level
import port_unit
import sjson
import vt1_bundles
from vt1_bundles import name_hash, name_hash32

PARENT = 'shaders/honduras_terrain_3_blend'

# Vermintide 1's slots that have other names in Vermintide 2's terrain shader: (Vermintide 1's slot hash, Vermintide 2's slot)
OTHER_SLOTS = {
    0x3d10ad73: 'texture_map_f674d9b0',  # Red Parallax/Blend Mask: cracked earth, under the red layer's forest path
    0xf37b0505: 'texture_map_75b1e4da',  # Green Parallax/Blend Mask
    0x9933e9d8: 'texture_map_5a342567',  # Blue Parallax/Blend Mask: cobblestones
    0x9450374b: 'texture_map_2f29fb19',  # Large Tile: detail_stone_02_nm
}

# Vermintide 2's terrain shader has some of Vermintide 1's material variables, under the same names
UV_TILE = 'material_variable'
SCALARS = [
    'material_variable_db04c364',  # Red Sharpness
    'material_variable_2768b54a',  # Green Sharpness
    'material_variable_0e94d982',  # Blue Sharpness
    'material_variable_f473fe5f',  # Roughness
]

# The large tile is a normal map over the whole terrain. Its variable is its tiling along x and y, and its strength.
LARGE_TILE_SLOT = 'texture_map_2f29fb19'
LARGE_TILE = 'material_variable_d49aa6f0'
LARGE_TILE_TEXTURE = 'units/textures/t/terrain_erosion_01_nm'

SURFACE = {'alpha': 'dirt', 'base': 'stone', 'blue': 'stone', 'green': 'grass', 'red': 'dirt'}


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
    """(parent hash, [(slot hash32, texture hash)], {Vermintide 2's variable: (type, value)}). UV Tile has two values in
    Vermintide 1, and four in Vermintide 2."""
    parent, textures, _, old_variables = port_unit.read_material(data)
    values = {name_h: floats for name_h, _, floats in old_variables}
    variables = {}

    if name_hash32(UV_TILE) in values:
        variables[UV_TILE] = ('vector4', (values[name_hash32(UV_TILE)] * 4)[:4])

    for name in SCALARS:
        if name_hash32(name) in values:
            variables[name] = ('scalar', values[name_hash32(name)][0])

    return parent, textures, variables


def bundle_resources(vt1_dir, package, type_name):
    """{name hash: data} of the newest resources of a type in a package's bundle and its patches."""
    type_h, found = name_hash(type_name), {}

    for path in vt1_bundles.bundle_files(os.path.join(vt1_dir, 'bundle'), '%016x' % name_hash(package)):
        for t, n, variants in vt1_bundles.resources(path):
            if t == type_h and variants and variants[0]:
                found[n] = variants[0]

    return found


def blend_map(indices, rows, columns):
    """RGBA, 8 bits a channel: the weight of the red, green and blue layers, from the layer of each cell, blurred."""
    out = bytearray(rows * columns * 4)

    for r in range(rows):
        for c in range(columns):
            weights = [0, 0, 0, 0]
            n = 0

            for dr in (-1, 0, 1):
                for dc in (-1, 0, 1):
                    rr, cc = min(max(r + dr, 0), rows - 1), min(max(c + dc, 0), columns - 1)
                    layer = indices[rr * columns + cc]
                    n += 1

                    if 1 <= layer <= 3:
                        weights[layer - 1] += 1

            out[4 * (r * columns + c):4 * (r * columns + c) + 4] = bytes(round(255 * w / n) for w in weights)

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
    half_x, half_y, half_height, rows, columns, heights, indices = read_terrain(data)

    if rows != columns or half_x != half_y:
        raise ValueError('the terrain is not square')

    out = os.path.join(mod_dir, folder)
    os.makedirs(out, exist_ok=True)
    report = ['%d by %d samples, %g m wide, heights 0 to %g m above the unit' % (rows, columns, 2 * half_x, 2 * half_height)]

    # Vermintide 2's cell is size / samples: the terrain is a cell larger, and its node half a cell further
    cell = 2 * half_x / (rows - 1)
    size = cell * rows
    shift = (size - 2 * half_x) / 2

    # Vermintide 2's raw images have their rows the other way along y than the compiled samples: with them so, 311 of
    # dwarf_fest's units stand on its terrain within 15 cm, and at most 70 with them turned or flipped otherwise
    def flipped(values, width):
        return [v for r in range(rows - 1, -1, -1) for v in values[r * columns * width:(r + 1) * columns * width]]

    with open(os.path.join(out, name + '_hmap.raw'), 'wb') as f:
        f.write(struct.pack('<%dH' % len(heights), *flipped(heights, 1)))

    with open(os.path.join(out, name + '_mat0.raw'), 'wb') as f:
        f.write(bytes(flipped(blend_map(indices, rows, columns), 4)))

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
                'surface_properties': {'surface_material': dict(SURFACE)},
            }
        },
    }
    port_unit.write(os.path.join(out, name + '.unit'), sjson.dumps(unit))
    physics = {'actors': [{'name': 'terrain', 'node': 'rp', 'template': 'static', 'shapes': [
        {'material': 'default', 'shape': 'terrain', 'template': 'default', 'type': 'height_field'}]}]}
    port_unit.write(os.path.join(out, name + '.physics'), sjson.dumps(physics))

    # The material: the terrain unit's only material, found by its hash after the samples
    tail = data[0x108 + rows * columns * 4:]
    materials = bundle_resources(vt1_dir, package, 'material')
    material_data = next(materials[h] for h in (struct.unpack_from('<Q', tail, k)[0] for k in range(len(tail) - 7))
                         if h in materials)
    _, textures, variables = read_material(material_data)
    content = port_unit.ContentMaterials(content_dir)
    texture_names = {h: n for h, (n, exts) in convert_level.read_resource_names(content_dir).items() if 'texture' in exts}
    slots = content.slots(PARENT)
    material = {'parent_material': PARENT, 'textures': {},
                'variables': {v: {'type': t, 'value': value} for v, (t, value) in variables.items()}}
    dds = bundle_resources(vt1_dir, package, 'texture')

    for slot_h, texture_h in textures:
        slot = slots.get(slot_h) or OTHER_SLOTS.get(slot_h)

        if slot is None:
            report.append('Texture %016x is left out: %s has no slot for it' % (texture_h, PARENT))
            continue

        if texture_h in texture_names:
            material['textures'][slot] = texture_names[texture_h]
            continue

        # A texture the level shares with others can be in another bundle
        if texture_h not in dds:
            key = (name_hash('texture'), texture_h)
            dds[texture_h] = port_unit.resources_anywhere(vt1_dir, {key})[key]

        texture = dds[texture_h]
        texture = texture[:port_unit.dds_size(texture)]
        settings, kind = content.texture_settings(PARENT, slot)
        texture_resource = '%s/textures/%s_%s_%08x' % (folder, name, kind, texture_h >> 32)
        settings['common']['input']['filename'] = texture_resource
        port_unit.keep_dds_format(settings, texture)
        settings['common']['output']['streamable'] = False
        os.makedirs(os.path.dirname(os.path.join(mod_dir, texture_resource)), exist_ok=True)

        with open(os.path.join(mod_dir, texture_resource + '.dds'), 'wb') as f:
            f.write(texture)

        port_unit.write(os.path.join(mod_dir, texture_resource + '.texture'), sjson.dumps(settings))
        material['textures'][slot] = texture_resource
        report.append('Texture %016x is %s' % (texture_h, texture_resource))

    # The shader blends the large tile in even when the material has no texture for it, and the terrain is black then
    if LARGE_TILE_SLOT not in material['textures']:
        material['textures'][LARGE_TILE_SLOT] = LARGE_TILE_TEXTURE
        material['variables'][LARGE_TILE] = {'type': 'vector3', 'value': [1, 1, 0]}
        report.append('The large tile is turned off: the material has no texture for it')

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
