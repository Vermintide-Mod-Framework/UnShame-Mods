import argparse, glob, math, os, re

import compiled_level
import vt1_bundles
from vt1_bundles import name_hash, name_hash32

# The types of a Vermintide 1 level's volumes, for its converted level. A volume's type says what it does: a mover blocker
# is an invisible wall, a nav tag volume marks part of the navigation mesh (where enemies can't spawn, or a layer the
# flow turns on and off), and a damage volume has a cost for the AI's paths. Most volumes have no type ("default"), and
# what they do (locations, the start area, kill volumes) comes from the flow or the game's scripts, by their name.
#
# Vermintide 1's compiled level has no type in its volumes. The types are found from two other places:
#   The volumes whose type makes them collision are compiled into one physics actor for each shape template, after the
#   volumes. Its mesh's vertices are the corners of its volumes, so a volume has the actor's type if all its corners
#   are in the mesh. Types with the same shape template, such as mover_blocker and mover_blocker_inverted (which keeps
#   players inside it), are told apart by their colour: the compiled level also has a mesh that draws these volumes,
#   in their types' colours.
#   The nav tag volumes and damage volumes are in the level's world_nav_tag_volumes.lua, which the editor writes from
#   the volumes' types. Each has its nav tag layer, or "undefined" and the colour of its type for a damage volume.
#   The game has it compiled; decompiled, it is plain Lua.
#
# Usage, to set the types in a converted level that has been edited since and isn't converted again:
#   volume_types.py <Vermintide 1 dir> <Content dir> <package> <vt1 level> <world_nav_tag_volumes.lua> <world.level>

NAV_TAG_TYPE = 'volume_types/nav_tag_volumes/gwnavtagvolume_layer%s'
DAMAGE_TYPE = 'volume_types/damage_volume'

# The colour (alpha, red, green, blue) of a damage volume in world_nav_tag_volumes.lua
DAMAGE_COLOUR = (255, 255, 0, 0)

# How far a corner may be from a vertex of a physics actor's mesh
CORNER_TOLERANCE = 0.001


def physical_types(content_dir):
    """Vermintide 2's volume types that are collision, by their shape template (32 bit hash) and colour. Types with the
    same shape template differ in colour, such as mover_blocker and mover_blocker_inverted."""
    out = {}
    folder = os.path.join(content_dir, 'volume_types')

    for path in glob.glob(os.path.join(folder, '**', '*.volume_type'), recursive=True):
        text = open(path, encoding='utf8').read()
        template = re.search(r'shape_template\s*=\s*"([^"]+)"', text)

        if re.search(r'physical\s*=\s*true', text) and template:
            name = 'volume_types/' + os.path.relpath(path, folder)[:-len('.volume_type')].replace(os.sep, '/')
            colour = tuple(int(c) for c in re.findall(r'\d+', re.search(r'color\s*=\s*\[(.*?)\]', text, re.S).group(1)))
            out[(name_hash32(template.group(1)), colour)] = name

    return out


def corners(volume):
    """A volume of a compiled level: the world positions of its points at its bottom and its top."""
    x_axis, y_axis, z_axis, position = volume['matrix']
    out = []

    for z in (volume['box_min'][2], volume['box_max'][2]):
        for x, y in volume['points']:
            out.append(tuple(x * x_axis[i] + y * y_axis[i] + z * z_axis[i] + position[i] for i in range(3)))

    return out


def same_corners(volume, other):
    """Whether two volumes of a compiled level have their corners in the same places."""
    ours, theirs = corners(volume), corners(other)

    return len(ours) == len(theirs) and all(min(math.dist(c, o) for o in theirs) < CORNER_TOLERANCE for c in ours)


def nav_tag_types(text):
    """The types of the volumes in a world_nav_tag_volumes.lua: {volume name: type}."""
    out = {}

    for match in re.finditer(r'^\t(\w+) = \{\n(.*?)^\t\}', text, re.S | re.M):
        name, body = match.groups()
        layer = re.search(r'layer_name = "([^"]*)"', body).group(1)

        if layer != 'undefined':
            out[name] = NAV_TAG_TYPE % layer
            continue

        colour = tuple(int(c) for c in re.findall(r'\d+', re.search(r'color = \{(.*?)\}', body, re.S).group(1)))

        if colour != DAMAGE_COLOUR:
            raise ValueError('%s has no nav tag layer and the colour %s, which is not a damage volume\'s' % (name, colour))

        out[name] = DAMAGE_TYPE

    return out


