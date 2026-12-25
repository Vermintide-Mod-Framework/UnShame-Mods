import argparse, json, math, os, re, sys, uuid, collections

import compiled_level
import sjson
import volume_types
import vt1_bundles
from vt1_bundles import name_hash, name_hash32

# Converts Vermintide 1's Red Moon Inn (levels/inn/world) to a source level for Vermintide 2's editor.
# It keeps what Vermintide 2 has: units, materials and effects are kept when the Modding Tools Content or the SDK's
# core has a resource of the same name, and the rest is left out and listed in the report.
#
# The compiled level only has hashes of names. Names are found by hashing:
#   the files of the Content and of the SDK's core, for resources
#   the strings of Vermintide 1's bundles (made by vt1_strings.py), for what Vermintide 2 doesn't have, and for keys
#   the lights in the units' files, for the names of lights
#   "<unit>_<n>", the editor's names for units
#
# Usage:
#   convert_level.py <Vermintide 1 dir> <Content dir> <SDK dir> <vt1 strings file> <out world.level> <out report>

INN_PACKAGE = 'resource_packages/levels/inn'
INN_LEVEL = 'levels/inn/world'

# The converted level, as the game names it
LEVEL_RESOURCE = 'levels/red_moon_inn/red_moon_inn/world'

# Where the editor's camera starts: in the inn's main room, looking along y and 10 degrees down
EDITOR_CAMERA = {
    'FarRange': 1000,
    'InterestPointDistance': 10,
    'OrthographicPlane': {'W': 1, 'X': 0, 'Y': 0, 'Z': 0},
    'OrthographicZoom': 10,
    'Pos': {'X': 0, 'Y': -8, 'Z': 3},
    'ProjectionType': 1,
    'Rot': {'W': 0.996195, 'X': -0.087156, 'Y': 0, 'Z': 0},
    'RotationSpeed': 0.003,
    'TranslationSpeed': 1,
}

# The navigation mesh's settings: those of Vermintide 2's keep
NAV_GEN_SETTINGS = {
    'altitudeTolerance': 0.5,
    'cellSize': 20,
    'consumeAllPrototypes': True,
    'consumeGwNavGenExclusiveObjectSets': True,
    'consumeGwNavGenObjectSets': True,
    'consumeLevelReferenceSeedPoints': True,
    'consumePhysicsMesh': True,
    'consumeStingrayNavMeshTriangles': False,
    'consumeTerrain': True,
    'consumeUnitsMode': 'All units without gwnavgenexcluded script data',
    'entityHeight': 1.6,
    'entityRadius': 0.38,
    'minNavigableSurface': 0.5,
    'rasterPrecision': 0.2,
    'slopeMax': 60,
    'stepMax': 0.6,
    'terrainSamplingInMeters': 10,
}

# Used for what the inn has and Vermintide 2 doesn't, where the level needs something there
SHADING_ENVIRONMENT = 'environment/honduras_keep_02'

# The keys of level settings that Vermintide 2's levels have. Timpani is Vermintide 1's sound system, which Vermintide 2 doesn't have.
LEVEL_SETTINGS_KEYS = ['num_background_units', 'shading_environment', 'sound_environment', 'timpani_sound_environment']

# Names of the inn's resources that neither game's strings have, found by trying names under the folders the inn uses
FOUND_NAMES = [
    'units/materials/g/generic_door_01',
    'units/architecture/inn/modular_assets/inn_doorframe_3x3m_01',
    'units/architecture/inn/modular_assets/inn_plaster_wall_4x2m_01',
    'units/architecture/inn/modular_assets/inn_stone_floor_2x4m_01',
]

# Units of the inn that Vermintide 2 doesn't have, and the unit of Vermintide 2 that is used instead
SKYDOME = 'units/skydome/skydome_hdr'

# Unit data that two copies of a unit in one place may differ in and still be one unit. Vermintide 1 gives each unit a
# smart object id of its own, and some copies have no collision.
IGNORED_COPY_DATA = {'smart_object_id', 'disable_physics'}

# Two units whose positions, rotations and scales differ by less than this are in the same place
SAME_PLACE = 0.0005

# Nodes whose poses in the level are kept. A bot jump assist's destination node is where bots land. A ledge's poses
# place its boxes
KEPT_NODE_POSES = {
    'destination',
    'g_gameplay_ledge_finger_box',
    'g_gameplay_ledge_respawn_box',
    'g_gameplay_ledge_trigger_box',
    'rp_gameplay_ledge_collision_box',
}

# Where Vermintide 1's ledge units have their boxes when the level doesn't pose them, from its compiled units. Vermintide
# 2's ledge units have them about 1 m further back. So a box the level doesn't pose gets Vermintide 1's place as a pose,
# or the character hangs away from the ledge.
_VT1_LEDGE_BOXES = [
    {'name': 'g_gameplay_ledge_finger_box', 'pos': [0, 1, 0.05], 'rot': [1, 0, 0, 0], 'scl': [1, 1, 1]},
    {'name': 'g_gameplay_ledge_respawn_box', 'pos': [0, 1.5, 0.55], 'rot': [1, 0, 0, 0], 'scl': [1, 1, 1]},
    {'name': 'g_gameplay_ledge_trigger_box', 'pos': [0, 0, -0.5], 'rot': [1, 0, 0, 0], 'scl': [1, 1, 1]},
]
VT1_DEFAULT_POSES = {
    'units/gameplay/ledges/gameplay_ledge_collision_box_01': _VT1_LEDGE_BOXES,
    'units/gameplay/ledges/gameplay_ledge_collision_box_01_toggleble': _VT1_LEDGE_BOXES,
}


def with_vt1_default_poses(unit_type, poses):
    """The poses with Vermintide 1's place for each node of VT1_DEFAULT_POSES that they don't pose."""
    posed = {p['name'] for p in poses}
    return poses + [dict(p) for p in VT1_DEFAULT_POSES.get(unit_type, []) if p['name'] not in posed]

# The unit that a light Vermintide 2's unit doesn't have is added as
LIGHT_UNIT = 'units/lights/light'

# The compiled scatter's fade method that the source calls scale
SCATTER_FADE_SCALE = 2
SUBSTITUTES = {
    'units/skydome/skydome': SKYDOME,
}

# The inn's own: these and INN_REPLACEMENTS, EFFECT_REPLACEMENTS and STAND_INS are used for the inn's package only
INN_SUBSTITUTES = {
    # The fur rug by the fireplace, which has no name in either game's strings. The mod has it, made by port_unit.py.
    '33e8fd23dbc55619': 'levels/red_moon_inn/units/bear_rug',
}

