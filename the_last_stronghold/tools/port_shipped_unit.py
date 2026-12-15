"""Ports units of the shipped mod from its compiled bundle, as source files in levels/the_last_stronghold/units: their
.bsi, .unit and .physics, and the materials and textures of the mod's own that they use.

The shipped units are newer than the SDK project's, and the project doesn't have some of them. Some are copies of the
game's units, found by the name of their root node. A compiled unit keeps only hashes of its names. They get their
names back from the project's files, the shipped mod's scripts, and the game's unit a copy was made from. The rest are
named after their hash. The materials are the game's, the project's, or the mod's own, which are ported from the bundle.

The scene graph is kept as it is, in its order, since the scripts find nodes by their index. The .bsi is written in
that order. A copy of a game unit takes its LOD groups and renderable settings from the game's unit. Other units take
those of the project's unit of the same name, or of most of its nodes.

Skinned meshes keep their skins. Their bones get their names from the game's units the bosses' bodies are rigged on.
The bind matrix is left out, as the compiled inverse bind matrices have it already. Materials made as shader graphs
have materials of the game's standing in for them: see graph_materials.py.

Usage:
  port_shipped_unit.py <source dir> <Content dir> <unit> [<unit> ...]

A unit is its name in the shipped mod, such as units/lotr/helms_deep/helms_deep_architecture.
"""
import argparse, collections, json, os, re, struct, sys, zlib

sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', '..', 'red_moon_inn', 'tools'))

import graph_materials
import port_unit
import sjson
import vt1_bundles
from import_sdk_project import ASSETS_BUNDLE, MOD_DIR, PROJECT, mod_path
from vt1_bundles import name_hash, name_hash32

FOLDER = 'levels/the_last_stronghold'
MATERIAL_FOLDER = FOLDER + '/materials'
GLOBAL_PHYSICS = 'global.physics_properties'
# The nodes Stingray's FBX import adds above a unit's own
IMPORTER_NODES = ['StingrayEntityRoot', 'FbxAxisSystem_ConvertNode']
# The slot and material of physics meshes, as the game's units have them
PHYSICS_SLOT = 'm_physics'
PHYSICS_MATERIAL = 'shaders/base/m_physics'
TYPES = {name_hash(t): t for t in ('unit', 'material', 'texture')}

# The game's units whose skeletons the bosses' bodies are rigged on: the Fire Demon on the Minotaur's, the Dark
# Overlord's armour on the Chaos Warrior boss's
SKELETONS = ['units/beings/enemies/beastmen_minotaur/chr_beastmen_minotaur',
             'units/beings/enemies/chaos_warrior_boss/chr_chaos_warrior_boss']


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

    # Every word of the scripts, as some names are table keys, such as the Fire Demon's hit zones
    for root, _, files in os.walk(os.path.join(source, 'scripts')):
        for f in files:
            words.update(re.findall(r'\b\w+\b', open(os.path.join(root, f), encoding='utf-8').read()))

    words.update(re.findall(r'\b\w+\b', open(os.path.join(content_dir, GLOBAL_PHYSICS), encoding='utf-8').read()))
    words.update(IMPORTER_NODES)
    return {name_hash32(w): w for w in words}


def content_roots(content_dir):
    """The game's units by the hash32 of their root node's name, rp_ and the unit's name."""
    roots = {}

    for root, _, files in os.walk(os.path.join(content_dir, 'units')):
        for f in files:
            if f.endswith('.unit'):
                name = os.path.relpath(os.path.join(root, f), content_dir).replace('\\', '/')[:-len('.unit')]
                roots[name_hash32('rp_' + f[:-len('.unit')])] = name

    return roots


def read_bsi(path):
    data = open(path, 'rb').read()
    return sjson.loads(zlib.decompress(data[8:]).decode() if data[:4] == b'bsiz' else data.decode())


