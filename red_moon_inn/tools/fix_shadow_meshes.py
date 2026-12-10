"""Gives units that port_unit.py ported before it knew shadow meshes the settings it gives them now: a mesh whose only
material is a shadow material is hidden and casts the unit's shadow, and has no physics actors. The .unit and .physics are
changed in place; the .bsi is only read.

  fix_shadow_meshes.py <unit file> [<unit file> ...]
"""
import argparse, os, zlib

import sjson
from port_unit import SHADOW_MATERIALS, SHADOW_RENDERABLE


def geometry_materials(bsi_path):
    """{geometry: set of the material slots it uses} of a .bsi, compressed or not."""
    data = open(bsi_path, 'rb').read()
    text = zlib.decompress(data[8:]).decode() if data[:4] == b'bsiz' else data.decode()
    return {name: {m['name'] for m in geometry['materials']} for name, geometry in sjson.loads(text)['geometries'].items()}


def fix(unit_path):
    """Fixes one unit. Returns its shadow meshes and the physics actors taken off them."""
    unit = sjson.loads(open(unit_path, encoding='utf8').read())
    shadow_slots = {slot for slot, material in unit['materials'].items() if material in SHADOW_MATERIALS}
    shadows = sorted(name for name, slots in geometry_materials(unit_path[:-len('.unit')] + '.bsi').items()
                     if slots and slots <= shadow_slots)

    for name in shadows:
        unit['renderables'][name] = dict(SHADOW_RENDERABLE)

    with open(unit_path, 'w', encoding='utf8', newline='\n') as f:
        f.write(sjson.dumps(unit))

    removed = []
    physics_path = unit_path[:-len('.unit')] + '.physics'

    if os.path.exists(physics_path):
        physics = sjson.loads(open(physics_path, encoding='utf8').read())
        removed = [a['name'] for a in physics['actors'] if a['node'] in shadows]
        physics['actors'] = [a for a in physics['actors'] if a['node'] not in shadows]

        with open(physics_path, 'w', encoding='utf8', newline='\n') as f:
            f.write(sjson.dumps(physics))

    return shadows, removed


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('units', nargs='+', help='.unit files ported by port_unit.py, with their .bsi beside them')
    args = parser.parse_args()

    for path in args.units:
        shadows, removed = fix(path)
        print('%s: shadow meshes %s; actors taken off %s' % (os.path.basename(path), ', '.join(shadows) or 'none',
                                                              ', '.join(removed) or 'none'))


if __name__ == '__main__':
    main()