# Units of Vermintide 2 that the inn has its own copies of.
# Vermintide 2's chandelier has one light, the dim omni2 at the top. The inn's has a second, omni, which casts the shadows
# and sits at the centre of the rim. The mod's copy of the chandelier has both, so they swing with it: omni is at the
# mesh's omni_bottom node, and flickers.
# Vermintide 2 made the 4 m beams again as uneven logs, so what was put against Vermintide 1's straight beams doesn't meet
# them. The mod has Vermintide 1's beams, made by port_unit.py.
INN_REPLACEMENTS = {
    'units/props/inn/props_generic_chandelier_inn_01': ('levels/red_moon_inn/units/props_generic_chandelier_inn_01', {}),
    **{'units/architecture/generic/generic_wood_beam_4m_%02d' % n: ('levels/red_moon_inn/units/generic_wood_beam_4m_%02d' % n, {})
       for n in (1, 2, 3)},
}

# Effects of Vermintide 2 that the mod has its own copy of. The fireplace's copy keeps animating and showing at any distance:
# Vermintide 2's stops animating 5 m from the camera and hides at 35 m.
EFFECT_REPLACEMENTS = {
    'fx/environment_inn_fireplace': 'levels/red_moon_inn/fx/environment_inn_fireplace',
}

# Pieces of the inn that Vermintide 2 doesn't have, and the pieces of Vermintide 2's inn put in their place: for each, its unit,
# its position in the inn piece's own space, its scale along its own axes, and how far it is turned about z, in degrees. The inn pieces of both games have their origin at a corner: x along
# the piece, y through it and z up. The sizes are from Vermintide 1's compiled meshes and Vermintide 2's .bsi files.
STAND_INS = {
    # The inn's Red Moon sign, half burnt, with sparks and a small fire. Vermintide 2 only has it whole: the round sign
    # that Horn of Magnus hangs over the inn's door. It has the same rig, so it goes where the burnt one is.
    'c2f0983a0f402dfb': [('units/props/signs/sign_emp_round_02', [0, 0, 0], [1, 1, 1])],
    # The inn's inside door, which it opens with flow. Vermintide 2's wooden door stands in for the open one, at the door
    # snap of the merchant doorframe that stands in for the inn's. Closed there, it is turned as the inn's closed door is.
    '74196c3af84deed6': [('units/architecture/generic/doors/generic_wood_door_01', [0.2916, -0.0212, -0.0762], [1, 1, 1])],
    # A 4x4 m stone floor tile (0..4 along x, -4..0 along y). Vermintide 2's inn has a stone floor in its middle, 4.2 m wide.
    '6b9ad3bebc3d3260': [('units/architecture/inn/modular_assets/inn_mud_floor_4x4m_01', [2, -2, 0], [1, 1, 1])],
    # The same floor, 4 m along x and 2 m along y
    'units/architecture/inn/modular_assets/inn_stone_floor_2x4m_01': [
        ('units/architecture/inn/modular_assets/inn_mud_floor_4x4m_01', [2, -1, 0], [1, 0.5, 1])],
    # A plaster wall 2 m high: the 3 m one, lower
    'units/architecture/inn/modular_assets/inn_plaster_wall_4x2m_01': [
        ('units/architecture/inn/modular_assets/inn_plaster_wall_4x3m_01', [0, 0, 0], [1, 1, 2 / 3])],
    # A doorway 3 m wide and high in a 0.47 m wall (y -0.05..0.42): the merchant house's, which is as wide and high, in a wall
    # 0.29 m thick around y 0, moved to the middle of the inn's wall and made as thick. The inn's 4 m doorframe made smaller
    # has a door only 1.9 m high.
    'units/architecture/inn/modular_assets/inn_doorframe_3x3m_01': [
        ('units/architecture/merchant_interior/merchant_int_doorframe_3x3m_01', [0, 0.183, 0], [1, 1.6, 1])],
    # The front door, and inside it the floor (0..4 along x, -4..0 along y) with an opening 2 m wide down to the door (x 1..3,
    # y -2.2..0), where steps go down from the floor to a landing 1 m below it. Vermintide 2 has the door with the same frame for
    # the inn seen from outside: its door is 1 m higher, with steps down outside. Lowered 1.28 m, the door's top step is the
    # landing (z -1.03, to y -0.2) and its steps down are under the floor.
    # The keep's stone stairs, turned to go up away from the door, go from the landing to the floor: made 1.35 times as deep
    # so that their four steps reach y -2.2, as low as the landing is, and as wide as the opening. Their top is under the floor.
    '91f790f86abf8c11': [
        ('units/architecture/inn/modular_assets/inn_red_moon_front_door_outside_01', [0, 0, -1.28], [1, 1, 1]),
        ('units/architecture/hub/hub_stairs_02', [1.98, -0.511, -1.03], [1, 1.351, 0.971], 180),
        ('units/architecture/inn/modular_assets/inn_floor_wood_4x4m_01', [0, -2.2, 0], [1, 0.45, 1]),
        ('units/architecture/inn/modular_assets/inn_floor_wood_4x4m_01', [0, 0, 0], [0.2175, 0.55, 1]),
        ('units/architecture/inn/modular_assets/inn_floor_wood_4x4m_01', [3.13, 0, 0], [0.2175, 0.55, 1])],
}

# Pieces of STAND_INS that get no stand-in when they are in an object set. The inn has its inside door twice in one place:
# closed for the prologue, and open after it. Only the open one is kept.
NO_STAND_IN = {('74196c3af84deed6', 'flow_prologue')}

