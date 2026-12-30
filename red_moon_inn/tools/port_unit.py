"""Ports a unit of Vermintide 1 that Vermintide 2 doesn't have, with its materials and textures, as source files for
Vermintide 2: <name>.unit, .bsi and .physics, a .material for each material Vermintide 2 doesn't have, and a .dds and
.texture for each of their textures.

The compiled unit starts with its meshes, one after another: the vertices, the layout of their channels, the indices, the
batches of triangles of each material, the mesh's bounds, and the 32 bit hashes of the names of its material slots.
Positions, normals, tangents, binormals and colours are the same as in the .bsi the unit was made from (a colour of 4 floats
is the .bsi's COLOR and ALPHA), and texture coordinates are flipped vertically. This was found by comparing Vermintide 1's
compiled units with the .bsi files of the same units in the Modding Tools Content.

Vermintide 2's compiled units (version 0xbd) differ only in the vertices. Each channel is a stream of its own: the
number of streams, and for each its length, its data, two numbers that are 0, the number of vertices and the stride.
Then the channels, each with the stream it is in. Positions, normals, tangents and binormals are 4 half floats, texture
coordinates 2, colours 4 bytes (RGBA) or 3 floats. This was found by comparing units in the mods' own bundles with
their .bsi files.

The meshes are followed by the scene graph: the number of nodes and each node's local transform (a 3 by 3 rotation, a
position and a scale), their world matrices, a number for each, and the 32 bit hashes of their names. Then the
renderables, each with the hash of its node's name 20 bytes before its mesh's bounds, and the mesh's number, from 1, 12
bytes before. The unit ends with its materials: their number, and the hash of each slot's name with the material's name.
In Vermintide 2's units other data can come before the scene graph, so it can start at any byte.

The textures are the DDS files that Vermintide 1 compiled, kept as they are. Their settings are those of a texture that
Vermintide 2 gives the same slot of the same parent material.

A unit with a simple animation, which its flow plays, has it between its skins and its scene graph. See
read_simple_animation. --animation ports it.

Usage:
  port_unit.py <Vermintide 1 dir> <Content dir> <unit hash> <mod dir> <resource folder> <name> [--package ...] [--solid]

A unit painted as scatter (grass, pebbles) is ported with --no-collision, as Vermintide 2's brushes have no collision:
the nav mesh generator makes a hole wherever a unit has collision.
"""
import argparse, bisect, itertools, math, os, re, struct, zlib

import sjson
import vt1_bundles
from vt1_bundles import name_hash, name_hash32

INN_PACKAGE = 'resource_packages/levels/inn'

# The components of a compiled vertex channel, as the .bsi names them
COMPONENTS = {0: 'POSITION', 1: 'NORMAL', 2: 'TANGENT', 3: 'BINORMAL', 4: 'TEXCOORD', 5: 'COLOR'}
# The number of floats of each type of a compiled vertex channel, and the .bsi's name of the type
CHANNEL_TYPES = {1: (2, 'CT_FLOAT2'), 2: (3, 'CT_FLOAT3'), 3: (4, 'CT_FLOAT4')}

# Vermintide 2's compiled units
VT2_UNIT_VERSION = 0xbd
# The components of skinned meshes, which aren't ported
SKIN_COMPONENTS = {6: 'BLENDINDICES', 7: 'BLENDWEIGHTS'}
# Each type of a Vermintide 2 vertex channel: its format for struct and its bytes
VT2_CHANNEL_TYPES = {2: ('3f', 12), 15: ('2e', 4), 17: ('4e', 8), 18: ('4B', 4), 19: ('4B', 4)}

# The frames a second of a .bsi's animation, which the flow counts too
ANIMATION_RATE = 30

IDENTITY = [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]

# The material versions this reads: Vermintide 1's and Vermintide 2's, which are the same where this reads them
MATERIAL_VERSIONS = (0x23, 0x2b)

# The parents of materials that have a shader of Vermintide 1's own, or one whose slots don't fit Vermintide 2's: (parent,
# {Vermintide 1's slot hash: Vermintide 2's slot}), and for some the parent's own variables and a flat normal map
LEAVES = ('shaders/env_veg_foliage_sway', {0x985af338: 'texture_map_b1e5220a', 0xd62c9cf6: 'texture_map_cc2a0934'})



def far_leaves(density):
    """The parent of leaves that only have a colour map. The density is how much of the sun behind a leaf it stops, which
    the parent reads from the alpha of the normal map. Its own tint is black."""
    return ('shaders/env_veg_foliage_still', {0x985af338: 'texture_map_b1e5220a'}, {
        'material_variable': {'type': 'scalar', 'value': 2},
        'material_variable_bde2af22': {'type': 'vector3', 'value': [1, 1, 1]},
    }, ('texture_map_2ac53419', density))


MATERIAL_PARENTS = {
    # Wheat and Chaff's far elm leaves, ferns, hanging moss and far pine needles
    0x599bb02d72170290: LEAVES,
    0xc3f32a1255a771f0: LEAVES,
    0xe667c63b21df1a4d: LEAVES,
    0x2497849fedabc99d: LEAVES,
    0xbee5ad044808e5dc: LEAVES,
    # Leaves with only a colour map: the far ferns, whose density is the average of their vertices', and the backdrop pines
    0x102580dd5944ef03: far_leaves(0.5),
    0x3bb88f285c0c12f1: far_leaves(0.7),
    # The backdrop redwoods' needles, which are on the grass shader. Vermintide 1's density is 0.51. Vermintide 2's shader
    # lowers it on leaves that face up, to about a third of this on average.
    0x61279c749eabd81d: ('shaders/env_veg_foliage_backdrop', LEAVES[1],
                         {'material_variable_37d8ef17': {'type': 'scalar', 'value': 1.5}}),
    # The pines' bark: Vermintide 2's bark shader needs a height map, and Vermintide 1's has none
    0x339215e1ba8e2e9e: ('shaders/env_standard_no_detail', {0x985af338: 'texture_map_b1e5220a',
                                                            0xd62c9cf6: 'texture_map_aeb505ca'}),
    # The giant trunks' bark with moss on top
    0xf2d298bf59adf85f: ('shaders/env_topdown_moss', {
        0x985af338: 'texture_map_b1e5220a', 0x30af1f0f: 'texture_map_ac93ba11', 0x744e8957: 'texture_map_871dd4d7',
        0xd16022ce: 'texture_map_5fdd2834', 0xa96e94fd: 'texture_map_e4087a35'}),
}

# Variables that a parent's shader has and its own list of variables leaves out
UNLISTED_VARIABLES = {
    # Below the alpha fc951a44, a leaf's pixel is cut out
    'shaders/env_veg_foliage_sway': ('material_variable_fc951a44',),
    'shaders/basic_veg_backdrop': ('material_variable_fc951a44',),
    'shaders/env_veg_foliage_backdrop': ('material_variable_fc951a44',),
    # The same, and the wind's scale, strength and speed
    'shaders/env_veg_foliage_grass': (
        'material_variable_fc951a44', 'material_variable_01242137', 'material_variable_0524ccfe',
        'material_variable_1af5aa54', 'material_variable_9b50ee75', 'material_variable_a40197a5',
        'material_variable_e2d7a21d'),
    # The moss's scale and where it starts, and the detail normal map's scale
    'shaders/forest_bark': ('material_variable_9fd36d0d', 'moss_falloff'),
    'shaders/basic_parallax': ('material_variable_b5c77864',),
}

# Materials of Vermintide 1 made with its own shaders, which can't be ported, and the Vermintide 2 material used instead
MATERIAL_SUBSTITUTES = {
    # Well Watch's well water: Vermintide 1's water shader with water_a_nm; Vermintide 2's water with the same texture
    0x33f10c75fbf74901: 'units/materials/d/drachenfels_water_01',
    # Waterfront's pillar weak points (the Screaming Bell's weak point mesh), on a shader of Vermintide 1's own: rotten
    # wooden beams, as the pillars are wood
    0x67a311a4e9ff8b48: 'units/materials/g/generic_wood_beams_01_rotten',
    # Vermintide 1's tunnel mud wall blending into mud on top: Vermintide 2's blend of the same
    0xb2b75e0c79b0f230: 'units/materials/b/blend_top_tunnels_mud_wall_02_to_tunnels_mud_floor_01_world_scale',
    # The broken planks in The Courier's tannery, on a shader of Vermintide 1's own: Vermintide 2's floor planks
    0x449924f9820dff31: 'units/materials/g/generic_floor_wood_planks_01',
    # Stromdorf's water planes, each on a water shader of Vermintide 1's own: the sea around Reaching Out's ferry has
    # Vermintide 2's water of Engines of War's ferry, and The Courier's two have its default water
    0xb75bf9979fa36b65: 'units/materials/f/forest_ambush_starting_water_01',
    0x6186f7fc65f978ca: 'units/materials/w/water_default_honduras_01',
    0x7a750f8782b3f7da: 'units/materials/w/water_default_honduras_01',
    # The Courier's flooded ground, on the same water shader
    0x141d3efa26a023b8: 'units/materials/w/water_default_honduras_01',
    # Vermintide 1's timed door, a panel of planks on a shader of its own
    0x4a5bcfc52d784971: 'units/materials/g/generic_floor_wood_planks_01',
}

