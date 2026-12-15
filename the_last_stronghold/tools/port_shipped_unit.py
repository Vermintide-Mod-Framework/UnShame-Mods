"""Ports a unit of the shipped mod from its compiled bundle, as source files in levels/the_last_stronghold/units: its
.bsi, .unit and .physics, and the materials and textures of the mod's own that it uses.

The shipped units are newer than the SDK project's, and the project doesn't have some of them. A compiled unit keeps
only hashes of its names. Its nodes, material slots and actors get their names back from the project's files and the
shipped mod's scripts. The rest are named after their hash. The materials are the game's, the project's, or the
mod's own, which are ported from the bundle.

Each mesh is a child of the unit's root node, with its node's transform in the unit. Its renderable settings are those
the project's unit of the same name gives that node, or most of its nodes.

Usage:
  port_shipped_unit.py <source dir> <Content dir> <unit> <name>

<unit> is the unit's name in the shipped mod, such as units/lotr/helms_deep/helms_deep_architecture.
"""
import argparse, collections, json, os, re, struct, sys, zlib

sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', '..', 'red_moon_inn', 'tools'))

import port_unit
import sjson
import vt1_bundles
from import_sdk_project import ASSETS_BUNDLE, MOD_DIR, PROJECT, mod_path
from vt1_bundles import name_hash, name_hash32

FOLDER = 'levels/the_last_stronghold'
UNIT_FOLDER = FOLDER + '/units'
MATERIAL_FOLDER = FOLDER + '/materials'
GLOBAL_PHYSICS = 'global.physics_properties'
TYPES = {name_hash(t): t for t in ('unit', 'material', 'texture')}


def bundle_resources(source):
    """The shipped bundle's units, materials and textures, by (type hash, name hash)."""
    return {(type_hash, resource): variants[0]
            for type_hash, resource, variants in vt1_bundles.resources(os.path.join(source, ASSETS_BUNDLE))
            if type_hash in TYPES and variants}


def known_words(source, content_dir):
    """Names by their hash32: the project's node, slot and actor names, the shipped scripts' strings and the physics
    templates and materials."""
    words = set()
    project = os.path.join(source, PROJECT)

    for root, _, files in os.walk(project):
        for f in files:
            path = os.path.join(root, f)

            if f.endswith('.fbx'):
                fbx = open(path, 'rb').read()
                words.update(w.decode() for w in re.findall(rb'([A-Za-z0-9_]+)\x00\x01(?:Model|Material)', fbx))
            elif f.endswith(('.unit', '.physics')):
                words.update(re.findall(r'"(\w+)"', open(path, encoding='utf-8').read()))

    for root, _, files in os.walk(os.path.join(source, 'scripts')):
        for f in files:
            words.update(re.findall(r'"(\w+)"', open(os.path.join(root, f), encoding='utf-8').read()))

    words.update(re.findall(r'\b\w+\b', open(os.path.join(content_dir, GLOBAL_PHYSICS), encoding='utf-8').read()))
    return {name_hash32(w): w for w in words}


def project_materials(source):
    """The project's materials, by the hash of their name in the shipped mod, with their names in this mod."""
    out = {}

    for root, _, files in os.walk(os.path.join(source, PROJECT, 'materials')):
        for f in files:
            if f.endswith('.material'):
                path = os.path.relpath(os.path.join(root, f), os.path.join(source, PROJECT))
                name = path.replace('\\', '/')[:-len('.material')]
                out[name_hash(name)] = mod_path(name)

    return out


def renderable_settings(source, unit):
    """The project's renderable settings of the unit's nodes, and the settings most of them have."""
    path = os.path.join(source, PROJECT, unit + '.unit')

    if not os.path.exists(path):
        return {}, dict(port_unit.RENDERABLE)

    renderables = json.load(open(path, encoding='utf-8')).get('renderables', {})
    common = collections.Counter(json.dumps(v, sort_keys=True) for v in renderables.values()).most_common(1)
    return renderables, json.loads(common[0][0]) if common else dict(port_unit.RENDERABLE)