# What the inn's missing pieces are and what is done about them, for the report: (what it is, what is done). Most have no
# name, and were found from what is in them: their interactions, effects and textures.
INTERACTABLE = "Vermintide 2's interactables take its place later"
REWARD = "Vermintide 2's rewards take its place later"
DROPPED = 'Left out'
DECISIONS = {
    '1539b52a5947cf9e': ('The forge: an anvil with a Forge interaction', INTERACTABLE),
    '67b7f04822a93e53': ('The beer barrel, with the drink-beer interaction', INTERACTABLE),
    'a7e6d593fbf9b950': ('The contracts board', INTERACTABLE),
    'bba5204f40d04a30': ('The journal', INTERACTABLE),
    '28a7608ea378d5d4': ('A weapon rack with many swords, to interact with', INTERACTABLE),
    '74196c3af84deed6': ('The inside door, which the inn opens with flow',
                         'The closed one, for the prologue, is left out. The open one has a stand-in'),
    '922e9f0f7181b7ce': ('The anchors of the heroes\' rooms, with room_id 1 to 4', 'To be decided'),
    '1d154654f8765b8e': ('A wall plaque: Ubersreik\'s arms, with notices pinned beside it', REWARD),
    '2d76ddf99c180e8d': ('A wall plaque: towers and crossed keys, with notices pinned beside it', REWARD),
    '8cf2303d5d610761': ('A round painted shield with a sword', REWARD),
    '19d892bb8c0e32f9': ('A piece of the Drachenfels DLC, probably a trophy', REWARD),
    '8c001ad7a12311f7': ('A torch with an Empire greatsword', REWARD),
    '9d458644a1f68911': ('A torch with a dwarf helmet, axe and hammer', REWARD),
    'adcae9212f59ccc0': ('A torch with an executioner sword', REWARD),
    '5c2918816057a706': ('Probably an invisible marker: it has no textures', DROPPED),
    '241904ffe4a89865': ('A wall torch', DROPPED),
    'a9a0c245db34f2b9': ('Probably light rays through the windows', DROPPED),
    'b0e280ba2b14137d': ('Probably light rays through the windows', DROPPED),
    'caa775dc2b2af811': ('Probably light rays through the windows', DROPPED),
    '29ea8fb980816d15': ('Probably light rays through the windows', DROPPED),
    'c6dc7fac3e97651d': ('Probably smoke or dust', DROPPED),
    '25130bc88ea78193': ('Not known', DROPPED),
    'a9d37d9c': ('Not known', DROPPED),
    'b8453cfe': ('A key of the inside door\'s script data', DROPPED),
}
DECISIONS.update({'units/gameplay/difficulty_banner_%02d' % n: (
    "Vermintide 1's difficulty banner", "Vermintide 2's banners take its place later") for n in (1, 2, 3, 4)})

# The editor names a placed unit after its type, with a number
MAX_UNIT_NUMBER = 3000

# Ids of the converted units, made from the hashes of the inn's ids so that they are the same on every run
ID_NAMESPACE = uuid.UUID('5e6d1c3a-3b8e-4f43-9a51-7a0d5c1f2e60')


def volume_id(k):
    """The id of the converted level's volume k (its place in the compiled level)."""
    return str(uuid.uuid5(ID_NAMESPACE, 'volume %d' % k))


def read_resource_names(root, prefix=''):
    """{hash: (name, {extensions})} of the files under a folder of resources."""
    names = {}

    for folder, _, files in os.walk(root):
        for f in files:
            rel = os.path.relpath(os.path.join(folder, f), root).replace(os.sep, '/')
            name, ext = os.path.splitext(prefix + rel)
            entry = names.setdefault(name_hash(name), (name, set()))
            entry[1].add(ext[1:])

    return names


def read_strings(path):
    """{hash64: string} and {hash32: string} of the strings of Vermintide 1's bundles."""
    by64, by32 = {}, {}

    for line in open(path, encoding='utf8'):
        h, s = line.rstrip('\n').split(' ', 1)
        h = int(h, 16)
        by64[h] = s
        by32.setdefault(h >> 32, s)

    return by64, by32


def read_words(root, by32):
    """Adds the words of the Lua files under a folder to {hash32: word}: the keys of script data and level settings are in them."""
    for folder, _, files in os.walk(root):
        for f in files:
            if f.endswith('.lua'):
                text = open(os.path.join(folder, f), encoding='utf8', errors='replace').read()

                for word in set(re.findall(r'[A-Za-z_][A-Za-z0-9_]{2,}', text)):
                    by32.setdefault(name_hash32(word), word)


def numbered_variants(names, exts):
    """{hash: name} of the names of these kinds with their last number changed: Vermintide 1 has units, materials and
    effects that Vermintide 2 has others of the same series of."""
    out = {}

    for name, kinds in names.values():
        if not kinds & exts:
            continue

        m = re.fullmatch(r'(.*?)(\d+)', name)

        if not m:
            continue

        stem, digits = m.groups()

        for n in range(100):
            variant = '%s%0*d' % (stem, len(digits), n)
            out.setdefault(name_hash(variant), variant)

    return out


