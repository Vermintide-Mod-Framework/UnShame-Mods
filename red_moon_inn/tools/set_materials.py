"""Gives every placement of a unit in a level a material for one of its slots, in the flow the game runs (the unit's
materials) and in the editor's metadata (its MaterialSlots). For units Vermintide 2 has only with its red placeholder
material: see port_unit.py --materials-only.

  set_materials.py <world.level> <unit> <slot> <material>
"""
import argparse

import sjson


def set_materials(text, unit_type, slot, material):
    """The level's text with the placements of unit_type given material for slot, and how many were changed."""
    names = [u['name'] for u in sjson.loads(text)['units'] if u['type'] == unit_type]

    for name in names:
        # The editor's entry: MaterialSlots comes just before Name
        old = '\t\t\tMaterialSlots = {\n\t\t\t}\n\t\t\tName = "%s"\n' % name
        new = '\t\t\tMaterialSlots = {\n\t\t\t\t%s = "%s"\n\t\t\t}\n\t\t\tName = "%s"\n' % (slot, material, name)
        assert text.count(old) == 1, name
        text = text.replace(old, new)

        # The game's entry: materials comes just before name
        old = '\t\tmaterials = {\n\t\t}\n\t\tname = "%s"\n' % name
        new = '\t\tmaterials = {\n\t\t\t%s = "%s"\n\t\t}\n\t\tname = "%s"\n' % (slot, material, name)
        assert text.count(old) == 1, name
        text = text.replace(old, new)

    return text, len(names)


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('level')
    parser.add_argument('unit', help='the unit, as units/architecture/tunnels/tunnels_segment_end_01')
    parser.add_argument('slot', help='the slot of the unit\'s mesh, as the unit\'s materials name it')
    parser.add_argument('material')
    args = parser.parse_args()

    text = open(args.level, encoding='utf8', newline='').read()
    text, count = set_materials(text, args.unit, args.slot, args.material)
    open(args.level, 'w', encoding='utf8', newline='').write(text)
    print('%d placements of %s have %s for %s.' % (count, args.unit, args.material, args.slot))


if __name__ == '__main__':
    main()
