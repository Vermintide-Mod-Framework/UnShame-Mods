"""Sets the light and fog of the levels' environments from Vermintide 1's, setting by setting. Run it after
red_moon_inn/tools/convert_environment.py, which gives every setting the same.

The rules are Waterfront's (mini_missions_v1_port/AGENTS.md, "Light and fog"), used for each setting on its own:

  exposure       0.045 x Vermintide 1's exposure / 0.352, its Garden of Morr's exposure
  ambient_tint   2.22 x Vermintide 1's ambient tint
  fog            two height fogs, together 2 / fog_depth_range.y thick at the height players are mostly at
  fog_color      Vermintide 1's colour, as bright on screen next to Waterfront's as it was in Vermintide 1

death_zone, the fade to black, is left as it is.

  set_light_and_fog.py <Vermintide 1 dir>
"""
import os, struct, sys

HERE = os.path.dirname(os.path.abspath(__file__))
MODS = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, os.path.join(MODS, 'red_moon_inn', 'tools'))

import convert_environment
import sjson
import vt1_bundles
from vt1_bundles import name_hash, name_hash32

# Each level, Vermintide 1's name for it, the height players are mostly at and the height the fog ends at. The fog ends
# 32 m above the highest places enemies spawn, as Man the Ramparts' does.
LEVELS = [('the_courier', 'stromdorf_hills', 12, 98), ('reaching_out', 'stromdorf_town', 9, 54)]

EXPOSURE = 0.045 / 0.352
AMBIENT = 2.22
# Waterfront's two height fogs, as (density, falloff). Only their densities are scaled.
FOGS = {'fog0_settings': (0.055, 262), 'fog1_settings': (0.23, 3414.67)}
# Waterfront's default setting: the brightness of its fog colour, of Vermintide 1's, and of its sun
WATERFRONT_FOG, WATERFRONT_VT1_FOG, WATERFRONT_SUN = 0.0906, 0.0093, 0.0687
# The brightest a fog colour gets: the converter's own
BRIGHTEST_FOG = 0.2

READ = ('fog_color', 'fog_depth_range', 'exposure', 'ambient_tint', 'sun_color')


def brightness(color):
    return sum(color) / 3


def vt1_settings(vt1_dir, vt1_level):
    """Each setting of the level's environment: its name's hash, and the variables in READ"""
    package = 'resource_packages/levels/dlc_stromdorf/dlc_' + vt1_level
    data, _ = vt1_bundles.newest_resource(os.path.join(vt1_dir, 'bundle'), '%016x' % name_hash(package),
                                          'environment/%s_01' % vt1_level, 'shading_environment')
    environment = convert_environment.Environment(data)
    names = {name_hash32(name): name for name in READ}
    out = {}

    for setting, values, _ in environment.settings:
        variables = {}

        for type_id, _, variable, offset in environment.variables:
            if variable in names:
                count = convert_environment.TYPES[type_id][0] // 4
                variables[names[variable]] = struct.unpack_from('<%df' % count, values, offset)

        out[setting] = variables

    return out


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)

    vt1_dir = sys.argv[1]

    for level, vt1_level, height, fog_top in LEVELS:
        path = os.path.join(MODS, 'stromdorf_v1_port', 'levels', 'stromdorf_v1_port', level, 'environment',
                            level + '.shading_environment')
        source = sjson.loads(open(path, encoding='utf8').read())
        vt1 = vt1_settings(vt1_dir, vt1_level)

        for name, setting in source['settings'].items():
            if name == 'death_zone':
                continue

            # A setting the flow doesn't name has its hash as its name
            old = vt1.get(name_hash32(name)) or vt1[int(name, 16)]
            new = setting['variables']
            new['exposure'] = round(EXPOSURE * old['exposure'][0], 5)
            new['ambient_tint'] = [round(AMBIENT * c, 4) for c in old['ambient_tint']]

            thickness = sum(density * (fog_top - height) / falloff for density, falloff in FOGS.values())
            scale = 2 / old['fog_depth_range'][1] / thickness

            for fog, (density, falloff) in FOGS.items():
                new[fog] = [round(scale * density, 5), fog_top, falloff]

            color = old['fog_color']
            sun = max(brightness(old['sun_color']), 0.001)
            wanted = WATERFRONT_FOG * brightness(color) / WATERFRONT_VT1_FOG * WATERFRONT_SUN / sun
            factor = min(wanted, BRIGHTEST_FOG) / brightness(color) if brightness(color) else 0
            new['fog_color'] = [round(factor * c, 5) for c in color]
            print(level, name, {k: new[k] for k in ('exposure', 'ambient_tint', 'fog0_settings', 'fog_color')})

        open(path, 'w', encoding='utf8', newline='').write(sjson.dumps(source))


if __name__ == '__main__':
    main()