def port(source, content_dir, unit, name):
    resources = bundle_resources(source)
    words = known_words(source, content_dir)
    unit_type, material_type = name_hash('unit'), name_hash('material')
    data = resources[(unit_type, name_hash(unit))]
    unit_data = port_unit.read_unit(data, name_hash(unit))
    report = []

    def word(h, kind):
        return words.get(h) or '%s_%08x' % (kind, h)

    # The materials of the slots the meshes use
    content = port_unit.ContentMaterials(content_dir)
    content.textures = port_unit.read_resource_names(content_dir, 'texture')
    own_project = project_materials(source)
    used = {s for mesh in unit_data['meshes'] for s in mesh['slots']}
    slot_names = {s: word(s, 'slot') for s in used}
    materials = {}

    def find(wanted):
        return {key: resources[key] for key in wanted if key in resources}

    for slot, material_hash in unit_data['materials']:
        if slot not in used:
            continue

        if material_hash in content.names:
            materials[slot_names[slot]] = content.names[material_hash]
        elif material_hash in own_project:
            materials[slot_names[slot]] = own_project[material_hash]
        elif (material_type, material_hash) in resources:
            material_name = slot_names[slot]

            def texture_name(kind, texture_h, material_name=material_name):
                return '%s_%s_%08x' % (material_name, kind, texture_h >> 32)

            material_data = resources[(material_type, material_hash)]
            material, lines = port_unit.port_material(find, content, material_hash, material_data, MOD_DIR, FOLDER,
                                                      texture_name)
            report.extend(lines)
            port_unit.write(os.path.join(MOD_DIR, MATERIAL_FOLDER, material_name + '.material'), sjson.dumps(material))
            materials[material_name] = '%s/%s' % (MATERIAL_FOLDER, material_name)
            report.append('Material %s is the mod\'s own, ported' % material_name)
        else:
            report.append('Slot %s has no material the bundle, the game or the project has' % slot_names[slot])

    # The meshes, each on its node under the root
    node_names = [word(mesh['node_name'], 'node') for mesh in unit_data['meshes']]
    worlds = {node['name']: list(node['world']) for node in unit_data['nodes']}
    bsi = {
        'geometries': {n: port_unit.geometry(mesh, slot_names) for n, mesh in zip(node_names, unit_data['meshes'])},
        'nodes': {
            'rp_' + name: {
                'children': {n: {'geometries': [n], 'local': worlds[mesh['node_name']], 'parent': 'rp_' + name}
                             for n, mesh in zip(node_names, unit_data['meshes'])},
                'local': port_unit.IDENTITY,
            }
        },
    }
    text = sjson.dumps(bsi).encode()
    out = os.path.join(MOD_DIR, UNIT_FOLDER)
    os.makedirs(out, exist_ok=True)

    with open(os.path.join(out, name + '.bsi'), 'wb') as f:
        f.write(b'bsiz' + struct.pack('<I', len(text)) + zlib.compress(text, 9))

    project_renderables, common = renderable_settings(source, unit)
    unit_file = {
        'materials': materials,
        'mesh': '%s/%s' % (UNIT_FOLDER, name),
        'renderables': {n: project_renderables.get(n, common) for n in node_names},
    }
    port_unit.write(os.path.join(out, name + '.unit'), sjson.dumps(unit_file))

    # The physics actors, each on its node with its own mesh as its shape
    actors = [{
        'enabled': True,
        'mass': 0,
        'name': word(actor['name'], 'node'),
        'node': word(actor['node'], 'node'),
        'shapes': [{'material': word(shape['material'], 'material'), 'shape': word(actor['node'], 'node'),
                    'template': word(shape['template'], 'template'), 'type': shape['type']} for shape in actor['shapes']],
        'template': word(actor['template'], 'template'),
    } for actor in port_unit.read_actors(data, unit_data)]

    if actors:
        port_unit.write(os.path.join(out, name + '.physics'), sjson.dumps({'actors': actors}))

    unnamed = sum(1 for n in node_names if n.startswith('node_'))
    report.append('%d meshes (%d named after their hash), %d actors, %d triangles' % (
        len(node_names), unnamed, len(actors), sum(len(m['indices']) // 3 for m in unit_data['meshes'])))
    return report


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('source', help='the folder with the SDK project and the shipped mod')
    parser.add_argument('content', help='the Modding Tools Content folder')
    parser.add_argument('unit', help='the unit\'s name in the shipped mod')
    parser.add_argument('name', help='the name to give it in this mod')
    args = parser.parse_args()

    for line in port(args.source, args.content, args.unit, args.name):
        print(line)


if __name__ == '__main__':
    main()