def original_words(content_dir, original):
    """The node names of a game unit's mesh and the slot names of its .unit, by their hash32."""
    words = {}

    def walk(nodes):
        for name, node in nodes.items():
            words[name_hash32(name)] = name
            walk(node.get('children', {}))

    unit = sjson.loads(open(os.path.join(content_dir, original + '.unit'), encoding='utf-8').read())
    walk(read_bsi(os.path.join(content_dir, unit.get('mesh', original) + '.bsi')).get('nodes', {}))

    for slot in unit.get('materials', {}):
        words[name_hash32(slot)] = slot

    return words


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


def project_renderables(source, unit):
    """The project's renderable settings of the unit's nodes, and the settings most of them have."""
    path = os.path.join(source, PROJECT, unit + '.unit')

    if not os.path.exists(path):
        return {}, dict(port_unit.RENDERABLE)

    renderables = json.load(open(path, encoding='utf-8')).get('renderables', {})
    common = collections.Counter(json.dumps(v, sort_keys=True) for v in renderables.values()).most_common(1)
    return renderables, json.loads(common[0][0]) if common else dict(port_unit.RENDERABLE)


def lod_groups(groups, meshes):
    """A game unit's LOD groups with only the meshes its copy has. Some copies kept only the first LOD's meshes: their
    farthest step is shown as far as the game unit's farthest step was, so the unit doesn't vanish in the distance."""
    out = []

    for group in groups:
        steps = [dict(step, renderables=[r for r in step['renderables'] if r in meshes]) for step in group['steps']]
        kept = [step for step in steps if step['renderables']]

        if kept:
            farthest = min(kept, key=lambda step: step['visible_height_range'][1])
            lowest = min(step['visible_height_range'][1] for step in steps)
            farthest['visible_height_range'] = [farthest['visible_height_range'][0], lowest]
            out.append(dict(group, steps=kept))

    return out