class Converter:

    def __init__(self, vt1_dir, content_dir, sdk_dir, strings_path, vt1_level=INN_LEVEL, level_resource=LEVEL_RESOURCE,
                 package=INN_PACKAGE, shading_environment=None, substitutes=None, replacements=None, nav_tag_volumes=None):
        """vt1_level is the level of Vermintide 1's package to convert, level_resource the name of the converted level.
        shading_environment is the level's environment converted by convert_environment.py, used when Vermintide 2 doesn't
        have the level's own. substitutes are more units of Vermintide 1 that the mod has made: {name or hash: unit}.
        replacements are units of Vermintide 2 that the mod has its own copies of, for the level to use instead: {unit:
        copy}. nav_tag_volumes is the level's world_nav_tag_volumes.lua from Vermintide 1, decompiled, for the types of
        its volumes (see volume_types.py)."""
        self.package = package
        self.nav_tag_text = open(nav_tag_volumes, encoding='utf8').read() if nav_tag_volumes else None
        self.shading_environment = shading_environment
        inn = package == INN_PACKAGE
        self.substitutes = dict(SUBSTITUTES, **(INN_SUBSTITUTES if inn else {}), **(substitutes or {}))
        self.replacements = dict(INN_REPLACEMENTS if inn else {},
                                 **{old: (new, {}) for old, new in (replacements or {}).items()})
        self.effect_replacements = EFFECT_REPLACEMENTS if inn else {}
        self.stand_ins = STAND_INS if inn else {}
        self.content_dir = content_dir
        self.vt1_level = vt1_level
        self.level_resource = level_resource
        self.resources = read_resource_names(content_dir)
        self.resources.update(read_resource_names(os.path.join(sdk_dir, 'sdk', 'core'), 'core/'))
        self.vt1_names, self.words = read_strings(strings_path)
        read_words(os.path.join(content_dir, 'scripts'), self.words)
        read_words(os.path.join(sdk_dir, 'sdk', 'core'), self.words)

        for key in LEVEL_SETTINGS_KEYS:
            self.words[name_hash32(key)] = key

        # Names for what Vermintide 2 doesn't have, for the report
        for h, name in numbered_variants(self.resources, {'unit', 'material', 'particles'}).items():
            self.vt1_names.setdefault(h, name)

        for name in FOUND_NAMES:
            self.vt1_names[name_hash(name)] = name

        self.unit_files = {}

        data, self.source = vt1_bundles.newest_resource(os.path.join(vt1_dir, 'bundle'), '%016x' % name_hash(package),
                                                        vt1_level, 'level')
        self.level = compiled_level.Level(data)

        # What is left out, for the report: {kind: Counter(name)}
        self.missing = collections.defaultdict(collections.Counter)
        self.substituted = collections.Counter()
        self.where = collections.defaultdict(list)
        self.renamed_lights = collections.Counter()
        self.light_units = collections.Counter()
        self.lights_off = collections.Counter()
        self.stood_in = collections.Counter()
        self.stand_in_ids = set()
        self.poses_left_out = collections.Counter()
        self.notes = []

    # Names

    def resource(self, h, ext):
        """The name of a resource of Vermintide 2 of this hash and kind, or None."""
        entry = self.resources.get(h)
        return entry[0] if entry and ext in entry[1] else None

    def vt1_name(self, h):
        return self.vt1_names.get(h, '%016x' % h)

    def word(self, h):
        return self.words.get(h)

    def unit_file(self, unit_type):
        if unit_type not in self.unit_files:
            path = os.path.join(self.content_dir, unit_type + '.unit')

            if not os.path.exists(path):
                path = None

            self.unit_files[unit_type] = sjson.loads(open(path, encoding='utf8').read()) if path else {}

        return self.unit_files[unit_type]

    def unit_names(self, units, types):
        """The units' names: the editor's "<unit>_<n>", or a name of Vermintide 1's strings, or one made here."""
        wanted = collections.defaultdict(set)

        for k, u in enumerate(units):
            wanted[types[k]].add(u['name'])

        found = {}

        for unit_type, hashes in wanted.items():
            if unit_type is None:
                continue

            base = unit_type.rsplit('/', 1)[-1]

            for n in range(MAX_UNIT_NUMBER):
                guess = base if n == 0 else '%s_%d' % (base, n)
                h = name_hash(guess)

                if h in hashes:
                    found[h] = guess
                    hashes.discard(h)

                    if not hashes:
                        break

        names, used, made = [], set(), 0

        for k, u in enumerate(units):
            name = found.get(u['name']) or self.vt1_names.get(u['name'])

            if name is None or name in used:
                base = (types[k] or 'unit').rsplit('/', 1)[-1]
                name = '%s_vt1_%d' % (base, k)
                made += 1

            used.add(name)
            names.append(name)

        if made:
            self.notes.append('%d units have a name made here: their names in Vermintide 1 are not found from their hashes.' % made)

        return names

    def data_key(self, path):
        """The key of a script data path, as the editor writes it: parts joined with dots, and indices of arrays in [ ]."""
        key = ''

        for part in path:
            word = self.word(part)

            if word is None and part < 0x10000:
                key += '[%d]' % part
            elif word is None:
                return None
            else:
                key += ('.' if key else '') + word

        return key

    # Sections

    def units(self):
        units = self.level.units()
        types = [self.resource(u['type'], 'unit') for u in units]
        extra = []
        set_names, unit_sets, _ = self.level.object_sets()
        set_names = {name_hash32(n): n for n in set_names}

        for k, u in enumerate(units):
            substitute = self.substitutes.get(self.vt1_name(u['type']))

            if types[k] is None and substitute:
                types[k] = substitute
                self.substituted[(self.vt1_name(u['type']), substitute)] += 1

            stand_ins = self.stand_ins.get(self.vt1_name(u['type']))

            if any((self.vt1_name(u['type']), set_names[s]) in NO_STAND_IN for s in unit_sets[k]):
                stand_ins = None

            if types[k] is None and stand_ins:
                # The first stand-in takes the inn piece's place in the level, the others are added after the inn's units.
                # All of them are placed from where the inn piece is.
                piece = dict(u)

                for n, (unit_type, offset, scale, *turn) in enumerate(stand_ins):
                    placed = {
                        'id': piece['id'] if n == 0 else name_hash('%016x/%d' % (piece['id'], n)),
                        'pos': [p + d for p, d in zip(piece['pos'], rotate(piece['rot'], [o * s for o, s in zip(offset, piece['scl'])]))],
                        'rot': multiply(piece['rot'], z_rotation(turn[0] if turn else 0)),
                        'scl': [a * b for a, b in zip(piece['scl'], scale)],
                    }
                    self.stood_in[(self.vt1_name(u['type']), unit_type)] += 1
                    self.stand_in_ids.add(str(uuid.uuid5(ID_NAMESPACE, '%016x' % placed['id'])))

                    if n == 0:
                        types[k] = unit_type
                        u.update(placed)
                    else:
                        extra.append((placed, unit_type))

        names = self.unit_names(units, types)
        unit_data = self.level.unit_data()
        node_poses = self.level.node_poses()
        kept_nodes = {name_hash32(n): n for n in KEPT_NODE_POSES}
        out, index = [], {}

        for k, u in enumerate(units):
            if types[k] is None:
                name = self.vt1_name(u['type'])
                self.missing['unit'][name] += 1
                sets = ', '.join(set_names[s] for s in unit_sets[k])
                self.where[name].append('at %s%s' % (' '.join('%.2f' % v for v in u['pos']), ', in ' + sets if sets else ''))
                continue

            # Vermintide 1 gives most units a material, which is one of the unit's own: in Vermintide 2 a unit's material
            # replaces all of its materials, and only the skydome has one, which the editor sets from its settings
            material = types[k] if types[k] == SKYDOME else ''

            data = {}
            for path, _, value in unit_data.get(k, []):
                key = self.data_key(path)

                if key is None:
                    self.missing['script data key'][' '.join('%08x' % p for p in path)] += 1
                else:
                    data[key] = value

            # Vermintide 2 has no lorebook pages, so a spawner of them can spawn painting scraps instead
            if data.get('lorebook_page') is True:
                data['painting_scrap'] = True

            poses = []
            for p in node_poses.get(k, []):
                if p['node'] in kept_nodes:
                    poses.append({'name': kept_nodes[p['node']], 'pos': p['pos'], 'rot': p['rot'], 'scl': p['scl']})
                else:
                    self.poses_left_out[types[k]] += 1

            poses = with_vt1_default_poses(types[k], poses)
            index[k] = len(out)
            out.append({
                'cameras': {},
                'data': data,
                'id': str(uuid.uuid5(ID_NAMESPACE, '%016x' % u['id'])),
                'lights': {},
                'material': material,
                'materials': {},
                'name': names[k],
                'pos': u['pos'],
                'rot': u['rot'],
                'scl': u['scl'],
                'type': types[k],
            })

            if poses:
                out[-1]['sub_orientations'] = poses

        used = {u['name'] for u in out}

        for n, (placed, unit_type) in enumerate(extra):
            name = '%s_stand_in_%d' % (unit_type.rsplit('/', 1)[-1], n + 1)

            while name in used:
                name += '_'

            used.add(name)
            out.append({
                'cameras': {},
                'data': {},
                'id': str(uuid.uuid5(ID_NAMESPACE, '%016x' % placed['id'])),
                'lights': {},
                'material': '',
                'materials': {},
                'name': name,
                'pos': placed['pos'],
                'rot': placed['rot'],
                'scl': placed['scl'],
                'type': unit_type,
            })

        self.add_lights(out, index)
        return self.without_duplicates(out, index)

    def without_duplicates(self, units, index):
        """The units without copies of others: the same unit in the same place, which the editor's level check reports
        as duplicate units whatever their settings. Vermintide 1's copies can be a tenth of a millimetre apart. A copy with
        the same settings, or settings that differ only in IGNORED_COPY_DATA, is left out. The unit that's kept collides
        if either of them does. A copy with other settings of its own (as a spawner with another terror event id) is kept,
        a millimetre higher, so the check doesn't take it for the other."""
        kept, of_type, out_of = [], collections.defaultdict(list), {}

        def settings(u):
            data = {k: v for k, v in u['data'].items() if k not in IGNORED_COPY_DATA}
            return json.dumps([data, u['lights']], sort_keys=True)

        def find_same(u):
            pose = u['pos'] + u['rot'] + u['scl']

            for i in of_type[u['type']]:
                other = kept[i]

                if all(abs(v - w) < SAME_PLACE for v, w in zip(pose, other['pos'] + other['rot'] + other['scl'])):
                    return i

            return None

        for k, u in enumerate(units):
            same = find_same(u)

            while same is not None and settings(kept[same]) != settings(u):
                self.notes.append('%s is in the same place as %s, with settings of its own: it is moved 1 mm up.' % (
                    u['name'], kept[same]['name']))
                u['pos'][2] += 0.001
                same = find_same(u)

            if same is not None:
                self.notes.append('%s is a copy of %s, in the same place: it is left out.' % (u['name'], kept[same]['name']))
                out_of[k] = same

                if not u['data'].get('disable_physics'):
                    kept[same]['data'].pop('disable_physics', None)

                continue

            of_type[u['type']].append(len(kept))
            out_of[k] = len(kept)
            kept.append(u)

        return kept, {vt1: out_of[k] for vt1, k in index.items()}

    def add_lights(self, units, index):
        lights_of = collections.defaultdict(list)

        for unit_index, name_h, light in self.level.lights():
            if unit_index in index:
                lights_of[unit_index].append((self.word(name_h) or '%08x' % name_h, name_h, light))

        for unit_index, lights in lights_of.items():
            unit = units[index[unit_index]]
            # The lights of the unit the level ends up with: a replaced unit is given its replacement afterwards
            final_type = self.replacements.get(unit['type'], (unit['type'],))[0]
            defaults = self.unit_file(final_type).get('lights', {})
            names = {name_hash32(n): n for n in defaults}
            given, left = {}, []

            if len(lights) > len(defaults):
                # Vermintide 2's unit has fewer lights than the inn sets. The unit's own lights move with it (a chandelier
                # swings), so they get the inn's lights that show most: those that cast shadows, then the brightest.
                ranked = sorted(lights, key=lambda l: (l[2]['cast_shadows'], l[2]['intensity']), reverse=True)
                given = dict(zip(defaults, ranked))
                left = ranked[len(given):]
            else:
                for vt1_name, name_h, light in lights:
                    if name_h in names:
                        given[names[name_h]] = (vt1_name, name_h, light)
                    else:
                        left.append((vt1_name, name_h, light))

                # Vermintide 2 renamed the light of some units: a unit with one light that the inn sets one light on
                # gets that light's settings
                if len(defaults) == 1 and len(lights) == 1 and left:
                    given[next(iter(defaults))] = left.pop()

            for name, (vt1_name, name_h, light) in given.items():
                if name_hash32(name) != name_h:
                    self.renamed_lights[(unit['type'], vt1_name, name)] += 1

                unit['lights'][name] = self.light_settings(defaults[name], light)

            # The inn's other lights are added as light units, where the unit is. A light the inn turns off (intensity 0)
            # is left out.
            for vt1_name, _, light in left:
                if light['intensity'] == 0:
                    self.lights_off[(unit['type'], vt1_name)] += 1
                else:
                    units.append(self.light_unit(unit, vt1_name, light))
                    self.light_units[(unit['type'], vt1_name)] += 1

    def light_unit(self, owner, vt1_name, light):
        """A light unit with a light the inn sets on a unit that Vermintide 2's unit doesn't have, at the unit's place."""
        unit_id = str(uuid.uuid5(ID_NAMESPACE, 'light %s %s' % (owner['id'], vt1_name)))
        self.stand_in_ids.add(unit_id)
        light_name = next(iter(self.unit_file(LIGHT_UNIT)['lights']))

        return {
            'cameras': {},
            'data': {},
            'id': unit_id,
            'lights': {light_name: self.light_settings(self.unit_file(LIGHT_UNIT)['lights'][light_name], light)},
            'material': '',
            'materials': {},
            'name': '%s_%s' % (owner['name'], vt1_name),
            'pos': list(owner['pos']),
            'rot': list(owner['rot']),
            'scl': [1, 1, 1],
            'type': LIGHT_UNIT,
        }

    def light_settings(self, default, light):
        """A light's settings: the unit file's, with those the inn sets."""
        material = ''

        if light['material']:
            material = self.resource(light['material'], 'material')

            if material is None:
                self.missing['material of a light'][self.vt1_name(light['material'])] += 1
                material = ''

        settings = dict(default)
        settings.pop('node', None)
        settings.update({k: v for k, v in light.items() if k != 'material'})
        settings['material'] = material
        settings.setdefault('box_min', [-10, 0, -10])
        settings.setdefault('box_max', [10, 10, 10])
        settings.setdefault('falloff_exponent', 0)

        # Vermintide 1's lights have no volumetric intensity: it has no volumetric fog
        settings['volumetric_intensity'] = 0
        return settings

    def particle_effects(self):
        out, index = [], {}

        for k, p in enumerate(self.level.particle_effects()):
            effect = self.resource(p['effect'], 'particles')

            if effect is None:
                name = self.vt1_name(p['effect'])
                self.missing['particle effect'][name] += 1
                self.where[name].append('at %s' % ' '.join('%.2f' % v for v in p['pos']))
                continue

            index[k] = len(out)
            out.append({
                'effect': self.effect_replacements.get(effect, effect),
                'id': str(uuid.uuid5(ID_NAMESPACE, 'particle %d' % k)),
                'pos': p['pos'],
                'rot': p['rot'],
                'scl': p['scl'],
                'spawn': p['spawn'],
            })

        return out, index

    def volumes(self):
        out = []
        types = volume_types.level_volume_types(self.level, self.content_dir, self.nav_tag_text)

        for volume_type in sorted(set(types.values())):
            self.notes.append('Volumes of the type %s: %d.' % (volume_type, sum(1 for t in types.values() if t == volume_type)))

        if self.nav_tag_text is None:
            self.notes.append('No world_nav_tag_volumes.lua was given: only the volumes that are collision have a type.')

        for k, v in enumerate(self.level.volumes()):
            name = self.word(v['name'])

            if name is None:
                name = 'volume_vt1_%d' % k
                self.missing['volume name'][('%08x' % v['name'])] += 1

            pos, rot, scl = matrix_pose(v['matrix'])
            out.append({
                'bottom': v['box_min'][2],
                'cap_triangulation': [i + 1 for t in v['triangles'] for i in t],
                'id': volume_id(k),
                'name': name,
                'points': [[x, y, 0] for x, y in v['points']],
                'pos': pos,
                'rot': rot,
                'scl': scl,
                'top': v['box_max'][2],
                'type': types.get(k, 'default'),
            })

        return out

    def object_sets(self, units, unit_index, effects, effect_index):
        names, unit_sets, effect_sets = self.level.object_sets()
        by_hash = {name_hash32(n): n for n in names}
        out = {n: [] for n in names}

        for k, sets in enumerate(unit_sets):
            for s in sets:
                # A unit left out as a copy is in its sets as the unit it is a copy of
                if k in unit_index and units[unit_index[k]]['id'] not in out[by_hash[s]]:
                    out[by_hash[s]].append(units[unit_index[k]]['id'])

        for k, sets in enumerate(effect_sets):
            for s in sets:
                if k in effect_index:
                    out[by_hash[s]].append(effects[effect_index[k]]['id'])

        return out

    def level_settings(self):
        settings = {}

        for path, _, value in self.level.level_settings():
            key = self.data_key(path)

            if key == 'num_background_units':
                settings[key] = int(value)
            elif key == 'shading_environment':
                if self.resource(name_hash(value), 'shading_environment'):
                    settings[key] = value
                elif self.shading_environment:
                    self.notes.append('The shading environment %s is not in Vermintide 2: its conversion, %s, is used.' % (
                        value, self.shading_environment))
                    settings[key] = self.shading_environment
                else:
                    self.missing['shading environment'][value] += 1
                    self.notes.append('The shading environment %s is not in Vermintide 2: %s is used.' % (value, SHADING_ENVIRONMENT))
                    settings[key] = SHADING_ENVIRONMENT
            else:
                self.notes.append('Level setting %s = "%s" is left out.' % (key or ' '.join('%08x' % p for p in path), value))

        return settings

    def scatter(self, units, unit_index):
        """The scatter: a pool of each unit Vermintide 2 has, its instances in groups of the units they were painted on,
        each instance in its unit's own space (the compiled scatter has them in the world's)."""
        pools = []

        for pool in self.level.scatter():
            unit = self.resource(pool['unit'], 'unit') or self.substitutes.get(self.vt1_name(pool['unit']))

            if unit is None:
                self.missing['scatter unit'][self.vt1_name(pool['unit'])] += len(pool['instances'])
                continue

            if pool['fade_method'] != SCATTER_FADE_SCALE:
                self.notes.append('Scatter of %s fades with method %d, which is given as scale.' % (unit, pool['fade_method']))

            groups = {}

            for instance in pool['instances']:
                k = unit_index.get(instance['unit'])

                if k is None:
                    self.missing['scatter on a unit left out'][unit] += 1
                    continue

                owner = units[k]
                group = groups.setdefault(owner['id'], {'pos': list(owner['pos']), 'rot': list(owner['rot']),
                                                        'scl': list(owner['scl']), 'units': []})
                inverse = conjugate(owner['rot'])
                local = rotate(inverse, [p - o for p, o in zip(instance['pos'], owner['pos'])])
                group['units'].append({
                    'brush_normal': [0, 0, 0],
                    'pos': [v / s for v, s in zip(local, owner['scl'])],
                    'rot': multiply(inverse, instance['rot']),
                })

            pools.append({
                'fade_from': pool['fade_from'],
                'fade_method': 'scale',
                'fade_range': pool['fade_range'],
                'fade_to': pool['fade_to'],
                'groups': groups,
                'spawn_distance': pool['spawn_distance'],
                'unit': unit,
                'unspawn_distance': pool['unspawn_distance'],
            })

        return pools

    def convert(self):
        units, unit_index = self.units()
        effects, effect_index = self.particle_effects()

        level = {
            'flow': {'nodes': []},
            'level_references': [],
            'level_settings': self.level_settings(),
            'object_sets': self.object_sets(units, unit_index, effects, effect_index),
            'overrides': [],
            'particle_effects': effects,
            'prototypes': [],
            'replays': [],
            'scatter': self.scatter(units, unit_index),
            'sounds': [],
            'splines': [],
            'stories': [],
            'triggers': [],
            'units': units,
            'volumes': self.volumes(),
        }
        level['editor_metadata'] = editor_metadata(level, self.level_resource)

        for old, (new, _) in sorted(self.replacements.items()):
            self.notes.append('%s is replaced with the copy %s.' % (old, new))

        replace_units(level, self.replacements)
        self.notes.append('Units keep their own materials: the material Vermintide 1 gives %d units is one of their own, '
                          'or the one of their Vermintide 1 version.' % sum(1 for u in self.level.units() if u['material']))

        for what, count in self.level.counts().items():
            if count is None:
                self.notes.append('Not converted: %s (how many is not known).' % what)
            elif count:
                self.notes.append('Not converted: %s (%d).' % (what, count))

        return level

    def report(self, level):
        lines = ['%s: what the conversion left out' % self.level_resource, '',
                 'From %s, %s in %s.' % (self.vt1_level, os.path.basename(self.source), self.package),
                 'Kept: %d of %d units, %d of %d particle effects, %d volumes, %d object sets.' % (
                     len(level['units']), self.level.head[compiled_level.HEADER_UNITS],
                     len(level['particle_effects']), self.level.head[compiled_level.HEADER_PARTICLES],
                     len(level['volumes']), len(level['object_sets'])),
                 '']

        for note in self.notes:
            lines.append(note)

        for (vt1, vt2), count in sorted(self.substituted.items()):
            lines.append('%s is not in Vermintide 2: %s is used%s.' % (vt1, vt2, ' (x%d)' % count if count > 1 else ''))

        for (vt1, vt2), count in sorted(self.stood_in.items()):
            lines.append('%s is not in Vermintide 2: %s stands in for it%s.' % (vt1, vt2, ' (x%d)' % count if count > 1 else ''))

        for (unit_type, vt1, vt2), count in sorted(self.renamed_lights.items()):
            lines.append('%s calls its light %s in Vermintide 2, not %s: the settings are given to %s%s.' % (
                unit_type, vt2, vt1, vt2, ' (x%d)' % count if count > 1 else ''))

        for (unit_type, vt1), count in sorted(self.light_units.items()):
            lines.append('%s has too few lights in Vermintide 2 for its light %s: a %s with its settings is added where the unit is%s.' % (
                unit_type, vt1, LIGHT_UNIT, ' (x%d)' % count if count > 1 else ''))

        for (unit_type, vt1), count in sorted(self.lights_off.items()):
            lines.append('%s has too few lights in Vermintide 2 for its light %s: the inn turns it off, so it is left out%s.' % (
                unit_type, vt1, ' (x%d)' % count if count > 1 else ''))

        for unit_type, count in sorted(self.poses_left_out.items()):
            lines.append('%s: %d node poses left out (only the poses of %s are kept).' % (
                unit_type, count, ', '.join(sorted(KEPT_NODE_POSES))))

        if getattr(self.level, 'box_lights', 0):
            lines.append('Box lights the level sets: %d, left out (where Vermintide 1 keeps the box is not known); their '
                         'units keep their own lights.' % self.level.box_lights)

        for kind in sorted(self.missing):
            lines.append('')
            lines.append('Not in Vermintide 2 (%s):' % kind)

            for name, count in sorted(self.missing[kind].items()):
                lines.append('  %s%s' % (name, ' (x%d)' % count if count > 1 else ''))

                if name in DECISIONS:
                    lines.append('    %s. %s.' % DECISIONS[name])

                if kind in ('unit', 'particle effect'):
                    lines.extend('    ' + w for w in self.where[name])

        return '\n'.join(lines) + '\n'


