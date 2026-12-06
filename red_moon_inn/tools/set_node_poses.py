"""Gives the units of a converted level the node poses Vermintide 1's level gives them, for the nodes convert_level.py
keeps (KEPT_NODE_POSES), in what the game reads (sub_orientations) and in the editor's metadata (OverridePoses). It is
for a level that was converted before convert_level.py kept these poses and has been changed in the editor since. Units
are found by their ids. A unit that has node poses already keeps them.

  set_node_poses.py <Vermintide 1 dir> <world.level> --package <package> --vt1-level <level>
"""
import argparse, os, uuid

import compiled_level
import convert_level
import sjson
import vt1_bundles
from vt1_bundles import name_hash, name_hash32


def vt1_node_poses(vt1_dir, package, vt1_level):
    """The kept node poses of Vermintide 1's level, by the ids its units have in the converted level."""
    data, _ = vt1_bundles.newest_resource(os.path.join(vt1_dir, 'bundle'), '%016x' % name_hash(package), vt1_level, 'level')
    level = compiled_level.Level(data)
    kept = {name_hash32(n): n for n in convert_level.KEPT_NODE_POSES}
    units = level.units()
    out = {}

    for k, poses in level.node_poses().items():
        poses = [{'name': kept[p['node']], 'pos': p['pos'], 'rot': p['rot'], 'scl': p['scl']} for p in poses
                 if p['node'] in kept]

        if poses:
            out[str(uuid.uuid5(convert_level.ID_NAMESPACE, '%016x' % units[k]['id']))] = poses

    return out


def written(value, indent):
    out = []
    sjson._write(value, indent, out)
    return ''.join(out)


def set_node_poses(text, poses_by_id):
    """The level's text with the poses given to its units that have none, and the names of the units changed and of
    those that kept poses of their own."""
    changed, kept_own = [], []

    for u in sjson.loads(text)['units']:
        poses = poses_by_id.get(u['id'])

        if not poses:
            continue

        if u.get('sub_orientations'):
            kept_own.append(u['name'])
            continue

        # The searches start with a line break so that they find whole lines: the flow names unit ids too, further in
        # The game's entry: sub_orientations comes just before type
        start = text.index('\n\t\tid = "%s"\n' % u['id'])
        at = text.index('\n\t\ttype = ', start) + 1
        text = text[:at] + '\t\tsub_orientations = %s\n' % written(poses, 2) + text[at:]

        # The editor's entry: OverridePoses comes after Id, and is empty here as the game's entry had no poses
        start = text.index('\n\t\t\tId = "%s"\n' % u['id'])
        empty = '\n\t\t\tOverridePoses = {\n\t\t\t}\n'
        at = text.index(empty, start) + 1
        empty = empty[1:]
        assert at < text.index('\n\t\t\tType = ', start), u['name']
        override = {p['name']: {'Pos': convert_level._vector(p['pos']), 'Rot': convert_level._rotation(p['rot']),
                                'Scl': convert_level._vector(p['scl'])} for p in poses}
        text = text[:at] + '\t\t\tOverridePoses = %s\n' % written(override, 3) + text[at + len(empty):]
        changed.append(u['name'])

    return text, changed, kept_own


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('vt1_dir', help='Vermintide 1\'s folder (the one with the bundle folder)')
    parser.add_argument('level', help='the converted world.level, changed in place')
    parser.add_argument('--package', required=True, help='the package of Vermintide 1 that has the level')
    parser.add_argument('--vt1-level', required=True, help='the level of Vermintide 1 the level was converted from')
    args = parser.parse_args()

    poses_by_id = vt1_node_poses(args.vt1_dir, args.package, args.vt1_level)
    text = open(args.level, encoding='utf8', newline='').read()
    text, changed, kept_own = set_node_poses(text, poses_by_id)
    open(args.level, 'w', encoding='utf8', newline='').write(text)
    print('%d units have node poses from Vermintide 1.' % len(changed))

    if kept_own:
        print('%d units keep the poses they have: %s' % (len(kept_own), ', '.join(sorted(kept_own))))


if __name__ == '__main__':
    main()
