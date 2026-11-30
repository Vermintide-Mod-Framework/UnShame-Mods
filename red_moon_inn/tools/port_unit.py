"""Ports a unit of Vermintide 1's inn that Vermintide 2 doesn't have, with its materials and textures, as source files for
Vermintide 2: <name>.unit, .bsi and .physics, a .material for each of its materials, and a .dds and .texture for each texture.

It reads units with one mesh, made of floats, at the unit's origin, and materials whose parent material Vermintide 2 has.

The compiled unit starts with its mesh: the vertices, the layout of their channels, the indices and the batches of triangles of
each material. Positions, normals, tangents and binormals are the same as in the .bsi the unit was made from, and texture
coordinates are flipped vertically: this was found by comparing Vermintide 1's compiled units with the .bsi files of the same
units in the Modding Tools Content.

The unit's renderable and collision are set up as Vermintide 2's carpets have them.

The textures are the DDS files that Vermintide 1 compiled, kept as they are. Their settings are those of a texture that
Vermintide 2 gives the same slot of the same parent material.

Usage:
  port_unit.py <Vermintide 1 dir> <Content dir> <unit hash> <mod dir> <resource folder> <name>
"""
import argparse, os, re, struct, zlib

import sjson
import vt1_bundles
from vt1_bundles import name_hash, name_hash32

INN_PACKAGE = 'resource_packages/levels/inn'

# The components of a compiled vertex channel, as the .bsi names them
COMPONENTS = {0: 'POSITION', 1: 'NORMAL', 2: 'TANGENT', 3: 'BINORMAL', 4: 'TEXCOORD'}
# The number of floats of each type of a compiled vertex channel, and the .bsi's name of the type
CHANNEL_TYPES = {1: (2, 'CT_FLOAT2'), 2: (3, 'CT_FLOAT3')}

IDENTITY = [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]

# The material version this reads
MATERIAL_VERSION = 0x23

# Collision as Vermintide 2's carpets have it: an actor of the mesh, which only queries and shots hit
PHYSICS_ACTOR = {
    'enabled': True,
    'mass': 0,
    'name': 'c_detailed',
    'template': 'static',
}


def read_unit(data):
    """The mesh of a compiled unit: {'channels': [(component, type)], 'vertices': [[floats of each channel]],
    'indices': [...], 'batches': [(material index, first triangle, triangles)]}."""
    version, meshes = struct.unpack_from('<II', data, 0)

    if meshes != 1:
        raise ValueError('the unit has %d meshes' % meshes)

    pos = 8
    size = struct.unpack_from('<I', data, pos)[0]
    vertex_data = data[pos + 4:pos + 4 + size]
    pos += 4 + size
    _, _, count, stride, channel_count = struct.unpack_from('<5I', data, pos)
    pos += 20
    channels = []

    for _ in range(channel_count):
        component, channel_type, channel_set, _, _ = struct.unpack_from('<4IB', data, pos)
        pos += 17

        if component not in COMPONENTS or channel_type not in CHANNEL_TYPES or channel_set != 0:
            raise ValueError('channel %d of type %d, set %d is not read' % (component, channel_type, channel_set))

        channels.append((component, channel_type))

    if sum(CHANNEL_TYPES[t][0] * 4 for _, t in channels) != stride:
        raise ValueError('the channels are not the whole vertex')

    vertices = []

    for k in range(count):
        offset = k * stride
        vertex = []

        for _, channel_type in channels:
            floats = CHANNEL_TYPES[channel_type][0]
            vertex.append(list(struct.unpack_from('<%df' % floats, vertex_data, offset)))
            offset += floats * 4

        vertices.append(vertex)

    _, _, index_format, index_count, index_size = struct.unpack_from('<5I', data, pos)
    pos += 20
    indices = list(struct.unpack_from('<%d%s' % (index_count, 'H' if index_format == 0 else 'I'), data, pos))
    pos += index_size
    batch_count = struct.unpack_from('<I', data, pos)[0]
    pos += 4
    batches = []

    for _ in range(batch_count):
        material, start, triangles, _ = struct.unpack_from('<4I', data, pos)
        batches.append((material, start, triangles))
        pos += 16

    if sum(b[2] for b in batches) * 3 != index_count:
        raise ValueError('the batches are not all the triangles')

    return {'channels': channels, 'vertices': vertices, 'indices': indices, 'batches': batches}