def replace_units(level, replacements):
    """Gives the units of replacements their replacement, in what the game reads and in what the editor reads, and gives
    replacements that are in the level already the materials replacements gives them. Returns how many units were changed."""
    slots_of = {new: slots for new, slots in replacements.values()}
    changed = 0

    for u in level['units']:
        before = (u['type'], u['materials'])

        if u['type'] in replacements:
            u['type'] = replacements[u['type']][0]

        if u['type'] in slots_of:
            u['materials'] = dict(slots_of[u['type']])

        if (u['type'], u['materials']) != before:
            changed += 1

    for u in level['editor_metadata']['Units']:
        if u['Type'] in replacements:
            u['Type'] = replacements[u['Type']][0]
            u['Path'] = u['Type']

        if u['Type'] in slots_of:
            u['MaterialSlots'] = dict(slots_of[u['Type']])

    return changed


def _vector(v):
    return {'X': v[0], 'Y': v[1], 'Z': v[2]}


def _rotation(q):
    return {'X': q[0], 'Y': q[1], 'Z': q[2], 'W': q[3]}


def _placed(item, layer, path):
    """What the editor keeps of anything placed in the level."""
    return {
        'Id': item['id'],
        'Layer': layer,
        'Path': path,
        'Pivot': _vector([0, 0, 0]),
        'Pos': _vector(item['pos']),
        'Rot': _rotation(item['rot']),
        'Scl': _vector(item['scl']),
    }


