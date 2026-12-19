"""Brings The Last Stronghold's SDK project into this mod, and writes the level from it.

The source has the SDK project of 17 Nov 2026 and the shipped mod's compiled bundles. The project's units, materials and
textures are copied to levels/the_last_stronghold, where vmb links them into the Content for the editor, and their paths
are changed to match. The units are the shipped ones, which port_shipped_unit.py ports: the shipped architecture
and collision are newer, and the editor can't read what it makes of the project's moonlight .fbx.

The level is the project's level, with what the shipped level has besides: game units it places, a chair the project
has its own unit for, and units of the shipped mod's own. Those are placed when port_shipped_unit.py has ported them,
so run it first, and listed otherwise. The players start where the shipped mod's source_starts.lua puts them.
The level's environment is the shipped one, which port_environment.py ports.

Running it writes the level again, so it loses what was done in the editor.

Usage:
  import_sdk_project.py <source dir> <Content dir>
"""
import argparse, functools, json, math, os, re, shutil, sys, uuid

sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', '..', 'red_moon_inn', 'tools'))

import compiled_level
import convert_level
import sjson
import vt1_bundles
from vt1_bundles import name_hash

MOD_DIR = os.path.normpath(os.path.join(os.path.dirname(__file__), '..'))
PROJECT = 'sdk-project-2026-11-17'
ASSETS_BUNDLE = 'mod/585ec3562c86afc6.mod_bundle'
STARTS = 'scripts/mods/HelmsDeepWalkthrough/source_starts.lua'
PROJECT_LEVEL = 'levels/lotr/helms_deep_walkthrough/world.level'

LEVEL_FOLDER = 'levels/the_last_stronghold/the_last_stronghold'
LEVEL_RESOURCE = LEVEL_FOLDER + '/world'

# The project's folders and where their files go in the mod
FOLDERS = {
    'units/lotr/helms_deep/': 'levels/the_last_stronghold/units/',
    'units/lotr/': 'levels/the_last_stronghold/units/',
    'materials/lotr/': 'levels/the_last_stronghold/materials/',
    'textures/lotr/': 'levels/the_last_stronghold/textures/',
}

# The project's files that are brought in. The UI atlas was for the shipped mod's own map entry, which Custom Missions
# does instead. The units are the shipped ones, which port_shipped_unit.py writes.
FILES = [
    'materials/lotr/helms_deep_isengard_banner.material',
    'materials/lotr/helms_deep_rohan_banners.material',
    'materials/lotr/helms_deep_source_rock_world.material',
    'textures/lotr/helms_deep_isengard_banner.png',
    'textures/lotr/helms_deep_isengard_banner.texture',
    'textures/lotr/helms_deep_rohan_banners.png',
    'textures/lotr/helms_deep_rohan_banners.texture',
    'textures/lotr/helms_deep_source_rock_base_color.png',
    'textures/lotr/helms_deep_source_rock_base_color.texture',
    'textures/lotr/helms_deep_source_rock_normal.png',
    'textures/lotr/helms_deep_source_rock_normal.texture',
]

# The project's units that the shipped level has a game unit for, at the same place
SHIPPED_REPLACEMENTS = {
    'units/lotr/helms_deep/castle_chair_3bcbec234079fe03': 'units/architecture/drachenfels/drachenfels_chair_02',
}

SPAWN_POINT = 'units/hub_elements/coop_spawnpoint'
# The shipped mod's environment, which port_environment.py ports
SHADING_ENVIRONMENT = 'levels/the_last_stronghold/environment/the_last_stronghold'


def mod_path(path):
    for old, new in FOLDERS.items():
        if path.startswith(old):
            return new + path[len(old):]

    return path


def copy_files(source):
    for path in FILES:
        target = os.path.join(MOD_DIR, mod_path(path))
        os.makedirs(os.path.dirname(target), exist_ok=True)

        if path.endswith(('.unit', '.physics', '.material', '.texture')):
            text = open(os.path.join(source, PROJECT, path), encoding='utf-8').read()

            for old, new in FOLDERS.items():
                text = text.replace('"' + old, '"' + new)

            with open(target, 'w', encoding='utf-8', newline='\n') as f:
                f.write(text)
        else:
            shutil.copyfile(os.path.join(source, PROJECT, path), target)


def content_units(content_dir):
    """The game's units, by the hash of their names."""
    names = {}

    for root, _, files in os.walk(os.path.join(content_dir, 'units')):
        for f in files:
            if f.endswith('.unit'):
                name = os.path.relpath(os.path.join(root, f), content_dir).replace('\\', '/')[:-len('.unit')]
                names[name_hash(name)] = name

    return names


@functools.lru_cache()
def script_names(source):
    """The resource names the shipped mod's scripts have, by their hash: the compiled level only has the hashes."""
    names = {}

    for root, _, files in os.walk(os.path.join(source, 'scripts')):
        for f in files:
            for name in re.findall(r'"([a-z0-9_/]+)"', open(os.path.join(root, f), encoding='utf-8').read()):
                names[name_hash(name)] = name

    return names