def read_material(data):
    """A compiled material: (parent hash, [(slot hash32, texture hash)], [(context key hash32, value hash32)])."""
    version = struct.unpack_from('<I', data, 0)[0]

    if version != MATERIAL_VERSION:
        raise ValueError('material version %#x is not read' % version)

    parent = struct.unpack_from('<Q', data, 0x24)[0]
    count = struct.unpack_from('<I', data, 0x2c)[0]
    textures = [struct.unpack_from('<IQ', data, 0x30 + 12 * k) for k in range(count)]
    pos = 0x30 + 12 * count
    count = struct.unpack_from('<I', data, pos)[0]
    contexts = [struct.unpack_from('<II', data, pos + 4 + 16 * k) for k in range(count)]
    return parent, textures, contexts


def dds_size(data):
    """The length of a DXT1 or DXT5 DDS file, from its header."""
    height, width = struct.unpack_from('<II', data, 12)
    mips = max(1, struct.unpack_from('<I', data, 28)[0])
    block = {b'DXT1': 8, b'DXT5': 16}[data[84:88]]
    size = 128

    for _ in range(mips):
        size += max(1, (width + 3) // 4) * max(1, (height + 3) // 4) * block
        width, height = max(1, width // 2), max(1, height // 2)

    return size


class ContentMaterials:
    """Vermintide 2's materials: their names by hash, and for each parent material and slot, a texture given to it."""

    def __init__(self, content_dir):
        self.content_dir = content_dir
        self.names = {}
        self.slot_textures = {}
        self.words = {}

        for folder, _, files in os.walk(content_dir):
            for f in files:
                if not f.endswith('.material'):
                    continue

                path = os.path.join(folder, f)
                name = os.path.relpath(path, content_dir).replace(os.sep, '/')[:-len('.material')]
                self.names[name_hash(name)] = name
                text = open(path, encoding='utf8', errors='ignore').read()

                for word in re.findall(r'\b\w+\b', text):
                    self.words[name_hash32(word)] = word

                parent = re.search(r'parent_material = "([^"]+)"', text)

                if parent:
                    for slot, texture in re.findall(r'(texture_map_\w+) = "([^"]+)"', text):
                        self.slot_textures.setdefault((parent.group(1), slot), texture)

    def texture_settings(self, parent, slot):
        """The settings of a texture Vermintide 2 gives the slot, and the end of its name, such as df or nm."""
        texture = self.slot_textures[(parent, slot)]

        with open(os.path.join(self.content_dir, texture + '.texture'), encoding='utf8') as f:
            return sjson.loads(f.read()), texture.rsplit('_', 1)[1]

    def slots(self, parent):
        return {name_hash32(slot): slot for p, slot in self.slot_textures if p == parent}


def resources(vt1_dir, wanted, package=INN_PACKAGE):
    """The newest version of each resource of a package's bundle and its patches, of the wanted (type, name hash)."""
    found = {}

    for path in vt1_bundles.bundle_files(os.path.join(vt1_dir, 'bundle'), '%016x' % name_hash(package)):
        for type_h, name_h, variants in vt1_bundles.resources(path):
            if (type_h, name_h) in wanted and variants and variants[0]:
                found[(type_h, name_h)] = variants[0]

    return found


def bsi(mesh, name):
    """The .bsi of the mesh, with its geometry and the material slots of the batches named <name>_<n> (<name> for one)."""
    vertices = mesh['vertices']
    streams = []

    for k, (component, channel_type) in enumerate(mesh['channels']):
        floats, type_name = CHANNEL_TYPES[channel_type]
        data = []

        for vertex in vertices:
            values = vertex[k]

            if component == 4:
                values = [values[0], 1 - values[1]]

            data.extend(values)

        streams.append({
            'channels': [{'index': 0, 'name': COMPONENTS[component], 'type': type_name}],
            'data': data,
            'size': len(vertices),
            'stride': floats * 4,
        })

    materials = []

    for material, start, triangles in mesh['batches']:
        materials.append({'name': material_slot(name, material, mesh), 'primitives': list(range(start, start + triangles))})

    geometry = 'g_' + name
    triangles = len(mesh['indices']) // 3
    return {
        'geometries': {
            geometry: {
                'indices': {
                    'size': len(mesh['indices']),
                    'streams': [mesh['indices']] * len(streams),
                    'type': 'TRIANGLE_LIST',
                },
                'materials': materials,
                'smoothing': [1] * triangles,
                'streams': streams,
            }
        },
        'nodes': {
            'rp_' + name: {
                'children': {
                    geometry: {'geometries': [geometry], 'local': IDENTITY, 'parent': 'rp_' + name},
                },
                'local': IDENTITY,
            }
        },
    }


def material_slot(name, material, mesh):
    count = len({b[0] for b in mesh['batches']})
    return name if count == 1 else '%s_%d' % (name, material)


def unit(name, folder, slots):
    geometry = 'g_' + name
    return {
        'lod': [{
            'bounding_volume': geometry,
            'name': 'lod',
            'orientation': geometry,
            'steps': [{'renderables': [geometry], 'visible_height_range': [1, 0.01]}],
        }],
        'materials': {slot: '%s/%s' % (folder, slot) for slot in slots},
        'mesh': '%s/%s' % (folder, name),
        'renderables': {
            geometry: {
                'always_keep': False,
                'culling': 'bounding_volume',
                'double_sided': False,
                'generate_uv_unwrap': False,
                'not_occluder': False,
                'not_target': False,
                'occluder': False,
                'particle_mesh_spawning': False,
                'shadow_caster': False,
                'surface_queries': True,
                'umbra_updated': True,
                'viewport_visible': True,
            }
        },
    }


def physics(name):
    actor = dict(PHYSICS_ACTOR)
    actor['node'] = 'g_' + name
    actor['shapes'] = [{'material': 'default', 'shape': 'g_' + name, 'template': 'detailed', 'type': 'mesh'}]
    return {'actors': [actor]}


def write(path, text):
    os.makedirs(os.path.dirname(path), exist_ok=True)

    with open(path, 'w', encoding='utf8', newline='\n') as f:
        f.write(text)


def port(vt1_dir, content_dir, unit_hash, mod_dir, folder, name):
    unit_type, material_type, texture_type = name_hash('unit'), name_hash('material'), name_hash('texture')
    found = resources(vt1_dir, {(unit_type, unit_hash)})
    mesh = read_unit(found[(unit_type, unit_hash)])
    out = os.path.join(mod_dir, folder)
    report = []

    # A unit's material has the unit's name when the unit has one material, as the rug's has
    if len({b[0] for b in mesh['batches']}) != 1:
        raise ValueError('units with more than one material are not read')

    slot = material_slot(name, 0, mesh)
    material_data = resources(vt1_dir, {(material_type, unit_hash)})[(material_type, unit_hash)]
    parent_hash, textures, contexts = read_material(material_data)
    content = ContentMaterials(content_dir)
    parent = content.names[parent_hash]
    slot_names = content.slots(parent)
    material = {'parent_material': parent, 'textures': {}}
    surface = [content.words.get(v) for k, v in contexts if content.words.get(k) == 'surface_material']

    if surface and surface[0]:
        material['material_contexts'] = {'surface_material': surface[0]}

    dds = resources(vt1_dir, {(texture_type, h) for _, h in textures})

    for slot_h, texture_h in textures:
        texture_slot = slot_names.get(slot_h)

        if texture_slot is None:
            report.append('Texture %016x is left out: %s has no slot of hash %08x' % (texture_h, parent, slot_h))
            continue

        data = dds[(texture_type, texture_h)]
        data = data[:dds_size(data)]
        settings, kind = content.texture_settings(parent, texture_slot)
        resource = '%s/textures/%s_%s' % (folder, name, kind)
        settings['common']['input']['filename'] = resource
        output = settings['common']['output']
        output['apply_processing'] = False
        output['format'] = data[84:88].decode()
        output['streamable'] = False
        os.makedirs(os.path.dirname(os.path.join(mod_dir, resource)), exist_ok=True)

        with open(os.path.join(mod_dir, resource + '.dds'), 'wb') as f:
            f.write(data)

        write(os.path.join(mod_dir, resource + '.texture'), sjson.dumps(settings))
        material['textures'][texture_slot] = resource
        report.append('Texture %016x is %s' % (texture_h, resource))

    text = sjson.dumps(bsi(mesh, name)).encode()
    os.makedirs(out, exist_ok=True)

    with open(os.path.join(out, name + '.bsi'), 'wb') as f:
        f.write(b'bsiz' + struct.pack('<I', len(text)) + zlib.compress(text, 9))

    write(os.path.join(out, name + '.unit'), sjson.dumps(unit(name, folder, [slot])))
    write(os.path.join(out, name + '.physics'), sjson.dumps(physics(name)))
    write(os.path.join(out, slot + '.material'), sjson.dumps(material))
    report.append('%d vertices, %d triangles, parent material %s' % (len(mesh['vertices']), len(mesh['indices']) // 3, parent))
    return report


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('vt1_dir', help='Vermintide 1\'s folder (the one with the bundle folder)')
    parser.add_argument('content_dir', help='the Modding Tools Content\'s content folder')
    parser.add_argument('unit', help='the hash of the unit\'s name, as 16 hex digits')
    parser.add_argument('mod_dir', help='the mod\'s folder')
    parser.add_argument('folder', help='the resource folder to write to, in the mod\'s folder')
    parser.add_argument('name', help='the name to give the unit')
    args = parser.parse_args()

    for line in port(args.vt1_dir, args.content_dir, int(args.unit, 16), args.mod_dir, args.folder, args.name):
        print(line)


if __name__ == '__main__':
    main()