def _editor_light(light):
    """A light as the editor keeps it: its color in 0 to 255, its angles in degrees and its material as MaterialResource."""
    return {
        'BoxMax': _vector(light['box_max']),
        'BoxMin': _vector(light['box_min']),
        'CastShadows': light['cast_shadows'],
        'Color': {'R': round(light['color'][0] * 255), 'G': round(light['color'][1] * 255), 'B': round(light['color'][2] * 255), 'A': 255},
        'FalloffEnd': light['falloff_end'],
        'FalloffExponent': light['falloff_exponent'],
        'FalloffStart': light['falloff_start'],
        'Intensity': light['intensity'],
        'Material': '',
        'MaterialResource': light['material'],
        'SpotAngleEnd': math.degrees(light['spot_angle_end']),
        'SpotAngleStart': math.degrees(light['spot_angle_start']),
        'Type': light['type'],
        'VolumetricIntensity': light['volumetric_intensity'],
    }


def _editor_scatter(pools):
    """The scatter as the editor keeps it: each pool's settings, and the instances of each group, by their unit."""
    settings, data = {}, {}

    for pool in pools:
        settings[pool['unit']] = {
            'ScaleFadeMethod': {'FadeRange': pool['fade_range'], 'HiddenScaleFactor': pool['fade_from'],
                                'VisibleScaleFactor': pool['fade_to']},
            'SelectedFadeMethod': 'ScaleFadeMethod',
            'SlideZFadeMethod': {'FadeRange': 5, 'HiddenOffset': -1, 'VisibleOffset': 0},
            'SpawnDistance': pool['spawn_distance'],
            'UnspawnDistance': pool['unspawn_distance'],
        }

        for group_id, group in pool['groups'].items():
            data.setdefault(group_id, {})[pool['unit']] = [
                {'BrushNormal': _vector(u['brush_normal']), 'Position': _vector(u['pos']), 'Rotation': _rotation(u['rot'])}
                for u in group['units']]

    return {'Dirty': False, 'PoolSettings': settings, 'ScatterData': data}