def ported(source, type_hash):
    """This mod's name of a unit of the shipped mod's own that port_shipped_unit.py has ported, or None."""
    name = script_names(source).get(type_hash)

    if name and os.path.exists(os.path.join(MOD_DIR, mod_path(name) + '.unit')):
        return mod_path(name)

    return None


def shipped_units(source):
    """The units the shipped level places: (type hash, id, position, rotation, scale)."""
    for type_hash, name_hash_, variants in vt1_bundles.resources(os.path.join(source, ASSETS_BUNDLE)):
        if type_hash == name_hash('level'):
            return compiled_level.Level(variants[0]).units()

    raise ValueError('the shipped bundle has no level')


def placed(unit_id, unit_type, pos, rot, scl, name=''):
    return {'cameras': {}, 'data': {}, 'id': unit_id, 'lights': {}, 'material': '', 'materials': {}, 'name': name,
            'pos': list(pos), 'rot': list(rot), 'scl': list(scl), 'type': unit_type}


def same_place(a, b):
    return all(abs(x - y) < 0.01 for x, y in zip(a, b))


def spawn_points(source):
    """The players' starts from the shipped mod's script: a position and a turn about the vertical axis."""
    text = open(os.path.join(source, STARTS), encoding='utf-8').read()
    points = []

    for k, (x, y, z, yaw) in enumerate(re.findall(
            r'position = \{ ([-\d.]+), ([-\d.]+), ([-\d.]+) \}, yaw_radians = ([-\d.]+)', text)):
        yaw = float(yaw)
        rot = [0, 0, math.sin(yaw / 2), math.cos(yaw / 2)]
        points.append(placed(str(uuid.uuid5(convert_level.ID_NAMESPACE, 'start %d' % k)), SPAWN_POINT,
                             [float(x), float(y), float(z)], rot, [1, 1, 1], 'player_start_%d' % (k + 1)))

    return points


def level_units(source, content_dir):
    project = json.load(open(os.path.join(source, PROJECT, PROJECT_LEVEL), encoding='utf-8'))
    game_units = content_units(content_dir)
    shipped = shipped_units(source)
    units = [placed('skydome-unit', convert_level.SKYDOME, [0, 0, 0], [0, 0, 0, 1], [1, 1, 1])]
    units[0]['material'] = convert_level.SKYDOME
    project_left = list(project['units'])
    notes = []

    for u in shipped:
        match = next((p for p in project_left if name_hash(p['type']) == u['type'] and same_place(p['pos'], u['pos'])), None)

        if match:
            project_left.remove(match)
            units.append(placed(match['id'], mod_path(match['type']), match['pos'], match['rot'], match['scl'],
                                match.get('name', '')))
            continue

        replaced = next((p for p in project_left if SHIPPED_REPLACEMENTS.get(p['type']) == game_units.get(u['type'])
                         and same_place(p['pos'], u['pos'])), None)

        if replaced:
            project_left.remove(replaced)
            units.append(placed(replaced['id'], game_units[u['type']], u['pos'], u['rot'], u['scl'], replaced.get('name', '')))
        elif u['type'] in game_units:
            units.append(placed(str(uuid.uuid5(convert_level.ID_NAMESPACE, '%016x' % u['id'])), game_units[u['type']],
                                u['pos'], u['rot'], u['scl']))
        elif ported(source, u['type']):
            units.append(placed(str(uuid.uuid5(convert_level.ID_NAMESPACE, '%016x' % u['id'])), ported(source, u['type']),
                                u['pos'], u['rot'], u['scl']))
        else:
            notes.append('Not placed: the shipped mod\'s own unit %s at %s.' % (
                script_names(source).get(u['type'], '%016x' % u['type']), [round(x, 2) for x in u['pos']]))

    for p in project_left:
        notes.append('Not placed: %s at %s, which the shipped level doesn\'t have.' % (p['type'], p['pos']))

    return named(units + spawn_points(source)), notes


def named(units):
    """The units, each unnamed one named after its type and a number: the level editor stops loading a level at a unit
    with an empty name."""
    counts = {}

    for u in units:
        if not u['name']:
            base = u['type'].rsplit('/', 1)[1]
            counts[base] = counts.get(base, 0) + 1
            u['name'] = '%s_%d' % (base, counts[base])

    return units


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('source', help='the folder with the SDK project and the shipped mod')
    parser.add_argument('content', help='the Modding Tools Content folder')
    args = parser.parse_args()

    copy_files(args.source)
    units, notes = level_units(args.source, args.content)
    level = {
        'flow': {'nodes': []},
        'level_references': [],
        'level_settings': {'num_background_units': 1, 'shading_environment': SHADING_ENVIRONMENT},
        'object_sets': {},
        'overrides': [],
        'particle_effects': [],
        'prototypes': [],
        'scatter': [],
        'sounds': [],
        'splines': [],
        'stories': [],
        'triggers': [],
        'units': units,
        'volumes': [],
    }
    level['editor_metadata'] = convert_level.editor_metadata(level, LEVEL_RESOURCE)

    with open(os.path.join(MOD_DIR, LEVEL_FOLDER, 'world.level'), 'w', encoding='utf-8', newline='\n') as f:
        f.write(sjson.dumps(level))

    print('Placed %d units.' % len(units))

    for note in notes:
        print(note)


if __name__ == '__main__':
    main()