class Porter:
    def __init__(self, source, content_dir):
        self.source = source
        self.content_dir = content_dir
        self.resources = bundle_resources(source)
        self.words = known_words(source, content_dir)
        self.roots = content_roots(content_dir)
        self.content = port_unit.ContentMaterials(content_dir)
        self.content.textures = port_unit.read_resource_names(content_dir, 'texture')
        self.own_project = project_materials(source)
        self.stand_ins = {}

        for skeleton in SKELETONS:
            self.words.update(original_words(content_dir, skeleton))

    def find(self, wanted):
        return {key: self.resources[key] for key in wanted if key in self.resources}

    def material(self, material_hash, slot_name, unit_name, skinned, report):
        """The material of a slot: the game's, the project's, or the mod's own, ported. The mod's own are named after
        the slot, or after the unit and the slot when the name comes from a game unit the unit is a copy of."""
        if material_hash in self.content.names:
            return self.content.names[material_hash]

        if material_hash in self.own_project:
            return self.own_project[material_hash]

        data = self.resources.get((name_hash('material'), material_hash))

        # A slot of the collision's meshes has no material at all: it gets the one the game's physics meshes have
        if data is None:
            report.append('Slot %s has no material, so it has %s' % (slot_name, PHYSICS_MATERIAL))
            return PHYSICS_MATERIAL

        name = slot_name if slot_name.startswith(('hd_', 'slot_')) else '%s_%s' % (unit_name, slot_name)

        if port_unit.read_material(data) is None:
            # Units that share a shader graph material, as the flail's pieces, share its stand-in
            if material_hash not in self.stand_ins:
                name = '%s_%s' % (unit_name, slot_name)
                material, lines = graph_materials.stand_in(self.content, self.resources, data, name, skinned, MOD_DIR,
                                                           FOLDER)
                report.extend(lines)
                port_unit.write(os.path.join(MOD_DIR, MATERIAL_FOLDER, name + '.material'), sjson.dumps(material))
                self.stand_ins[material_hash] = '%s/%s' % (MATERIAL_FOLDER, name)

            return self.stand_ins[material_hash]

        def texture_name(kind, texture_h):
            return '%s_%s_%08x' % (name, kind, texture_h >> 32)

        material, lines = port_unit.port_material(self.find, self.content, material_hash, data, MOD_DIR, FOLDER,
                                                  texture_name)
        report.extend(lines)
        port_unit.write(os.path.join(MOD_DIR, MATERIAL_FOLDER, name + '.material'), sjson.dumps(material))
        report.append('Material %s is the mod\'s own, ported' % name)
        return '%s/%s' % (MATERIAL_FOLDER, name)

    def port(self, unit):
        data = self.resources[(name_hash('unit'), name_hash(unit))]
        unit_data = port_unit.read_unit(data, name_hash(unit))
        resource = mod_path(unit)
        unit_name = resource.rsplit('/', 1)[1]
        report = ['%s is %s' % (unit, resource)]

        nodes = unit_data['nodes']
        original = self.roots.get(nodes[0]['name'])
        words = dict(self.words)

        if original:
            words.update(original_words(self.content_dir, original))
            report.append('It is a copy of the game\'s %s' % original)

        def word(h, kind):
            return words.get(h) or '%s_%08x' % (kind, h)

        node_names = [word(n['name'], 'node') for n in nodes]

        if nodes[0]['name'] not in words:
            node_names[0] = 'rp_' + unit_name

        # The materials of the slots the meshes use
        used = {s for mesh in unit_data['meshes'] for s in mesh['slots']}
        slot_names = {s: word(s, 'slot') for s in used}
        materials = {}

        for slot, material_hash in unit_data['materials']:
            if slot in used:
                skinned = any('skin' in mesh for mesh in unit_data['meshes'] if slot in mesh['slots'])
                material = self.material(material_hash, slot_names[slot], unit_name, skinned, report)

                if material:
                    materials[slot_names[slot]] = material

        # The scene graph in its order, each mesh on its node
        geometries = {}
        node_geometries = {}
        mesh_nodes = []
        skins = {}

        for mesh in unit_data['meshes']:
            k = [n['name'] for n in nodes].index(mesh['node_name'])
            geometries[node_names[k]] = port_unit.geometry(mesh, slot_names)
            node_geometries[node_names[k]] = [node_names[k]]
            mesh_nodes.append(node_names[k])

            if 'skin' in mesh:
                geometries[node_names[k]]['skin'] = node_names[k]
                skins[node_names[k]] = {
                    'bind_matrix': port_unit.IDENTITY,
                    'joints': [{'inv_bind_matrix': inv, 'name': node_names[j]}
                               for j, inv in zip(mesh['skin']['joints'], mesh['skin']['inv_binds'])],
                }

        # A physics shape is made from its node's mesh, which the compiled unit only keeps when it is drawn. A copy of
        # a game unit has it from the game's unit.
        compiled_actors = port_unit.read_actors(data, unit_data)
        shape_nodes = {node_names[[n['name'] for n in nodes].index(shape['node'])]
                       for actor in compiled_actors for shape in actor['shapes']}
        game_mesh = original and sjson.loads(open(os.path.join(self.content_dir, original + '.unit'),
                                                  encoding='utf-8').read()).get('mesh', original)
        game_bsi = read_bsi(os.path.join(self.content_dir, game_mesh + '.bsi')) if original else {}
        game_nodes = {}

        def walk(bsi_nodes):
            for name, node in bsi_nodes.items():
                game_nodes[name] = node
                walk(node.get('children', {}))

        walk(game_bsi.get('nodes', {}))

        hulls = {node_names[[n['name'] for n in nodes].index(shape['node'])]: port_unit.cooked_hull(shape['cooked'])
                 for actor in compiled_actors for shape in actor['shapes']}

        for name in sorted(shape_nodes - set(node_geometries)):
            if game_nodes.get(name, {}).get('geometries'):
                node_geometries[name] = game_nodes[name]['geometries']
                geometries.update({g: game_bsi['geometries'][g] for g in node_geometries[name]})
            elif hulls.get(name):
                # A convex shape's mesh is its hull, from the cooked shape
                geometries[name] = port_unit.hull_geometry(*hulls[name], PHYSICS_SLOT)
                node_geometries[name] = [name]
                materials[PHYSICS_SLOT] = PHYSICS_MATERIAL
            else:
                report.append('Node %s has no mesh for its physics shape' % name)

        def bsi_node(k):
            node = {'local': port_unit.node_matrix(nodes[k]['local']) if k else port_unit.IDENTITY}

            if nodes[k]['parent'] is not None:
                node['parent'] = node_names[nodes[k]['parent']]

            if node_names[k] in node_geometries:
                node['geometries'] = node_geometries[node_names[k]]

            children = {node_names[c]: bsi_node(c) for c in range(len(nodes)) if nodes[c]['parent'] == k}

            if children:
                node['children'] = children

            return node

        bsi = {'geometries': geometries, 'nodes': {node_names[0]: bsi_node(0)}}

        if skins:
            bsi['skins'] = skins
        text = json.dumps(bsi).encode()
        out = os.path.join(MOD_DIR, os.path.dirname(resource))
        os.makedirs(out, exist_ok=True)

        with open(os.path.join(out, unit_name + '.bsi'), 'wb') as f:
            f.write(b'bsiz' + struct.pack('<I', len(text)) + zlib.compress(text, 9))

        unit_file = {'materials': materials, 'mesh': resource}

        if original:
            game_unit = sjson.loads(open(os.path.join(self.content_dir, original + '.unit'), encoding='utf-8').read())
            renderables, common = game_unit.get('renderables', {}), dict(port_unit.RENDERABLE)

            if 'lod' in game_unit:
                unit_file['lod'] = lod_groups(game_unit['lod'], set(mesh_nodes))
        else:
            renderables, common = project_renderables(self.source, unit)

        unit_file['renderables'] = {n: renderables.get(n, common) for n in mesh_nodes}

        # The project's unit has the lights, which the compiled unit keeps in a form that isn't read
        project_unit = os.path.join(self.source, PROJECT, unit + '.unit')

        if os.path.exists(project_unit) and 'lights' in json.load(open(project_unit, encoding='utf-8')):
            unit_file['lights'] = json.load(open(project_unit, encoding='utf-8'))['lights']
        port_unit.write(os.path.join(out, unit_name + '.unit'), sjson.dumps(unit_file))

        # The physics actors, each shape on the node whose mesh it is
        actors = [{
            'enabled': actor['enabled'],
            'mass': 0,
            'name': word(actor['name'], 'actor'),
            'node': node_names[[n['name'] for n in nodes].index(actor['node'])],
            'shapes': [{'material': word(shape['material'], 'material'),
                        'shape': node_names[[n['name'] for n in nodes].index(shape['node'])],
                        'template': word(shape['template'], 'template'), 'type': shape['type']}
                       for shape in actor['shapes']],
            'template': word(actor['template'], 'template'),
        } for actor in compiled_actors]
        physics_path = os.path.join(out, unit_name + '.physics')

        if actors:
            port_unit.write(physics_path, sjson.dumps({'actors': actors}))
        elif os.path.exists(physics_path):
            os.remove(physics_path)

        unnamed = sum(1 for n in node_names if n.startswith('node_'))
        report.append('%d nodes (%d named after their hash), %d meshes, %d actors, %d triangles' % (
            len(nodes), unnamed, len(mesh_nodes), len(actors), sum(len(m['indices']) // 3 for m in unit_data['meshes'])))
        return report


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('source', help='the folder with the SDK project and the shipped mod')
    parser.add_argument('content', help='the Modding Tools Content folder')
    parser.add_argument('units', nargs='+', help='the units\' names in the shipped mod')
    args = parser.parse_args()
    porter = Porter(args.source, args.content)

    for unit in args.units:
        try:
            for line in porter.port(unit):
                print(line)
        except ValueError as e:
            print('%s is not ported: %s' % (unit, e))


if __name__ == '__main__':
    main()