def editor_metadata(level, level_resource=LEVEL_RESOURCE):
    """What the editor reads the level from. The rest of the level is what the game reads, and the editor writes it from this
    when the level is saved. The editor has the skydome in its settings, not with the units."""
    units = []

    for u in level['units']:
        if u['type'] == SKYDOME:
            continue

        item = _placed(u, 'Default', u['type'])
        item.update({
            'Cameras': {},
            'Lights': {name: _editor_light(light) for name, light in u['lights'].items()},
            'MaterialSlots': dict(u['materials']),
            'Name': u['name'],
            'OverridePoses': {p['name']: {'Pos': _vector(p['pos']), 'Rot': _rotation(p['rot']), 'Scl': _vector(p['scl'])}
                              for p in u.get('sub_orientations', [])},
            'ScriptData': dict(u['data']),
            'StoryOverridePoses': {},
            'Type': u['type'],
        })
        units.append(item)

    effects = []

    for k, p in enumerate(level['particle_effects']):
        item = _placed(p, 'fx', 'particleeffect')
        item.update({'Effect': p['effect'], 'Name': 'particle_effect_%d' % (k + 1), 'Spawn': p['spawn']})
        effects.append(item)

    volumes = []

    for v in level['volumes']:
        item = _placed(v, 'volumes', 'volume')
        item.update({
            'Bottom': v['bottom'],
            'CapTriangulation': v['cap_triangulation'],
            'Name': v['name'],
            'Points': [_vector(p) for p in v['points']],
            'Top': v['top'],
            'Type': v['type'],
        })
        volumes.append(item)

    nav_data = 'navigation\\' + level_resource.replace('/', '\\')

    return {
        'Flow': {'Connections': [], 'Groups': [], 'Nodes': []},
        'Groups': [],
        'GwNavGenSettings': dict(NAV_GEN_SETTINGS, generatedNavDataPath=nav_data),
        'Layers': ['Default', 'fx', 'volumes'],
        'LevelObjectSets': {
            'NestedSetNamesBySetName': {},
            'ObjectIdsBySetName': level['object_sets'],
            'VisibleSetNames': sorted(level['object_sets']),
        },
        'LevelReferences': [],
        'LightBakeSettings': {'ExcludedObjectSets': [], 'Layers': []},
        'LuaPluginObjects': [],
        'Notes': [],
        'Overrides': [],
        'ParticleEffects': effects,
        'PositionMarkers': [],
        'Prototypes': [],
        'Replays': [],
        'Scatter': _editor_scatter(level['scatter']),
        'Settings': {
            'FrozenLayers': [],
            'HiddenLayers': [],
            'HiddenObjects': [],
            'LastHiddenObjects': [],
            'ShadingEnvironment': level['level_settings'].get('shading_environment', SHADING_ENVIRONMENT),
            'SkydomeUnit': SKYDOME,
        },
        'Sounds': [],
        'Splines': [],
        'Stories': [],
        'Transients': {'Camera': dict(EDITOR_CAMERA)},
        'Triggers': [],
        'Units': units,
        'Volumes': volumes,
    }


