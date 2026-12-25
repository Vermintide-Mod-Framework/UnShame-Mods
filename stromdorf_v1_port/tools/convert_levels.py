"""Converts the levels from Vermintide 1 again: the units, the flow, the sounds and the boss's spawners. It replaces a
level's world.level, so it's only for a level nobody has edited in the editor.

unit_substitutions.json has the units that are placed under another name: the terrains, the units made for this mod
(hashes are Vermintide 1 units whose names aren't known), and trees Vermintide 2 has fewer kinds of.

  convert_levels.py <Vermintide 1 dir> <Content dir> <SDK dir> <Vermintide 1's source code>
                    [--level <level>]
"""
import argparse, json, os, subprocess, sys, tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
MOD = os.path.dirname(HERE)
TOOLS = os.path.join(os.path.dirname(MOD), 'red_moon_inn', 'tools')
LEVELS = {'the_courier': 'dlc_stromdorf_hills', 'reaching_out': 'dlc_stromdorf_town'}


def run(*command):
    subprocess.run([sys.executable, *command], cwd=TOOLS, check=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('vt1')
    parser.add_argument('content')
    parser.add_argument('sdk')
    parser.add_argument('vt1_source')
    parser.add_argument('--level', choices=LEVELS)
    args = parser.parse_args()
    substitutions = json.load(open(os.path.join(HERE, 'unit_substitutions.json'), encoding='utf8'))

    for level in [args.level] if args.level else LEVELS:
        vt1_level = LEVELS[level]
        folder = 'levels/stromdorf_v1_port/' + level
        out = os.path.join(MOD, folder, 'world.level')
        report = os.path.join(tempfile.gettempdir(), level + '_conversion.txt')
        package = 'resource_packages/levels/dlc_stromdorf/' + vt1_level
        units = []

        for old, new in {**substitutions['levels'][level], **substitutions['both']}.items():
            units += ['--substitute', '%s=%s' % (old, new)]

        for old, new in substitutions['replace'].items():
            units += ['--replace', '%s=%s' % (old, new)]

        run('convert_level.py', args.vt1, args.content, args.sdk, 'vt1_strings.txt', out, report,
            '--package', package, '--vt1-level', 'levels/%s/world' % vt1_level, '--level-resource', folder + '/world',
            '--shading-environment', '%s/environment/%s' % (folder, level), '--nav-tag-volumes',
            os.path.join(args.vt1_source, 'levels', vt1_level, 'world_nav_tag_volumes.lua'), *units)
        run('port_flow.py', args.vt1, args.content, args.sdk, 'vt1_strings.txt', package,
            'levels/%s/world' % vt1_level, out, '--level-resource', folder + '/world')
        run('port_sounds.py', 'apply', args.content, out, os.path.join(HERE, 'sound_replacements.json'))

        # The boss calls allies from the spawners named default. Vermintide 1 called these chieftain_spawners.
        text = open(out, encoding='utf8', newline='').read()

        with open(out, 'w', encoding='utf8', newline='') as f:
            f.write(text.replace('terror_event_id = "chieftain_spawners"', 'terror_event_id = "default"'))

        print('What the conversion of %s left out: %s' % (level, report))


if __name__ == '__main__':
    main()