# Parent materials of Vermintide 1 that Vermintide 2 doesn't have, and the Vermintide 2 parent used instead, which has the
# same texture slots
PARENT_SUBSTITUTES = {
    # Well Watch's grass brushes' parent: the parent of Vermintide 2's own grass brushes (veg_undergrowth_01_grass)
    0xd1c52f0e68baee4b: 'shaders/env_veg_foliage_grass',
    # Wheat and Chaff's leaves: Vermintide 2's swaying foliage, which it gives its own trees. Its backdrop flowers have the
    # same four slots, but don't cut out the leaves, and triple the colour where the mask is black.
    0x473dc609456dcc39: 'shaders/env_veg_foliage_sway',
    0xc10017b8a455d96c: 'shaders/env_veg_foliage_sway',
    # Wheat and Chaff's backdrop tree leaves: a colour map (the slot that is the colour map of Vermintide 1's rocks) and a
    # normal map, as Vermintide 2's swaying foliage has them
    0x546e3565ddfbbd49: ('shaders/env_veg_foliage_sway', {0x985af338: 'texture_map_b1e5220a',
                                                          0x1d873ac5: 'texture_map_cc2a0934'}),
    # Black Powder's bridge: Vermintide 2's standard parent and its water have the same slots
    0xe68a065cf06235f3: 'shaders/env_standard',
    0xf18a5033f0e173f2: 'shaders/water/basic_water_no_op',
    # Black Powder's bridge rock: the rock blend of Well Watch's shape rock under other slot names, matched by the
    # textures both have (rock_flat_01's colour, height and normal maps, the mask, the detail normal map) and the top
    # layer's colour and normal maps. Its slot 9abd301e, whose kind isn't known, is left out.
    0x8ec57036a1c3807c: ('shaders/basic_topdown_blend_parallax', {
        0x39615006: 'texture_map_205db735', 0x85bf936d: 'texture_map_4c1294de', 0x7b27e5fd: 'texture_map_5a5dfe48',
        0x9bc74217: 'texture_map_96fa1363', 0xb882d942: 'texture_map_c7359812', 0x86d8b7ae: 'texture_map_f9695dc3',
        0xecee976f: 'texture_map_2b03a640'}),
    # A plant scattered in Reaching Out, with only a colour map and the texture its unit's other material has in the
    # backdrop flowers' slot 04ff3199
    0x25c82a446c381d09: ('shaders/env_veg_foliage_flowers_bd', {0x985af338: 'texture_map_b1e5220a',
                                                                0xf79ed644: 'texture_map_ef750d37'}),
}

# The material of the boxes that Vermintide 1 only collides with
HELPER_MATERIAL = 'units/materials/d/default_blue'

# A shape template that only notices who walks through it, as the leaves of a tree. It doesn't block.
TRIGGER_TEMPLATE = name_hash32('character_trigger')

# The material slot of the hulls that --vt1-collision adds
COLLISION_SLOT = 'collision'

# The types of a compiled material's variables, with their number of floats
VARIABLE_TYPES = {0: ('scalar', 1), 1: ('vector2', 2), 2: ('vector3', 3), 3: ('vector4', 4)}

# Variables that Vermintide 2's parent material has under another name: {parent: {Vermintide 1's name: Vermintide 2's}}
VARIABLE_SUBSTITUTES = {
    # The water's waves (direction, length, height, step)
    'shaders/water/basic_water_no_op': {'wave_params': 'wave_settings'},
}