def level_volume_types(level, content_dir, nav_tag_text=None):
    """The types of a compiled level's volumes that have one: {index of the volume: type}."""
    volumes = level.volumes()
    types = physical_types(content_dir)
    colours = level.physical_volume_colours()
    out = {}

    for actor in level.physical_volumes():
        vertices = actor['vertices']

        for k, volume in enumerate(volumes):
            volume_corners = corners(volume)

            if not all(min(math.dist(c, v) for v in vertices) < CORNER_TOLERANCE for c in volume_corners):
                continue

            # The colour its corners are drawn in
            drawn = {colour for c in volume_corners for p, colour in colours if math.dist(c, p) < CORNER_TOLERANCE}

            if len(drawn) != 1:
                raise ValueError('volume %d is drawn in the colours %s, not one' % (k, sorted(drawn)))

            volume_type = types.get((actor['shape_template'], drawn.pop()))

            if volume_type is None:
                raise ValueError('no physical volume type of Vermintide 2 has the shape template %08x and the colour of '
                                 'volume %d' % (actor['shape_template'], k))

            out[k] = volume_type

    if nav_tag_text is not None:
        by_hash = {volume['name']: k for k, volume in enumerate(volumes)}

        for name, volume_type in nav_tag_types(nav_tag_text).items():
            k = by_hash.get(name_hash32(name))

            if k is None:
                raise ValueError('the level has no volume %s' % name)

            # A volume with the same corners as an invisible wall looks like the wall. The other volume is the wall then.
            if k in out and not any(out.get(other) == out[k] and same_corners(volumes[other], volumes[k])
                                    for other in range(len(volumes)) if other != k):
                raise ValueError('%s is both %s and %s' % (name, out[k], volume_type))

            out[k] = volume_type

    for volume_type in set(out.values()):
        if not os.path.isfile(os.path.join(content_dir, volume_type + '.volume_type')):
            raise ValueError('Vermintide 2 has no volume type %s' % volume_type)

    return out


def set_types(level_text, types):
    """A source level with its volumes' types set, in the editor's data and in the level's: types is {id: type}."""
    for volume_id, volume_type in types.items():
        for id_key, type_key in (('Id', 'Type'), ('id', 'type')):
            at = level_text.index('%s = "%s"' % (id_key, volume_id))
            match = re.compile(r'\b%s = "[^"]*"' % type_key).search(level_text, at)
            next_id = level_text.find('%s = "' % id_key, at + 1)

            if not match or (0 <= next_id < match.start()):
                raise ValueError('volume %s has no %s' % (volume_id, type_key))

            level_text = level_text[:match.start()] + '%s = "%s"' % (type_key, volume_type) + level_text[match.end():]

    return level_text


def main():
    parser = argparse.ArgumentParser(description='Sets the types of a converted level\'s volumes to those of its '
                                                 'Vermintide 1 level.')
    parser.add_argument('vt1_dir', help='Vermintide 1\'s folder (the one with the bundle folder)')
    parser.add_argument('content_dir', help='the Modding Tools Content\'s content folder')
    parser.add_argument('package', help='the package of Vermintide 1 that has the level')
    parser.add_argument('vt1_level', help='the level of the package')
    parser.add_argument('nav_tag_volumes', help='the level\'s world_nav_tag_volumes.lua from Vermintide 1, decompiled')
    parser.add_argument('level', help='the converted world.level, which is changed')
    args = parser.parse_args()

    # The converter names the volumes' ids after their place in the compiled level
    from convert_level import volume_id

    data, _ = vt1_bundles.newest_resource(os.path.join(args.vt1_dir, 'bundle'), '%016x' % name_hash(args.package),
                                          args.vt1_level, 'level')
    types = level_volume_types(compiled_level.Level(data), args.content_dir,
                               open(args.nav_tag_volumes, encoding='utf8').read())

    with open(args.level, encoding='utf8') as f:
        text = f.read()

    text = set_types(text, {volume_id(k): volume_type for k, volume_type in types.items()})

    with open(args.level, 'w', encoding='utf8', newline='\n') as f:
        f.write(text)

    for volume_type in sorted(set(types.values())):
        print('%s: %d volumes' % (volume_type, sum(1 for t in types.values() if t == volume_type)))


if __name__ == '__main__':
    main()
