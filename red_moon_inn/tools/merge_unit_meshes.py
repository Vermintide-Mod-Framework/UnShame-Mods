"""Merges the meshes of a unit that port_unit.py ported into one mesh, in the unit's own space. The .bsi, .unit and
.physics are changed in place.

The compiler stores a mesh's positions as half floats, relative to the mesh's own node. Half floats have steps of 6 cm
from 64 to 128 m and 12 cm from 128 to 256 m, so where two meshes meet far from their nodes, the two sides are rounded
differently and a gap opens between them, even when their borders meet in the .bsi. Waterfront's harbour water, seven
meshes hundreds of metres across, had gaps like that along its borders. In one mesh, both sides of a border are the
same vertices: the compiler merges vertices that are the same.

The merged mesh is named after the unit, as port_unit.py names a unit's only mesh. It takes the renderable settings and
the physics actor of the first mesh, so the meshes should be alike, as the water's are.

  merge_unit_meshes.py <unit .unit file>
"""
import argparse, os

import sjson
from weld_unit_meshes import node_matrices, read_bsi, to_world, write_bsi

IDENTITY = [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]


def rotate(m, v):
    """A direction turned by the matrix's rotation, without its translation."""
    return [v[0] * m[i] + v[1] * m[4 + i] + v[2] * m[8 + i] for i in range(3)]


def merge_geometries(bsi, merged_name):
    """The .bsi with its geometries as one, under one node at the root's place. Returns the names it had."""
    matrices = node_matrices(bsi['nodes'])
    names = sorted(bsi['geometries'])
    first = bsi['geometries'][names[0]]
    channels = [s['channels'] for s in first['streams']]
    merged_streams = [{'channels': c, 'data': [], 'size': 0, 'stride': s['stride']}
                      for c, s in zip(channels, first['streams'])]
    indices, smoothing, materials = [], [], {}

    for name in names:
        geometry = bsi['geometries'][name]
        assert [s['channels'] for s in geometry['streams']] == channels, name
        m = matrices[name]
        base = merged_streams[0]['size']

        for k, stream in enumerate(geometry['streams']):
            width = stream['stride'] // 4
            semantic = stream['channels'][0]['name']
            out = merged_streams[k]

            for i in range(0, len(stream['data']), width):
                value = stream['data'][i:i + width]

                if semantic == 'POSITION':
                    value = list(to_world(m, value))
                elif semantic in ('NORMAL', 'TANGENT', 'BINORMAL'):
                    value = rotate(m, value)

                out['data'] += value
                out['size'] += 1

        first_triangle = len(indices) // 3
        indices += [i + base for i in geometry['indices']['streams'][0]]
        smoothing += geometry['smoothing']

        for material in geometry['materials']:
            materials.setdefault(material['name'], []).extend(first_triangle + p for p in material['primitives'])

    bsi['geometries'] = {merged_name: {
        'indices': {'size': len(indices), 'streams': [list(indices) for _ in merged_streams], 'type': 'TRIANGLE_LIST'},
        'materials': [{'name': n, 'primitives': p} for n, p in materials.items()],
        'smoothing': smoothing,
        'streams': merged_streams,
    }}

    root_name, root = next(iter(bsi['nodes'].items()))
    root['children'] = {merged_name: {'geometries': [merged_name], 'local': IDENTITY, 'parent': root_name}}
    return names


def merge_unit(unit, merged_name, old_names):
    """The .unit with one LOD group and one renderable for the merged mesh, with the first mesh's settings."""
    unit['renderables'] = {merged_name: unit['renderables'][old_names[0]]}
    unit['lod'] = [{
        'bounding_volume': merged_name,
        'name': 'lod',
        'orientation': merged_name,
        'steps': [{'renderables': [merged_name], 'visible_height_range': [1, 0.01]}],
    }]
    return unit


def merge_physics(physics, merged_name, old_names):
    """The .physics with one actor for the merged mesh, as the first mesh's actor was."""
    first = next(a for a in physics['actors'] if a['node'] == old_names[0])
    actor = dict(first, name='c_detailed', node=merged_name)
    actor['shapes'] = [dict(s, shape=merged_name) for s in first['shapes']]
    others = [a for a in physics['actors'] if a['node'] not in old_names]
    physics['actors'] = [actor] + others
    return physics


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('unit', help='the .unit file of a unit ported by port_unit.py, with its .bsi and .physics')
    args = parser.parse_args()

    base = args.unit[:-len('.unit')]
    merged_name = 'g_' + os.path.basename(base)

    bsi = read_bsi(base + '.bsi')
    old_names = merge_geometries(bsi, merged_name)
    write_bsi(base + '.bsi', bsi)

    unit = sjson.loads(open(args.unit, encoding='utf8').read())
    with open(args.unit, 'w', encoding='utf8', newline='\n') as f:
        f.write(sjson.dumps(merge_unit(unit, merged_name, old_names)))

    if os.path.exists(base + '.physics'):
        physics = sjson.loads(open(base + '.physics', encoding='utf8').read())
        with open(base + '.physics', 'w', encoding='utf8', newline='\n') as f:
            f.write(sjson.dumps(merge_physics(physics, merged_name, old_names)))

    print('%d meshes merged into %s.' % (len(old_names), merged_name))


if __name__ == '__main__':
    main()