def conjugate(q):
    """The opposite rotation of a unit quaternion (x, y, z, w)."""
    return [-q[0], -q[1], -q[2], q[3]]


def rotate(q, v):
    """A vector turned by a rotation (x, y, z, w)."""
    x, y, z, w = q
    # v + 2w (q x v) + 2 q x (q x v)
    cx, cy, cz = y * v[2] - z * v[1], z * v[0] - x * v[2], x * v[1] - y * v[0]
    dx, dy, dz = y * cz - z * cy, z * cx - x * cz, x * cy - y * cx
    return [v[0] + 2 * (w * cx + dx), v[1] + 2 * (w * cy + dy), v[2] + 2 * (w * cz + dz)]


def multiply(a, b):
    """The rotation b, then a (x, y, z, w)."""
    ax, ay, az, aw = a
    bx, by, bz, bw = b
    return [aw * bx + ax * bw + ay * bz - az * by,
            aw * by - ax * bz + ay * bw + az * bx,
            aw * bz + ax * by - ay * bx + az * bw,
            aw * bw - ax * bx - ay * by - az * bz]


def z_rotation(degrees):
    half = math.radians(degrees) / 2
    return [0, 0, math.sin(half), math.cos(half)]


def matrix_pose(m):
    """Position, rotation (x, y, z, w) and scale of a matrix whose rows are the axes and then the position."""
    axes = [m[i][0:3] for i in range(3)]
    scl = [math.sqrt(sum(c * c for c in a)) for a in axes]
    r = [[axes[i][j] / scl[i] for j in range(3)] for i in range(3)]

    # The rows are the axes, so the rotation matrix's columns are r's rows
    m00, m01, m02 = r[0][0], r[1][0], r[2][0]
    m10, m11, m12 = r[0][1], r[1][1], r[2][1]
    m20, m21, m22 = r[0][2], r[1][2], r[2][2]
    trace = m00 + m11 + m22

    if trace > 0:
        s = math.sqrt(trace + 1) * 2
        q = [(m21 - m12) / s, (m02 - m20) / s, (m10 - m01) / s, s / 4]
    elif m00 > m11 and m00 > m22:
        s = math.sqrt(1 + m00 - m11 - m22) * 2
        q = [s / 4, (m01 + m10) / s, (m02 + m20) / s, (m21 - m12) / s]
    elif m11 > m22:
        s = math.sqrt(1 + m11 - m00 - m22) * 2
        q = [(m01 + m10) / s, s / 4, (m12 + m21) / s, (m02 - m20) / s]
    else:
        s = math.sqrt(1 + m22 - m00 - m11) * 2
        q = [(m02 + m20) / s, (m12 + m21) / s, s / 4, (m10 - m01) / s]

    return list(m[3][0:3]), q, scl


def main():
    parser = argparse.ArgumentParser(description='Converts a level of Vermintide 1, the Red Moon Inn by default, to a '
                                                 'Vermintide 2 source level.')
    parser.add_argument('vt1_dir', help='Vermintide 1\'s folder (the one with the bundle folder)')
    parser.add_argument('content_dir', help='the Modding Tools Content\'s content folder')
    parser.add_argument('sdk_dir', help='the Vermintide 2 SDK\'s folder')
    parser.add_argument('strings', help='the strings of Vermintide 1\'s bundles, made by vt1_strings.py')
    parser.add_argument('level', help='the world.level to write')
    parser.add_argument('report', help='the report of what was left out, to write')
    parser.add_argument('--package', default=INN_PACKAGE, help='the package of Vermintide 1 that has the level')
    parser.add_argument('--vt1-level', default=INN_LEVEL, help='the level of the package to convert')
    parser.add_argument('--level-resource', default=LEVEL_RESOURCE, help='the name of the converted level')
    parser.add_argument('--shading-environment', help='the level\'s environment converted by convert_environment.py')
    parser.add_argument('--substitute', action='append', default=[], metavar='VT1_UNIT=UNIT',
                        help='a unit of Vermintide 1 (its name, or its hash as 16 hex digits) and the mod\'s unit made for it')
    parser.add_argument('--replace', action='append', default=[], metavar='UNIT=COPY',
                        help='a unit of Vermintide 2 and the mod\'s copy of it, for the level to use instead')
    parser.add_argument('--nav-tag-volumes', help='the level\'s world_nav_tag_volumes.lua from Vermintide 1, decompiled, '
                                                  'for the types of its volumes')
    args = parser.parse_args()

    substitutes = dict(s.split('=', 1) for s in args.substitute)
    replacements = dict(s.split('=', 1) for s in args.replace)
    converter = Converter(args.vt1_dir, args.content_dir, args.sdk_dir, args.strings, args.vt1_level, args.level_resource,
                          args.package, args.shading_environment, substitutes, replacements, args.nav_tag_volumes)
    level = converter.convert()

    with open(args.level, 'w', encoding='utf8', newline='\n') as f:
        f.write(sjson.dumps(level))

    report = converter.report(level)

    with open(args.report, 'w', encoding='utf8', newline='\n') as f:
        f.write(report)

    print(report)


if __name__ == '__main__':
    main()