RENDERABLE = {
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

# A mesh whose only materials are these is a shadow mesh: it isn't drawn, it only casts the unit's shadow
SHADOW_MATERIALS = {'units/materials/d/default_shadow', 'shaders/shadow'}

# A shadow mesh's settings, as Vermintide 2's units have them
SHADOW_RENDERABLE = dict(RENDERABLE, shadow_caster=True, surface_queries=False, viewport_visible=False)

# A helper box's settings: it isn't drawn and casts no shadow
HELPER_RENDERABLE = dict(RENDERABLE, viewport_visible=False)


def read_vertices(data, pos):
    """Vermintide 1's vertices at pos: ([(component, type, set)], [[floats of each channel]], where they end)."""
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

        channels.append((component, channel_type, channel_set))

    if sum(CHANNEL_TYPES[t][0] * 4 for _, t, _ in channels) != stride:
        raise ValueError('the channels are not the whole vertex')

    vertices = []

    for k in range(count):
        offset = k * stride
        vertex = []

        for _, channel_type, _ in channels:
            floats = CHANNEL_TYPES[channel_type][0]
            vertex.append(list(struct.unpack_from('<%df' % floats, vertex_data, offset)))
            offset += floats * 4

        vertices.append(vertex)

    return channels, vertices, pos


def read_vertices_vt2(data, pos):
    """Vermintide 2's vertices at pos, as read_vertices gives Vermintide 1's: each channel as floats, with the type of
    Vermintide 1's channel of that many floats. A position, normal, tangent or binormal keeps 3 of its 4 half floats, and
    a colour of 4 bytes is 4 floats of 0 to 1."""
    stream_count = struct.unpack_from('<I', data, pos)[0]
    pos += 4
    streams = []

    for _ in range(stream_count):
        size = struct.unpack_from('<I', data, pos)[0]
        stream_data = data[pos + 4:pos + 4 + size]
        pos += 4 + size
        _, _, count, stride = struct.unpack_from('<4I', data, pos)
        pos += 16
        streams.append((stream_data, count, stride))

    channel_count = struct.unpack_from('<I', data, pos)[0]
    pos += 4
    channels, columns = [], []

    for _ in range(channel_count):
        component, channel_type, channel_set, stream, _ = struct.unpack_from('<4IB', data, pos)
        pos += 17
        stream_data, count, stride = streams[stream]

        if component not in COMPONENTS and component not in SKIN_COMPONENTS or channel_type not in VT2_CHANNEL_TYPES \
                or VT2_CHANNEL_TYPES[channel_type][1] != stride or count != streams[0][1]:
            raise ValueError('channel %d of type %d, set %d is not read' % (component, channel_type, channel_set))

        values = [list(v) for v in struct.iter_unpack('<' + VT2_CHANNEL_TYPES[channel_type][0], stream_data[:count * stride])]

        if channel_type == 17 and component in COMPONENTS:
            values = [v[:3] for v in values]
        elif channel_type == 18:
            values = [[x / 255 for x in v] for v in values]

        channels.append((component, {2: 1, 3: 2, 4: 3}[len(values[0])], channel_set))
        columns.append(values)

    return channels, [list(vertex) for vertex in zip(*columns)], pos


def read_mesh(data, pos, vt2=False):
    """A mesh at pos: ({'channels': [(component, type, set)], 'vertices': [[floats of each channel]], 'indices': [...],
    'batches': [(material index, first triangle, triangles)], 'bounds': bytes, 'slots': [slot hash32]}, where it ends)."""
    channels, vertices, pos = (read_vertices_vt2 if vt2 else read_vertices)(data, pos)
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

    if any((start + triangles) * 3 > index_count for _, start, triangles in batches):
        raise ValueError('a batch goes past the triangles')

    # Only the triangles of a batch are drawn, and only those are kept. Some units have triangles in no batch.
    drawn_indices, drawn_batches, drawn = [], [], []

    for k, (material, start, triangles) in enumerate(batches):
        if triangles:
            drawn_batches.append((material, len(drawn_indices) // 3, triangles))
            drawn_indices += indices[start * 3:(start + triangles) * 3]
            drawn.append(k)

    batch_count = len(batches)
    indices, batches = drawn_indices, drawn_batches

    bounds = data[pos:pos + 24]
    pos += 28
    slot_count = struct.unpack_from('<I', data, pos)[0]
    slots = list(struct.unpack_from('<%dI' % slot_count, data, pos + 4))
    pos += 4 + 4 * slot_count
    mesh = {'channels': channels, 'vertices': vertices, 'indices': indices, 'batches': batches, 'bounds': bounds,
            'slots': slots, 'batch_count': batch_count, 'drawn_batches': drawn}
    return mesh, pos


def read_skins(data, pos, meshes):
    """Reads the skins that follow Vermintide 2's meshes into the skinned meshes, as mesh['skin']: {'joints': [node
    index], 'inv_binds': [4 by 4 matrix], 'sets': [[joint index] of each batch]}. Returns where they end. The skins are
    their number and a skin for each skinned mesh, in order: the number of joints and their inverse bind matrices, the
    number of joints and their nodes, and the number of the mesh's batches and for each the number and indices of the
    joints its vertices' blend indices pick from. This was found by comparing skinned units with their .bsi files."""
    skinned = [mesh for mesh in meshes if any(c[0] in SKIN_COMPONENTS for c in mesh['channels'])]
    count = struct.unpack_from('<I', data, pos)[0]
    pos += 4

    if count != len(skinned):
        raise ValueError('%d skins for %d skinned meshes' % (count, len(skinned)))

    for mesh in skinned:
        joint_count = struct.unpack_from('<I', data, pos)[0]
        inv_binds = [list(struct.unpack_from('<16f', data, pos + 4 + 64 * k)) for k in range(joint_count)]
        pos += 4 + 64 * joint_count
        joint_count = struct.unpack_from('<I', data, pos)[0]
        joints = list(struct.unpack_from('<%dI' % joint_count, data, pos + 4))
        pos += 4 + 4 * joint_count
        set_count = struct.unpack_from('<I', data, pos)[0]
        pos += 4
        sets = []

        if set_count != mesh['batch_count']:
            raise ValueError('%d joint sets for %d batches' % (set_count, mesh['batch_count']))

        for _ in range(set_count):
            count = struct.unpack_from('<I', data, pos)[0]
            sets.append(list(struct.unpack_from('<%dI' % count, data, pos + 4)))
            pos += 4 + 4 * count

        mesh['skin'] = {'joints': joints, 'inv_binds': inv_binds, 'sets': [sets[k] for k in mesh['drawn_batches']]}

    return pos


def read_unit(data, unit_hash):
    """{'meshes': [mesh, with its node's local transform and name hash32], 'materials': [(slot hash32, material hash)],
    'nodes': [{'name': hash32, 'parent': index or None, 'local': transform, 'world': 4 by 4 matrix}]}, of a unit of
    either game."""
    version, count = struct.unpack_from('<II', data, 0)
    pos, meshes = 8, []

    for _ in range(count):
        mesh, pos = read_mesh(data, pos, version == VT2_UNIT_VERSION)
        meshes.append(mesh)

    if version == VT2_UNIT_VERSION:
        pos = read_skins(data, pos, meshes)

    meshes_end = pos

    # The scene graph: the number of nodes, and the root's local transform, which has no rotation. It is looked for at
    # every byte, and a unit made of hundreds of meshes has as many nodes.
    identity = struct.pack('<9f', 1, 0, 0, 0, 1, 0, 0, 0, 1)
    start = pos + 4

    while True:
        at = data.find(identity, start)

        if at < 0:
            raise ValueError('the unit\'s scene graph is not found')

        if 1 <= struct.unpack_from('<I', data, at - 4)[0] <= 0xffff:
            nodes_at = at - 4
            break

        start = at + 1

    node_count = struct.unpack_from('<I', data, nodes_at)[0]
    locals_ = [struct.unpack_from('<15f', data, nodes_at + 4 + 60 * k) for k in range(node_count)]
    worlds = [struct.unpack_from('<16f', data, nodes_at + 4 + 60 * node_count + 64 * k) for k in range(node_count)]
    # A node's parent is the top half of its number, whose bottom half is 1 if it has one
    numbers = struct.unpack_from('<%dI' % node_count, data, nodes_at + 4 + 124 * node_count)
    parents = [n >> 16 if n & 0xffff else None for n in numbers]
    names_at = nodes_at + 4 + 60 * node_count + 64 * node_count + 4 * node_count
    node_names = list(struct.unpack_from('<%dI' % node_count, data, names_at))

    def find_node(number, bounds):
        """The name of a mesh's node. Meshes with the same shape have the same bounds, so the renderable with the mesh's
        number is looked for first."""
        first, at = None, data.find(bounds, names_at)

        while at >= 0:
            node, _, mesh_number = struct.unpack_from('<3I', data, at - 20)

            if node in node_names and mesh_number == number:
                return node

            first = node if first is None else first
            at = data.find(bounds, at + 1)

        return first

    for k, mesh in enumerate(meshes):
        node = find_node(k + 1, mesh['bounds'])
        mesh['node'] = locals_[node_names.index(node)] if node in node_names else None
        mesh['node_name'] = node if node in node_names else None

    # The materials, at the end: the number, and the slot and material of each
    wanted = {s for mesh in meshes for s in mesh['slots']}
    materials = None

    # A unit with its own name 28 bytes before its end has no table. All its slots have the material of its own name.
    if struct.unpack_from('<Q', data, len(data) - 28)[0] == unit_hash:
        materials = [(s, unit_hash) for s in sorted(wanted)]

    for p in range(len(data) - 16, nodes_at, -1):
        if materials is not None:
            break

        n = struct.unpack_from('<I', data, p)[0]

        if len(wanted) <= n <= 64 and p + 4 + 12 * n <= len(data):
            entries = [struct.unpack_from('<IQ', data, p + 4 + 12 * k) for k in range(n)]

            if wanted <= {e[0] for e in entries}:
                materials = entries
                break

    # A unit with one material and no table, such as the inn's rug, has the material of its own name
    if materials is None and len(wanted) == 1:
        materials = [(next(iter(wanted)), unit_hash)]

    if materials is None:
        raise ValueError('the unit\'s materials are not found')

    nodes = [{'name': node_names[k], 'parent': parents[k], 'local': locals_[k], 'world': worlds[k]}
             for k in range(node_count)]
    return {'meshes': meshes, 'materials': materials, 'nodes': nodes, 'meshes_end': meshes_end}


def unpack_vector(values):
    """A packed position or scale: each part is 16 bits, from -10 to 10"""
    return [(v - 32767) / 32767 * 10 for v in values]


def unpack_rotation(value):
    """A packed rotation, as a quaternion x, y, z, w. The lowest 2 bits are the number of its largest part, which is left
    out. The other three follow in a cycle after it, 10 bits each, from -0.75 to 0.75."""
    largest = value & 3
    parts = [(((value >> shift) & 1023) - 512) / 512 * 0.75 for shift in (2, 12, 22)]
    q = [0] * 4
    q[largest] = math.sqrt(max(0, 1 - sum(x * x for x in parts)))

    for k, x in enumerate(parts):
        q[(largest + 1 + k) % 4] = x

    return q


def read_simple_animation(data, unit_data):
    """The simple animation of a Vermintide 1 unit without skins: (its length in seconds, {node index: its keys of the
    position, the rotation and the scale, each a list of (time, values)}), or None.

    It is its size in bytes, a 0, the number of bones, its length, its size again, a 0, and 16 bits that are 7 when the
    bones' first poses are floats and 1 when they are packed. Then each bone's first pose: position, rotation and scale.
    Then the keys, in the order the game needs them. A packed key's first 16 bits are its kind in the top 2 (1 scale, 2
    position, 3 rotation), its bone in the next 10, and the top 4 bits of its time in ms. The next 16 are the rest of the
    time. A key of floats is its kind (4 position, 5 rotation, 6 scale), its bone, and its time in seconds. A 3 ends the
    keys. After the animation are its groups: their number, and each one's name, number of bones, and the node of each
    bone, or -1. The first group has every bone.

    This was found by comparing Vermintide 1's units with the animations in their .bsi files in the Content."""
    skins, size = struct.unpack_from('<2I', data, unit_data['meshes_end'])

    if skins != 0 or size == 0:
        return None

    start = unit_data['meshes_end'] + 8
    _, bone_count, length, _, _, form = struct.unpack_from('<2If2IH', data, start)
    pos = start + 22
    first, keys = [], [([], [], []) for _ in range(bone_count)]

    for _ in range(bone_count):
        if form == 7:
            values = struct.unpack_from('<10f', data, pos)
            first.append((list(values[:3]), list(values[3:7]), list(values[7:])))
            pos += 40
        else:
            values = struct.unpack_from('<3HI3H', data, pos)
            first.append((unpack_vector(values[:3]), unpack_rotation(values[3]), unpack_vector(values[4:])))
            pos += 16

    while True:
        head = struct.unpack_from('<H', data, pos)[0]
        kind = head >> 14

        if kind == 0 and head == 3:
            pos += 2
            break

        if kind == 0:
            channel = {4: 0, 5: 1, 6: 2}[head]
            bone, time = struct.unpack_from('<Hf', data, pos + 2)
            count = 4 if channel == 1 else 3
            values = list(struct.unpack_from('<%df' % count, data, pos + 8))
            pos += 8 + 4 * count
        else:
            channel = {1: 2, 2: 0, 3: 1}[kind]
            bone = (head >> 4) & 1023
            time = ((head & 15) << 16 | struct.unpack_from('<H', data, pos + 2)[0]) / 1000

            if channel == 1:
                values = unpack_rotation(struct.unpack_from('<I', data, pos + 4)[0])
                pos += 8
            else:
                values = unpack_vector(struct.unpack_from('<3H', data, pos + 4))
                pos += 10

        keys[bone][channel].append((time, values))

    if pos != start + size:
        raise ValueError('the animation ends at %d, not at %d' % (pos - start, size))

    group_bones = struct.unpack_from('<I', data, pos + 8)[0]
    bone_nodes = struct.unpack_from('<%di' % group_bones, data, pos + 12)
    # A bone with no key at the start has its first pose there
    return length, {node: [[(0, first[bone][c])] + keys[bone][c] if not keys[bone][c] or keys[bone][c][0][0] > 0
                           else keys[bone][c] for c in range(3)]
                    for bone, node in enumerate(bone_nodes) if node >= 0}


def key_value(keys, time, rotation=False):
    """The value of an animation's keys at a time, in a straight line between two keys"""
    k = bisect.bisect_right([t for t, _ in keys], time)

    if k == 0 or k == len(keys):
        return keys[min(k, len(keys) - 1)][1]

    (t1, a), (t2, b) = keys[k - 1], keys[k]
    share = (time - t1) / (t2 - t1)

    # A quaternion and its negative are the same rotation. The nearer one is the way it turns.
    if rotation and sum(x * y for x, y in zip(a, b)) < 0:
        b = [-x for x in b]

    value = [x + (y - x) * share for x, y in zip(a, b)]
    size = math.sqrt(sum(x * x for x in value)) if rotation else 1
    return [x / size for x in value]


def pose_matrix(position, rotation, scale):
    """A .bsi node's matrix from a pose"""
    x, y, z, w = rotation
    rows = [[1 - 2 * (y * y + z * z), 2 * (x * y + z * w), 2 * (x * z - y * w)],
            [2 * (x * y - z * w), 1 - 2 * (x * x + z * z), 2 * (y * z + x * w)],
            [2 * (x * z + y * w), 2 * (y * z - x * w), 1 - 2 * (x * x + y * y)]]
    return [v for row, s in zip(rows, scale) for v in [*(c * s for c in row), 0]] + [*position, 1]


def read_visibility_group(data, unit_data, name):
    """The meshes of a visibility group, by the group's name. The group is the hash of its name, the number of its
    renderables and their numbers, the last first. The renderables are in the order of their meshes' bounds after the
    scene graph."""
    names = {node['name'] for node in unit_data['nodes']}
    numbers = {}

    for bounds in {mesh['bounds'] for mesh in unit_data['meshes']}:
        at = data.find(bounds, unit_data['meshes_end'])

        while at >= 0:
            node, _, mesh_number = struct.unpack_from('<3I', data, at - 20)

            if node in names and 1 <= mesh_number <= len(unit_data['meshes']):
                numbers[at] = mesh_number - 1

            at = data.find(bounds, at + 1)

    renderables = [numbers[at] for at in sorted(numbers)]
    at = data.index(struct.pack('<I', name_hash32(name)), max(numbers))
    count = struct.unpack_from('<I', data, at + 4)[0]
    return [renderables[n] for n in struct.unpack_from('<%dI' % count, data, at + 8)]


# The shapes of Vermintide 2's compiled actors, by their number. A convex shape is made the hull of its node's mesh.
SHAPE_TYPES = {1: 'box', 2: 'capsule', 3: 'mesh', 4: 'convex_computed'}
# The bytes a shape of each type has after its node: a box's half extents, a capsule's radius and height
SHAPE_SIZES = {1: 12, 2: 8, 3: 0, 4: 0}


def _actors_at(data, pos, node_names):
    """The actors of the list at pos, or None if there is no list of actors there."""
    count = struct.unpack_from('<I', data, pos)[0]

    if not 1 <= count <= 1024:
        return None

    pos += 4
    actors = []

    for _ in range(count):
        if pos + 20 > len(data):
            return None

        name, template, node, zero, shape_count = struct.unpack_from('<5I', data, pos)

        if node not in node_names or zero != 0 or not 1 <= shape_count <= 256:
            return None

        pos += 20
        shapes = []

        for _ in range(shape_count):
            if pos + 84 > len(data):
                return None

            shape_type, material, shape_template = struct.unpack_from('<3I', data, pos)
            size = struct.unpack_from('<I', data, pos + 76)[0]
            matrix = struct.unpack_from('<16f', data, pos + 12)
            cooked = data[pos + 80:pos + 80 + size]
            pos += 80 + size

            if shape_type not in SHAPE_TYPES or pos + 4 > len(data):
                return None

            shape_node = struct.unpack_from('<I', data, pos)[0]
            sizes = data[pos + 4:pos + 4 + SHAPE_SIZES[shape_type]]
            pos += 4 + SHAPE_SIZES[shape_type]

            if shape_node not in node_names:
                return None

            shapes.append({'type': SHAPE_TYPES[shape_type], 'material': material, 'template': shape_template,
                           'node': shape_node, 'cooked': cooked,
                           'matrix': matrix,
                           'size': struct.unpack('<%df' % (len(sizes) // 4), sizes)})

        if pos + 25 > len(data):
            return None

        actors.append({'name': name, 'template': template, 'node': node, 'enabled': data[pos + 24] == 1,
                       'shapes': shapes})
        pos += 25

    return actors


def cooked_hull(cooked):
    """The points and polygons of a convex shape's cooked PhysX mesh: ([[x, y, z]], [(normal, [point index])]), or None
    for another kind of cooked mesh. After the headers come the numbers of points, edges, polygons and polygon corners,
    the points, the polygons (a plane, where its corners start and how many there are) and the corners."""
    # Vermintide 1's have one header more
    if cooked[28:36] == b'ICE\x01CVHL':
        cooked = cooked[:28] + cooked[40:]

    if cooked[:8] != b'NXS\x01CVXM' or cooked[16:24] != b'ICE\x01CLHL':
        return None

    point_count, _, polygon_count, corner_count = struct.unpack_from('<4I', cooked, 28)
    pos = 44
    points = [list(struct.unpack_from('<3f', cooked, pos + 12 * k)) for k in range(point_count)]
    pos += 12 * point_count
    polygons = [struct.unpack_from('<4fHBB', cooked, pos + 20 * k) for k in range(polygon_count)]
    corners = cooked[pos + 20 * polygon_count:pos + 20 * polygon_count + corner_count]
    return points, [(list(p[0:3]), list(corners[p[4]:p[4] + p[5]])) for p in polygons]


def cooked_mesh(cooked):
    """The points and triangles of a mesh shape's cooked PhysX mesh, as cooked_hull gives them, or None for another kind"""
    if cooked[:8] != b'NXS\x01MESH':
        return None

    flags, _, point_count, triangle_count = struct.unpack_from('<If2I', cooked, 12)
    points = [list(struct.unpack_from('<3f', cooked, 28 + 12 * k)) for k in range(point_count)]
    kind = 'B' if flags & 4 else 'H' if flags & 8 else 'I'
    corners = struct.unpack_from('<%d%s' % (3 * triangle_count, kind), cooked, 28 + 12 * point_count)
    triangles = []

    for k in range(triangle_count):
        a, b, c = (points[i] for i in corners[3 * k:3 * k + 3])
        u, v = [b[i] - a[i] for i in range(3)], [c[i] - a[i] for i in range(3)]
        normal = [u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0]]
        length = math.sqrt(sum(n * n for n in normal)) or 1
        triangles.append(([n / length for n in normal], list(corners[3 * k:3 * k + 3])))

    return points, triangles


def hull_geometry(points, polygons, material):
    """A mesh of a convex hull's polygons, each a fan of triangles with the polygon's normal, as the game's units have
    their physics meshes: positions and normals."""
    position_indices, normal_indices = [], []

    for k, (_, corners) in enumerate(polygons):
        for c in range(1, len(corners) - 1):
            position_indices += [corners[0], corners[c], corners[c + 1]]
            normal_indices += [k, k, k]

    triangles = len(position_indices) // 3
    return {
        'indices': {'size': len(position_indices), 'streams': [position_indices, normal_indices], 'type': 'TRIANGLE_LIST'},
        'materials': [{'name': material, 'primitives': list(range(triangles))}],
        'smoothing': [0] * triangles,
        'streams': [stream('POSITION', 'CT_FLOAT3', points), stream('NORMAL', 'CT_FLOAT3', [n for n, _ in polygons])],
    }


def read_actors(data, unit_data):
    """The physics actors of a Vermintide 2 compiled unit: [{'name', 'template', 'node', 'enabled', 'shapes': [{'type',
    'material', 'template', 'node', 'cooked'}]}], with the names as hash32. The list is the number of actors and the actors. An
    actor is its name, its template, its node, 0 and its number of shapes, then the shapes, 24 bytes and 1 if it is
    enabled. A shape is its type, its material, its template, a 4 by 4 matrix, the length of its cooked mesh, the cooked
    mesh, the node whose mesh it is, and the box's or capsule's size. The list is looked for after the scene graph, as the first place where a whole
    list reads with the unit's nodes. This was found from units whose .physics the Content has."""
    node_names = {node['name'] for node in unit_data['nodes']}
    names = struct.pack('<%dI' % len(unit_data['nodes']), *[n['name'] for n in unit_data['nodes']])
    start = data.find(names) + len(names)

    for pos in range(start, len(data) - 24):
        name, template, node, zero = struct.unpack_from('<4I', data, pos + 4)

        if node in node_names and zero == 0:
            actors = _actors_at(data, pos, node_names)

            if actors:
                return actors

    return []


def read_material(data, own_shader=False):
    """A compiled material: (parent hash, [(slot hash32, texture hash)], [(context key hash32, value hash32)],
    [(variable name hash32, type, [floats])]), or None for a material that has no parent material. With own_shader, such a
    material is read too, with a parent hash of 0. The parent is at 0x24,
    or at 0x1c when the header's second number is 1. The variables follow the contexts: their number, 20 bytes for each
    (its type, its name and where its value is among the values), the length of the values, and the values."""
    version, layout = struct.unpack_from('<II', data, 0)

    if version not in MATERIAL_VERSIONS:
        raise ValueError('material version %#x is not read' % version)

    pos = 0x1c if layout == 1 else 0x24

    # Some of Vermintide 2's materials end before where the parent would be
    if pos + 8 > len(data):
        return None

    parent = struct.unpack_from('<Q', data, pos)[0]

    if parent == 0 and not own_shader:
        return None

    count = struct.unpack_from('<I', data, pos + 8)[0]
    textures = [struct.unpack_from('<IQ', data, pos + 12 + 12 * k) for k in range(count)]
    pos += 12 + 12 * count
    count = struct.unpack_from('<I', data, pos)[0]
    contexts = [struct.unpack_from('<II', data, pos + 4 + 8 * k) for k in range(count)]
    pos += 4 + 8 * count
    count = struct.unpack_from('<I', data, pos)[0]
    values_at = pos + 8 + 20 * count
    variables = []

    for k in range(count):
        variable_type, _, name, offset = struct.unpack_from('<4I', data, pos + 4 + 20 * k)
        floats = struct.unpack_from('<%df' % VARIABLE_TYPES[variable_type][1], data, values_at + offset)
        variables.append((name, variable_type, list(floats)))

    return parent, textures, contexts, variables


# The DXGI formats of a DDS file's DX10 header that are DXT1 and DXT5, as BC1 and BC3, with and without sRGB
DX10_FORMATS = {71: b'DXT1', 72: b'DXT1', 77: b'DXT5', 78: b'DXT5'}


def legacy_dds(data):
    """A DDS file with a DX10 header as the same file with the older header, when its format is DXT1 or DXT5. The DX10
    header is 20 bytes after the older one, which has the format's name in place of DX10. Other files are as they are."""
    if data[84:88] != b'DX10' or struct.unpack_from('<I', data, 128)[0] not in DX10_FORMATS:
        return data

    return data[:84] + DX10_FORMATS[struct.unpack_from('<I', data, 128)[0]] + data[88:128] + data[148:]


def dxt3_as_dxt5(data):
    """A DXT3 DDS file as DXT5. The colours are stored alike. DXT3 has 4 bits of alpha for each pixel, and DXT5 gets the
    nearest of 8 steps between the block's lowest and highest. Other files are as they are."""
    if data[84:88] != b'DXT3':
        return data

    blocks = bytearray(data[128:])

    for pos in range(0, len(blocks) - 15, 16):
        bits = int.from_bytes(blocks[pos:pos + 8], 'little')
        alphas = [(bits >> 4 * k & 15) * 17 for k in range(16)]
        high, low = max(alphas), min(alphas)
        indices = 0

        if high > low:
            for k, alpha in enumerate(alphas):
                step = round((high - alpha) * 7 / (high - low))
                indices |= (0 if step == 0 else 1 if step == 7 else step + 1) << 3 * k

        blocks[pos:pos + 8] = bytes((high, low)) + indices.to_bytes(6, 'little')

    return data[:84] + b'DXT5' + data[88:128] + bytes(blocks)


def flat_normal_dds(alpha):
    """A DXT5 normal map of 4 x 4 pixels, flat, without shadow in its blue, with the alpha"""
    size, mips = 4, 3
    level = round(alpha * 255)
    colour = 16 << 11 | 32 << 5 | 31
    block = struct.pack('<BB6xHHI', level, level, colour, colour, 0)
    header = struct.pack('<4s7I44x', b'DDS ', 124, 0xa1007, size, size, len(block), 0, mips)
    header += struct.pack('<2I4s5I', 32, 4, b'DXT5', 0, 0, 0, 0, 0) + struct.pack('<5I', 0x401008, 0, 0, 0, 0)
    return header + block * mips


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


def keep_dds_format(settings, dds):
    """Makes a texture's settings, copied from one of Vermintide 2's, keep the DDS as it is: no processing, and the
    DDS's own format in the common output and in each platform's (Vermintide 2's give a platform a format of its own,
    as BC7, which the compiler can't make from a DDS it doesn't process)."""
    image_format = dds[84:88].decode()

    for section in settings.values():
        if isinstance(section, dict) and 'output' in section:
            section['output']['format'] = image_format

    settings['common']['output']['apply_processing'] = False


def is_link(path):
    """A symbolic link or a junction."""
    if os.path.islink(path):
        return True

    attributes = getattr(os.stat(path, follow_symlinks=False), 'st_file_attributes', 0)
    return bool(attributes & 0x400)


class ContentMaterials:
    """Vermintide 2's materials: their names by hash, and for each parent material and slot, a texture given to it."""

    def __init__(self, content_dir):
        self.content_dir = content_dir
        self.names = {}
        self.slot_textures = {}
        self.words = {}

        for folder, dirs, files in os.walk(content_dir):
            # Mods' levels are linked into the Content (vmb add-level): their own ported textures aren't Vermintide 2's
            dirs[:] = [d for d in dirs if not is_link(os.path.join(folder, d))]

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
                        self.slot_textures.setdefault((parent.group(1), slot), []).append(texture)

    def texture_settings(self, parent, slot):
        """The settings of a texture Vermintide 2 gives the slot, and the end of its name, such as df or nm. Some
        materials name textures the Content doesn't have, so the first that it has is used."""
        for texture in self.slot_textures[(parent, slot)]:
            path = os.path.join(self.content_dir, texture + '.texture')

            if os.path.exists(path):
                with open(path, encoding='utf8') as f:
                    return sjson.loads(f.read()), texture.rsplit('_', 1)[1]

        raise KeyError('no texture of slot %s of %s is in the Content' % (slot, parent))

    def slots(self, parent):
        return {name_hash32(slot): slot for p, slot in self.slot_textures if p == parent}

    def variables(self, parent):
        """{Vermintide 1's name hash32: name} of the variables a parent material has."""
        path = os.path.join(self.content_dir, parent + '.material')
        names = sjson.loads(open(path, encoding='utf8').read()).get('variables', {})
        variables = {name_hash32(name): name for name in (*names, *UNLISTED_VARIABLES.get(parent, ()))}

        for old_name, name in VARIABLE_SUBSTITUTES.get(parent, {}).items():
            if name in names:
                variables[name_hash32(old_name)] = name

        return variables


def resources(vt1_dir, wanted, package=INN_PACKAGE):
    """The newest version of each resource of a package's bundle and its patches, of the wanted (type, name hash)."""
    found = {}

    for path in vt1_bundles.bundle_files(os.path.join(vt1_dir, 'bundle'), '%016x' % name_hash(package)):
        for type_h, name_h, variants in vt1_bundles.resources(path):
            if (type_h, name_h) in wanted and variants and variants[0]:
                found[(type_h, name_h)] = variants[0]

    return found


def vt1_finder(vt1_dir, package):
    """A function that gives the wanted resources of Vermintide 1: from the package's bundle, or from any bundle."""
    def find(wanted):
        found = resources(vt1_dir, wanted, package)

        if not wanted <= set(found):
            found.update(resources_anywhere(vt1_dir, wanted - set(found)))

        return found

    return find


def resources_anywhere(vt1_dir, wanted):
    """The wanted resources from whichever bundles have them, for those a level's package doesn't: some of its materials'
    textures are only in other bundles. Each bundle's table of resources is read first, which is quick."""
    folder = os.path.join(vt1_dir, 'bundle')
    found = {}

    for bundle in sorted(f for f in os.listdir(folder) if '.' not in f):
        if wanted <= set(found):
            break

        for path in vt1_bundles.bundle_files(folder, bundle):
            data = b''

            for chunk in vt1_bundles.chunks(path):
                data += chunk
                count = struct.unpack_from('<I', data, 0)[0]

                if len(data) >= 0x104 + 24 * count + 16:
                    break

            size = vt1_bundles._table_entry_size(data, count)
            table = {struct.unpack_from('<QQ', data, 0x104 + size * k) for k in range(count)}

            if (wanted - set(found)) & table:
                for type_h, name_h, variants in vt1_bundles.resources(path):
                    if (type_h, name_h) in wanted and variants and variants[0]:
                        found[(type_h, name_h)] = variants[0]

    return found


def node_matrix(local):
    """A .bsi node's local matrix from a compiled local transform: the rotation's rows scaled, then the position."""
    if local is None:
        return IDENTITY

    r, p, s = local[0:9], local[9:12], local[12:15]
    return [r[0] * s[0], r[1] * s[0], r[2] * s[0], 0, r[3] * s[1], r[4] * s[1], r[5] * s[1], 0,
            r[6] * s[2], r[7] * s[2], r[8] * s[2], 0, p[0], p[1], p[2], 1]


def geometry_name(name, k, count):
    return 'g_' + name if count == 1 else 'g_%s_%d' % (name, k)


def with_normals(mesh):
    """The mesh with a normal at each vertex: the sum of its triangles' normals, each as long as the triangle is large,
    made one long. A vertex of no triangle points up."""
    position = [channel[0] for channel in mesh['channels']].index(0)
    points = [vertex[position] for vertex in mesh['vertices']]
    sums = [[0.0, 0.0, 0.0] for _ in points]
    indices = mesh['indices']

    for k in range(0, len(indices) - 2, 3):
        a, b, c = (points[i] for i in indices[k:k + 3])
        u = [b[i] - a[i] for i in range(3)]
        v = [c[i] - a[i] for i in range(3)]
        n = [u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0]]

        for i in indices[k:k + 3]:
            sums[i] = [sums[i][j] + n[j] for j in range(3)]

    normals = []

    for n in sums:
        length = math.sqrt(sum(x * x for x in n))
        normals.append([x / length for x in n] if length > 0 else [0.0, 0.0, 1.0])

    return dict(mesh, channels=mesh['channels'] + [(1, 2, 0)],
                vertices=[vertex + [n] for vertex, n in zip(mesh['vertices'], normals)])


def box_mapping(mesh):
    """Streams of texture coordinates, tangents and binormals for a mesh that has none, as Vermintide 1 has for meshes
    drawn with shaders of its own (Waterfront's pillar weak points): Vermintide 2's materials need them. Each vertex is
    mapped across the axis its normal points most along, a texture to a metre, and its tangent and binormal are those
    two axes."""
    components = [channel[0] for channel in mesh['channels']]
    position, normal = components.index(0), components.index(1)
    uvs, tangents, binormals = [], [], []

    for vertex in mesh['vertices']:
        p, n = vertex[position], vertex[normal]
        axis = max(range(3), key=lambda a: abs(n[a]))
        u, v = [a for a in range(3) if a != axis]
        uvs.append([p[u], 1 - p[v]])
        tangents.append([1 if a == u else 0 for a in range(3)])
        binormals.append([1 if a == v else 0 for a in range(3)])

    return [stream('TEXCOORD', 'CT_FLOAT2', uvs), stream('TANGENT', 'CT_FLOAT3', tangents),
            stream('BINORMAL', 'CT_FLOAT3', binormals)]


def geometry(mesh, slot_names):
    streams = []
    components = [channel[0] for channel in mesh['channels']]

    if any(component in SKIN_COMPONENTS for component in components) and 'skin' not in mesh:
        raise ValueError('skinned meshes are only ported from Vermintide 2')

    # A mesh of positions only gets normals, as the game's physics meshes have, and white vertex colours for materials
    # that read them
    if 1 not in components:
        mesh = with_normals(mesh)
        components.append(1)

        if 5 not in components:
            mesh = dict(mesh, channels=mesh['channels'] + [(5, 3, 0)],
                        vertices=[vertex + [[1.0, 1.0, 1.0, 1.0]] for vertex in mesh['vertices']])
            components.append(5)

    if 4 not in components:
        streams.extend(box_mapping(mesh))

    for k, (component, channel_type, channel_set) in enumerate(mesh['channels']):
        if component in SKIN_COMPONENTS:
            continue

        floats, type_name = CHANNEL_TYPES[channel_type]
        values = [vertex[k] for vertex in mesh['vertices']]

        if component == 4:
            values = [[v[0], 1 - v[1]] for v in values]

        if component == 5 and floats == 4:
            # A colour of 4 floats is the .bsi's COLOR and ALPHA
            streams.append(stream('COLOR', 'CT_FLOAT3', [v[:3] for v in values], channel_set))
            streams.append(stream('ALPHA', 'CT_FLOAT1', [v[3:] for v in values], channel_set))
        else:
            streams.append(stream(COMPONENTS[component], type_name, values, channel_set))

    if 'skin' in mesh:
        streams.extend(skin_streams(mesh))

    materials = [{'name': slot_names[mesh['slots'][material]], 'primitives': list(range(start, start + triangles))}
                 for material, start, triangles in mesh['batches']]
    return {
        'indices': {'size': len(mesh['indices']), 'streams': [mesh['indices']] * len(streams), 'type': 'TRIANGLE_LIST'},
        'materials': materials,
        'smoothing': [1] * (len(mesh['indices']) // 3),
        'streams': streams,
    }


def skin_streams(mesh):
    """The blend indices and weights of a skinned mesh's vertices, as the .bsi has them: indices into its skin's
    joints. A vertex's compiled blend indices pick from the joints of its batch."""
    components = [channel[0] for channel in mesh['channels']]
    blend_indices, blend_weights = components.index(6), components.index(7)
    sets = {}

    for batch, (_, start, triangles) in enumerate(mesh['batches']):
        joints = mesh['skin']['sets'][batch]

        for vertex in mesh['indices'][start * 3:(start + triangles) * 3]:
            if sets.setdefault(vertex, joints) != joints:
                raise ValueError('a vertex is in batches with different joints')

    indices = []

    for k, vertex in enumerate(mesh['vertices']):
        joints = sets.get(k, [0])
        indices.append([joints[int(j)] if int(j) < len(joints) else 0 for j in vertex[blend_indices]])

    return [stream('BLENDINDICES', 'CT_FLOAT4', indices),
            stream('BLENDWEIGHTS', 'CT_FLOAT4', [vertex[blend_weights] for vertex in mesh['vertices']])]


def stream(name, type_name, values, index=0):
    return {
        'channels': [{'index': index, 'name': name, 'type': type_name}],
        'data': [x for v in values for x in v],
        'size': len(values),
        'stride': len(values[0]) * 4,
    }


def bsi(unit_data, name, slot_names):
    meshes = unit_data['meshes']
    names = [geometry_name(name, k, len(meshes)) for k in range(len(meshes))]
    return {
        'geometries': {names[k]: geometry(mesh, slot_names) for k, mesh in enumerate(meshes)},
        'nodes': {
            'rp_' + name: {
                'children': {names[k]: {'geometries': [names[k]], 'local': node_matrix(mesh['node']), 'parent': 'rp_' + name}
                             for k, mesh in enumerate(meshes)},
                'local': IDENTITY,
            }
        },
    }


def add_animation(source, unit_data, animation, name):
    """Adds a unit's simple animation to its .bsi, a matrix for each frame of each node that moves, and the nodes that
    have no mesh, as node_<hash of the name>."""
    root = 'rp_' + name
    children = source['nodes'][root]['children']
    names = {}

    for k, node in enumerate(unit_data['nodes']):
        meshes = [geometry_name(name, m, len(unit_data['meshes'])) for m, mesh in enumerate(unit_data['meshes'])
                  if mesh['node_name'] == node['name']]

        if node['parent'] is None:
            continue

        if node['parent'] != 0:
            raise ValueError('a node of the animated unit is not under its root')

        if not meshes:
            meshes = ['node_%08x' % node['name']]
            children[meshes[0]] = {'local': node_matrix(node['local']), 'parent': root}

        names[k] = meshes

    length, nodes = animation
    times = [k / ANIMATION_RATE for k in range(round(length * ANIMATION_RATE) + 1)]
    source['animations'] = []

    for k, (positions, rotations, scales) in sorted(nodes.items()):
        frames = [[round(v, 6) for v in pose_matrix(key_value(positions, t), key_value(rotations, t, True),
                                                    key_value(scales, t))] for t in times]

        for node in names[k]:
            source['animations'].append({'node': node, 'parameter': 'matrix',
                                         'stream': stream('local_tm', 'CT_MATRIX4x4', frames),
                                         'times': [round(t, 6) for t in times]})


def lod_groups(names, lower_lods=None):
    """A LOD group for each mesh, with that mesh's own bounds: a group is shown or culled by its bounding volume, so one
    group for all the meshes of a unit whose meshes are far apart (Waterfront's harbour water) hid them all when its
    first mesh was out of view. A mesh's lower LODs are steps of its group, which share the heights evenly, as most of
    Vermintide 2's units do. lower_lods is {mesh: its lower LODs}, as mesh_lods gives it."""
    lower_lods = lower_lods or {}
    lower = {k for lods in lower_lods.values() for k in lods}
    out = []

    for k, n in enumerate(names):
        if k in lower:
            continue

        steps = [k] + lower_lods.get(k, [])
        heights = [round(1 - s / len(steps), 2) for s in range(len(steps))] + [0.01]
        out.append({
            'bounding_volume': n,
            'name': 'lod' if len(names) == 1 else 'lod_%d' % k,
            'orientation': n,
            'steps': [{'renderables': [names[step]], 'visible_height_range': [heights[s], heights[s + 1]]}
                      for s, step in enumerate(steps)],
        })

    return out


def without_copies(meshes):
    """The meshes without those that are a second copy of another: on the same node, with the same bounds."""
    seen, out = set(), []

    for mesh in meshes:
        key = (mesh['node_name'], mesh['bounds'])

        if mesh['node_name'] is None or key not in seen:
            out.append(mesh)

        seen.add(key)

    return out


def mesh_lods(meshes, shadows=()):
    """{mesh: its lower LODs, the most detailed first}. A lower LOD follows its mesh, fills the same space in the unit,
    and has fewer triangles."""
    def space(mesh):
        low_high = struct.unpack_from('<6f', mesh['bounds'], 0)
        m = node_matrix(mesh['node'])
        corners = [[sum(c[i] * m[4 * i + axis] for i in range(3)) + m[12 + axis] for axis in range(3)]
                   for c in itertools.product(*zip(low_high[:3], low_high[3:]))]
        return [f(c[axis] for c in corners) for f in (min, max) for axis in range(3)]

    out, first = {}, None

    for k, mesh in enumerate(meshes):
        if k in shadows:
            continue

        if first is not None:
            ours, theirs = space(mesh), space(meshes[first])
            tolerance = max(0.05, 0.03 * max(theirs[axis + 3] - theirs[axis] for axis in range(3)))
            previous = (out.get(first) or [first])[-1]

            if len(mesh['indices']) < len(meshes[previous]['indices']) and \
                    all(abs(a - b) < tolerance for a, b in zip(ours, theirs)):
                out.setdefault(first, []).append(k)
                continue

        first = k

    return out


def shadow_meshes(unit_data, slot_names, unit_materials):
    """The indices of the unit's shadow meshes."""
    return {k for k, mesh in enumerate(unit_data['meshes'])
            if all(unit_materials.get(slot_names[mesh['slots'][material]]) in SHADOW_MATERIALS
                   for material, _, _ in mesh['batches'])}


def helper_meshes(unit_data, slot_names, unit_materials):
    """The indices of the unit's helper boxes: meshes that Vermintide 1 collides with and doesn't draw."""
    return {k for k, mesh in enumerate(unit_data['meshes'])
            if all(unit_materials.get(slot_names[mesh['slots'][material]]) == HELPER_MATERIAL
                   for material, _, _ in mesh['batches'])}


def unit(name, folder, materials, count, shadows=(), lower_lods=None, helpers=()):
    """A unit with shadow meshes casts its shadow from them. One without casts it from the meshes it shows, as Vermintide
    2's 4 m beams do."""
    names = [geometry_name(name, k, count) for k in range(count)]
    shown = RENDERABLE if shadows else dict(RENDERABLE, shadow_caster=True)
    # The compiler refuses a LOD group of a mesh that isn't drawn
    hidden = {names[k] for k in helpers}
    lod = [group for group in lod_groups(names, lower_lods)
           if not all(n in hidden for step in group['steps'] for n in step['renderables'])]
    return {
        'lod': lod,
        'materials': materials,
        'mesh': '%s/%s' % (folder, name),
        'renderables': {n: dict(SHADOW_RENDERABLE if k in shadows else HELPER_RENDERABLE if k in helpers else shown)
                        for k, n in enumerate(names)},
    }


def physics(name, unit_data, solid, mesh_solid=False, no_actors=()):
    """An actor of each mesh that queries and shots hit, as Vermintide 2's carpets have, and for a solid unit, an actor of
    the convex hull of its largest mesh that blocks, as Vermintide 2's walls have. A mesh-solid unit (a bridge, a large
    building players walk on or in) is blocked by each mesh's own triangles instead, as some of Vermintide 2's are.
    The meshes of no_actors get none: shadow meshes, as in Vermintide 2's units, and lower LODs."""
    meshes = unit_data['meshes']
    names = [geometry_name(name, k, len(meshes)) for k in range(len(meshes))]
    drawn = [k for k in range(len(meshes)) if k not in no_actors]
    actors = []

    if mesh_solid:
        for k in drawn:
            n = names[k]
            actors.append({'enabled': True, 'mass': 0, 'name': 'c_mesh' if len(names) == 1 else 'c_mesh_%d' % k,
                           'node': n, 'template': 'static',
                           'shapes': [{'material': 'default', 'shape': n, 'template': 'simple', 'type': 'mesh'}]})
    elif solid:
        largest = names[max(drawn, key=lambda k: len(meshes[k]['vertices']))]
        actors.append({'enabled': True, 'mass': 0, 'name': 'c_simple', 'node': largest, 'template': 'static',
                       'shapes': [{'material': 'default', 'shape': largest, 'template': 'simple', 'type': 'convex_computed'}]})

    for k in drawn:
        n = names[k]
        actors.append({'enabled': True, 'mass': 0, 'name': 'c_detailed' if len(names) == 1 else 'c_detailed_%d' % k,
                       'node': n, 'template': 'static',
                       'shapes': [{'material': 'default', 'shape': n, 'template': 'detailed', 'type': 'mesh'}]})

    return {'actors': actors}


def vt1_collision(source, unit_source, unit_data, actors, name):
    """Gives a unit the collision it has in Vermintide 1: its convex hulls, capsules and boxes, which block, and the
    meshes that queries and shots hit. A mesh of the template default blocks too, and so does one of the template simple,
    which shots don't hit, such as the ramp of stairs. Adds the hulls to the .bsi and the .unit as meshes that aren't
    drawn, and returns the .physics."""
    root = 'rp_' + name
    nodes = unit_data['nodes']
    indices = {node['name']: k for k, node in enumerate(nodes)}
    drawn = {mesh['node_name'] for mesh in unit_data['meshes']}
    simple, detailed, solid, shot = [], set(), set(), set()

    for shape in (shape for actor in actors for shape in actor['shapes']):
        if shape['template'] == TRIGGER_TEMPLATE:
            continue

        if shape['type'] == 'mesh':
            if shape['template'] != name_hash32('simple'):
                detailed.add(shape['node'])

            if shape['template'] not in (name_hash32('default'), name_hash32('simple')):
                continue

            if shape['node'] in drawn:
                solid.add(shape['node'])
                continue

            hull = cooked_mesh(shape['cooked'])
        elif shape['type'] == 'box':
            hull = box_hull(shape['size'])
            detailed |= drawn
        elif shape['type'] == 'capsule':
            hull = capsule_hull(*shape['size'])
        else:
            hull = cooked_hull(shape['cooked'])

        if hull is None:
            raise ValueError('a %s of the collision is not read' % shape['type'])

        # A shape is posed in its actor's node. A capsule's or hull's points become the unit's.
        actor_node = next(actor['node'] for actor in actors if shape in actor['shapes'])
        matrix = multiply_matrices(shape['matrix'], node_in_unit(nodes, indices[actor_node]))
        points = [[sum(p[i] * matrix[4 * i + axis] for i in range(3)) + matrix[12 + axis] for axis in range(3)]
                  for p in hull[0]]
        polygons = [([sum(n[i] * matrix[4 * i + axis] for i in range(3)) for axis in range(3)], corners)
                    for n, corners in hull[1]]
        shape_name = 'c_%s_%d' % (name, len(simple))
        source['geometries'][shape_name] = hull_geometry(points, polygons, COLLISION_SLOT)
        source['nodes'][root]['children'][shape_name] = {'geometries': [shape_name], 'local': IDENTITY, 'parent': root}
        unit_source['materials'][COLLISION_SLOT] = HELPER_MATERIAL
        unit_source['renderables'][shape_name] = dict(HELPER_RENDERABLE)
        if shape['template'] == name_hash32('default'):
            shot.add(shape_name)

        simple.append({'material': 'default', 'shape': shape_name, 'template': 'simple',
                       'type': 'mesh' if shape['type'] == 'mesh' else 'convex_computed'})

    out = []

    if simple:
        out.append({'enabled': True, 'mass': 0, 'name': 'c_simple', 'node': simple[0]['shape'], 'template': 'static',
                    'shapes': simple})

        # Shots hit a blocking mesh of the template default that isn't drawn too
        meshes = [dict(shape, template='detailed') for shape in simple
                  if shape['type'] == 'mesh' and shape['shape'] in shot]

        if meshes:
            out.append({'enabled': True, 'mass': 0, 'name': 'c_detailed', 'node': meshes[0]['shape'],
                        'template': 'static', 'shapes': meshes})

    for k, mesh in enumerate(unit_data['meshes']):
        n = geometry_name(name, k, len(unit_data['meshes']))

        if mesh['node_name'] in solid:
            out.append({'enabled': True, 'mass': 0, 'name': 'c_mesh_%d' % k, 'node': n, 'template': 'static',
                        'shapes': [{'material': 'default', 'shape': n, 'template': 'simple', 'type': 'mesh'}]})

        if mesh['node_name'] in detailed:
            out.append({'enabled': True, 'mass': 0, 'name': 'c_detailed_%d' % k, 'node': n, 'template': 'static',
                        'shapes': [{'material': 'default', 'shape': n, 'template': 'detailed', 'type': 'mesh'}]})

    return {'actors': out}


def multiply_matrices(a, b):
    """a, then b, of 4 by 4 matrices written row by row, as the engine has them"""
    return [sum(a[4 * row + k] * b[4 * k + column] for k in range(4)) for row in range(4) for column in range(4)]


def node_in_unit(nodes, k):
    """The matrix of a node in the unit's own space"""
    matrix = IDENTITY

    while nodes[k]['parent'] is not None:
        matrix = multiply_matrices(matrix, node_matrix(nodes[k]['local']))
        k = nodes[k]['parent']

    return matrix


def capsule_hull(radius, height):
    """The points and polygons of a prism with eight sides around a capsule, which lies along x"""
    half = height / 2 + radius
    turns = [math.pi / 4 * k for k in range(8)]
    points = [[x, radius * math.cos(a), radius * math.sin(a)] for x in (-half, half) for a in turns]
    sides = [([0, math.cos(a + math.pi / 8), math.sin(a + math.pi / 8)], [k, (k + 1) % 8, (k + 1) % 8 + 8, k + 8])
             for k, a in enumerate(turns)]
    return points, sides + [([-1, 0, 0], list(range(7, -1, -1))), ([1, 0, 0], list(range(8, 16)))]


def box_hull(size):
    """The points and polygons of a box around its middle, from half its lengths"""
    points = [[x * size[0], y * size[1], z * size[2]] for x in (-1, 1) for y in (-1, 1) for z in (-1, 1)]
    return points, [([-1, 0, 0], [0, 1, 3, 2]), ([1, 0, 0], [4, 6, 7, 5]), ([0, -1, 0], [0, 4, 5, 1]),
                    ([0, 1, 0], [2, 3, 7, 6]), ([0, 0, -1], [0, 2, 6, 4]), ([0, 0, 1], [1, 5, 7, 3])]


def write(path, text):
    os.makedirs(os.path.dirname(path), exist_ok=True)

    with open(path, 'w', encoding='utf8', newline='\n') as f:
        f.write(text)


def port_material(find, content, material_hash, data, mod_dir, folder, texture_name, vt1_textures=False):
    """A ported material: (the .material's contents, report lines). find gives the compiled resources of a set of (type
    hash, name hash), as vt1_finder does. Textures are named texture_name(kind). With vt1_textures, the material's own
    textures are ported even when Vermintide 2 has textures of the same names."""
    texture_type = name_hash('texture')
    substitute = MATERIAL_PARENTS.get(material_hash)
    parent_hash, textures, contexts, variables = read_material(data, substitute is not None)
    parent = substitute or content.names.get(parent_hash) or PARENT_SUBSTITUTES[parent_hash]

    own_variables, flat_normal = {}, None

    # A substitute parent whose slots have other names: (parent, {Vermintide 1's slot hash: Vermintide 2's slot}, the
    # variables to give it, (the slot of a flat normal map, its alpha))
    if isinstance(parent, tuple):
        parent, slot_names, own_variables, flat_normal = (*parent, *({}, None)[len(parent) - 2:])
    else:
        slot_names = content.slots(parent)
    material = {'parent_material': parent, 'textures': {}}
    surface = [content.words.get(v) for k, v in contexts if content.words.get(k) == 'surface_material']
    report = []

    if surface and surface[0]:
        material['material_contexts'] = {'surface_material': surface[0]}

    known = {} if vt1_textures else content.textures
    wanted = {(texture_type, h) for _, h in textures if h not in known}
    dds = find(wanted)

    for slot_h, texture_h in textures:
        texture_slot = slot_names.get(slot_h)

        if texture_slot is None:
            report.append('Texture %016x is left out: %s has no slot of hash %08x' % (texture_h, parent, slot_h))
            continue

        if texture_h in known:
            material['textures'][texture_slot] = known[texture_h]
            continue

        texture = dxt3_as_dxt5(legacy_dds(dds[(texture_type, texture_h)]))

        # Only DXT1 and DXT5 DDS files are kept as they are. For another format, Vermintide 2's texture of the same name
        # is used, if it has one.
        if texture[84:88] not in (b'DXT1', b'DXT5') and texture_h in content.textures:
            material['textures'][texture_slot] = content.textures[texture_h]
            report.append('Texture %s is Vermintide 2\'s: Vermintide 1\'s isn\'t DXT1 or DXT5'
                          % content.textures[texture_h])
            continue

        texture = texture[:dds_size(texture)]

        # Vermintide 2's materials still name slots their shader no longer has, with textures the Content doesn't have
        try:
            settings, kind = content.texture_settings(parent, texture_slot)
        except KeyError as e:
            report.append('Texture %016x is left out: %s' % (texture_h, e.args[0]))
            continue

        resource = '%s/textures/%s' % (folder, texture_name(kind, texture_h))
        settings['common']['input']['filename'] = resource
        keep_dds_format(settings, texture)
        settings['common']['output']['streamable'] = False
        os.makedirs(os.path.dirname(os.path.join(mod_dir, resource)), exist_ok=True)

        with open(os.path.join(mod_dir, resource + '.dds'), 'wb') as f:
            f.write(texture)

        write(os.path.join(mod_dir, resource + '.texture'), sjson.dumps(settings))
        material['textures'][texture_slot] = resource
        report.append('Texture %016x is %s' % (texture_h, resource))

    if flat_normal:
        texture_slot, alpha = flat_normal
        settings, kind = content.texture_settings(parent, texture_slot)
        resource = '%s/textures/flat_%s_%d' % (folder, kind, round(alpha * 100))
        texture = flat_normal_dds(alpha)
        settings['common']['input']['filename'] = resource
        keep_dds_format(settings, texture)
        settings['common']['output']['streamable'] = False
        os.makedirs(os.path.dirname(os.path.join(mod_dir, resource)), exist_ok=True)

        with open(os.path.join(mod_dir, resource + '.dds'), 'wb') as f:
            f.write(texture)

        write(os.path.join(mod_dir, resource + '.texture'), sjson.dumps(settings))
        material['textures'][texture_slot] = resource

    if own_variables:
        material['variables'] = {name: dict(value) for name, value in own_variables.items()}

    # The material's own values of the parent's variables: without them it would have the parent's
    variable_names = content.variables(parent)

    for name_h, variable_type, floats in variables:
        name = variable_names.get(name_h)

        if name is None:
            report.append('Variable %08x is left out: %s has none of that name' % (name_h, parent))
            continue

        type_name = VARIABLE_TYPES[variable_type][0]
        floats = [float('%.6g' % v) for v in floats]
        material.setdefault('variables', {})[name] = {'type': type_name,
                                                      'value': floats[0] if type_name == 'scalar' else floats}

    return material, report


def port(vt1_dir, content_dir, unit_hash, mod_dir, folder, name, package=INN_PACKAGE, solid=False, mesh_solid=False,
         collision=True, vt1_materials=False, animated=False, visibility_groups=(), own_collision=False):
    unit_type, material_type = name_hash('unit'), name_hash('material')
    compiled = resources(vt1_dir, {(unit_type, unit_hash)}, package)[(unit_type, unit_hash)]
    unit_data = read_unit(compiled, unit_hash)
    animation = read_simple_animation(compiled, unit_data) if animated else None
    groups = {group: [unit_data['meshes'][k] for k in read_visibility_group(compiled, unit_data, group)]
              for group in visibility_groups}
    unit_data['meshes'] = without_copies(unit_data['meshes'])
    out = os.path.join(mod_dir, folder)
    content = ContentMaterials(content_dir)
    content.textures = {h: n for h, n in read_resource_names(content_dir, 'texture').items()}
    report = []
    used = {s for mesh in unit_data['meshes'] for s in mesh['slots']}
    materials = [(slot, m) for slot, m in unit_data['materials'] if slot in used]
    single = len(materials) == 1
    slot_names = {slot: name if single else 'm_%08x' % slot for slot, _ in materials}
    unit_materials = {}
    wanted = {(material_type, m) for _, m in materials}
    data = resources(vt1_dir, wanted, package)

    # A material the level shares with others can be in another bundle
    if not wanted <= set(data):
        data.update(resources_anywhere(vt1_dir, wanted - set(data)))

    for slot, material_hash in materials:
        vt2_name = content.names.get(material_hash)

        # Shadow meshes and helper boxes are told by Vermintide 2's materials
        if vt2_name and (not vt1_materials or vt2_name in SHADOW_MATERIALS or vt2_name == HELPER_MATERIAL):
            unit_materials[slot_names[slot]] = content.names[material_hash]
            report.append('Material %s is Vermintide 2\'s' % content.names[material_hash])
            continue

        if material_hash in MATERIAL_SUBSTITUTES and not vt1_materials:
            unit_materials[slot_names[slot]] = MATERIAL_SUBSTITUTES[material_hash]
            report.append('Material %016x is %s' % (material_hash, MATERIAL_SUBSTITUTES[material_hash]))
            continue

        # Ported in place of one Vermintide 2 has, it's named after its hash, so the units that use it share one copy
        if vt1_materials:
            material_name = 'm_%08x' % (material_hash >> 32)

            def texture_name(kind, texture_h, material_name=material_name):
                return '%s_%s_%08x' % (material_name, kind, texture_h >> 32)
        else:
            material_name = slot_names[slot]

            def texture_name(kind, texture_h):
                return '%s_%s' % (name, kind) if single else '%s_%s_%08x' % (name, kind, texture_h >> 32)

        material, lines = port_material(vt1_finder(vt1_dir, package), content, material_hash,
                                        data[(material_type, material_hash)], mod_dir, folder, texture_name,
                                        vt1_textures=vt1_materials)
        report.extend(lines)
        write(os.path.join(out, material_name + '.material'), sjson.dumps(material))
        unit_materials[slot_names[slot]] = '%s/%s' % (folder, material_name)

    source = bsi(unit_data, name, slot_names)

    if animation:
        add_animation(source, unit_data, animation, name)
        report.append('Animation: %d nodes, %.2f s' % (len(animation[1]), animation[0]))

    shadows = shadow_meshes(unit_data, slot_names, unit_materials)
    helpers = helper_meshes(unit_data, slot_names, unit_materials)
    lower_lods = mesh_lods(unit_data['meshes'], shadows | helpers)
    unit_source = unit(name, folder, unit_materials, len(unit_data['meshes']), shadows, lower_lods, helpers)

    if groups:
        unit_source['visibility_groups'] = {
            group: [geometry_name(name, k, len(unit_data['meshes'])) for k, mesh in enumerate(unit_data['meshes'])
                    if any(mesh is m for m in meshes)] for group, meshes in groups.items()}

    if own_collision:
        actors = vt1_collision(source, unit_source, unit_data, read_actors(compiled, unit_data), name)

    text = sjson.dumps(source).encode()
    os.makedirs(out, exist_ok=True)

    with open(os.path.join(out, name + '.bsi'), 'wb') as f:
        f.write(b'bsiz' + struct.pack('<I', len(text)) + zlib.compress(text, 9))

    write(os.path.join(out, name + '.unit'), sjson.dumps(unit_source))

    if own_collision:
        write(os.path.join(out, name + '.physics'), sjson.dumps(actors))
        report.append('%d actors, %d shapes' % (len(actors['actors']), sum(len(a['shapes']) for a in actors['actors'])))
    elif collision:
        no_actors = shadows | {k for lods in lower_lods.values() for k in lods}
        write(os.path.join(out, name + '.physics'), sjson.dumps(physics(name, unit_data, solid, mesh_solid, no_actors)))
    report.append('%d meshes, %d vertices, %d triangles' % (
        len(unit_data['meshes']), sum(len(m['vertices']) for m in unit_data['meshes']),
        sum(len(m['indices']) // 3 for m in unit_data['meshes'])))
    return report


def port_materials(vt1_dir, content_dir, unit_hash, mod_dir, folder, package=INN_PACKAGE):
    """Ports only a unit's materials, for a unit Vermintide 2 has with other materials, as the tunnel pieces Vermintide 2
    gives its red placeholder material: a level's placements of the unit can use them instead of the unit's own.
    Returns ({slot hash32: material resource}, report lines). Materials are named m_ and their hash's top half."""
    unit_type, material_type = name_hash('unit'), name_hash('material')
    unit_data = read_unit(resources(vt1_dir, {(unit_type, unit_hash)}, package)[(unit_type, unit_hash)], unit_hash)
    content = ContentMaterials(content_dir)
    content.textures = {h: n for h, n in read_resource_names(content_dir, 'texture').items()}
    data = resources(vt1_dir, {(material_type, m) for _, m in unit_data['materials']}, package)
    out, report = {}, []

    for slot, material_hash in unit_data['materials']:
        if material_hash in content.names:
            out[slot] = content.names[material_hash]
            continue

        name = 'm_%08x' % (material_hash >> 32)

        def texture_name(kind, texture_h):
            return '%s_%s_%08x' % (name, kind, texture_h >> 32)

        material, lines = port_material(vt1_finder(vt1_dir, package), content, material_hash,
                                        data[(material_type, material_hash)], mod_dir, folder, texture_name)
        report.extend(lines)
        write(os.path.join(mod_dir, folder, name + '.material'), sjson.dumps(material))
        out[slot] = '%s/%s' % (folder, name)

    return out, report


def read_resource_names(root, ext):
    """{hash: name} of the resources of a kind under a folder."""
    names = {}

    for folder, _, files in os.walk(root):
        for f in files:
            if f.endswith('.' + ext):
                rel = os.path.relpath(os.path.join(folder, f), root).replace(os.sep, '/')[:-len(ext) - 1]
                names[name_hash(rel)] = rel

    return names


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('vt1_dir', help='Vermintide 1\'s folder (the one with the bundle folder)')
    parser.add_argument('content_dir', help='the Modding Tools Content\'s content folder')
    parser.add_argument('unit', help='the hash of the unit\'s name, as 16 hex digits')
    parser.add_argument('mod_dir', help='the mod\'s folder')
    parser.add_argument('folder', help='the resource folder to write to, in the mod\'s folder')
    parser.add_argument('name', help='the name to give the unit')
    parser.add_argument('--package', default=INN_PACKAGE, help='the package of Vermintide 1 that has the unit')
    parser.add_argument('--solid', action='store_true', help='players collide with the unit, as with a wall')
    parser.add_argument('--mesh-solid', action='store_true',
                        help='players collide with each of the unit\'s meshes as it is, as with a bridge they walk on')
    parser.add_argument('--vt1-collision', action='store_true',
                        help='players collide with what blocks them in Vermintide 1, as with a '
                             'tree whose trunk blocks and whose leaves don\'t')
    parser.add_argument('--no-collision', action='store_true',
                        help='no .physics: nothing hits the unit, as with scatter (grass, pebbles)')
    parser.add_argument('--materials-only', action='store_true',
                        help='port only the unit\'s materials, for placements of a unit Vermintide 2 has (name is unused)')
    parser.add_argument('--vt1-materials', action='store_true',
                        help='port Vermintide 1\'s materials and textures even where Vermintide 2 has ones of the same '
                             'names, for a unit whose look Vermintide 2 changed')
    parser.add_argument('--animation', action='store_true', help='port the unit\'s simple animation too')
    parser.add_argument('--visibility-group', action='append', default=[],
                        help='port the visibility group of this name, for the unit\'s flow')
    args = parser.parse_args()

    if args.materials_only:
        materials, report = port_materials(args.vt1_dir, args.content_dir, int(args.unit, 16), args.mod_dir, args.folder,
                                           args.package)

        for line in report:
            print(line)

        for slot, material in materials.items():
            print('Slot %08x: %s' % (slot, material))

        return

    for line in port(args.vt1_dir, args.content_dir, int(args.unit, 16), args.mod_dir, args.folder, args.name,
                     args.package, args.solid, args.mesh_solid, not args.no_collision, args.vt1_materials, args.animation,
                     args.visibility_group, args.vt1_collision):
        print(line)


if __name__ == '__main__':
    main()
