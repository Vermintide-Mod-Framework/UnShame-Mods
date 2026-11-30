"""Finds the number the Vermintide 2 SDK compiles each kind of flow node to, and writes them to flow_node_types.json, for
compiled_flow.py.

The names of the kinds of nodes are the strings of the SDK's compiler around get_unit_world_rotation, and a few more.
It compiles a test level that has one node of each kind, each followed by a Relay, and reads the compiled level: compiled
nodes are in the order of their ids, so each node's number is at its place. Data nodes (Boolean Data and so on) and
Relay Unit compile to no node of their own: their place in the table of nodes points at another node. Kinds the compiler
rejects or crashes on are left out: those it says need a value set (Level Story, Trigger), and Timpani's (Vermintide 1's
sound system, which Vermintide 2 doesn't have) with Level Sound.

Usage:
  flow_node_types.py <Vermintide 2 SDK dir> <work dir>
"""
import argparse, json, os, re, struct, subprocess, time

import sjson

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, 'flow_node_types.json')

EXTRA = ['level_unit', 'level_loaded', 'external_event', 'trigger', 'flow_subroutine', 'max', 'min', 'level_particle_effect',
         'level_story', 'level_update', 'set_unit_local_position', 'set_unit_local_rotation', 'set_unit_local_scale',
         'get_unit_local_position', 'random_numeric', 'unit_spawned']
LEFT_OUT = ['level_sound']
TEST_LEVEL = 'levels/flow_node_types/world'
SKYDOME = 'core/editor_slave/units/skydome/skydome'


def compiler_names(sdk_dir):
    exe = open(os.path.join(sdk_dir, 'sdk', 'engine', 'win64', 'dev', 'stingray_win64_dev_x64_compiler_1.exe'), 'rb').read()
    i = exe.find(b'get_unit_world_rotation\0')
    names = [m.group().decode() for m in re.finditer(rb'(?<=\0)[a-z_0-9]{3,}(?=\0)', exe[i - 3000:i + 3000])]
    names = list(dict.fromkeys(names + EXTRA))
    return [n for n in names if 'timpani' not in n and n not in LEFT_OUT and n != 'relay']


def test_level(names):
    nodes = []

    for n in names:
        for t in (n, 'relay'):
            nodes.append({'id': '00000000-0000-0000-0000-%012d' % (len(nodes) + 1), 'type': t})

    return {
        'flow': {'nodes': nodes}, 'level_references': [], 'level_settings': {'num_background_units': 1}, 'object_sets': {},
        'overrides': [], 'particle_effects': [], 'prototypes': [], 'scatter': [], 'sounds': [], 'splines': [], 'stories': [],
        'triggers': [], 'volumes': [],
        'units': [{'cameras': {}, 'data': {}, 'id': 'skydome', 'lights': {}, 'material': SKYDOME, 'materials': {}, 'name': '',
                   'pos': [0, 0, 0], 'rot': [0, 0, 0, 1], 'scl': [1, 1, 1], 'type': SKYDOME}],
    }, nodes


def compile_level(sdk_dir, work, level):
    """Compiles the level and returns the compiler's log. The compiler only compiles a source newer than it last saw."""
    src = os.path.join(work, 'source', *TEST_LEVEL.split('/')) + '.level'
    os.makedirs(os.path.dirname(src), exist_ok=True)

    with open(src, 'w', newline='\n') as f:
        f.write(sjson.dumps(level))

    stamp = time.time() + 60
    os.utime(src, (stamp, stamp))
    engine = os.path.join(sdk_dir, 'sdk', 'engine', 'win64', 'dev')
    log = os.path.join(work, 'log.txt')

    with open(log, 'w') as out:
        subprocess.run([os.path.join(engine, 'stingray_win64_dev_x64.exe'), '--compile-for', 'win32',
                        '--source-dir', os.path.join(work, 'source'), '--data-dir', os.path.join(work, 'data'),
                        '--bundle-dir', os.path.join(work, 'bundle'), '--map-source-dir', 'core', os.path.join(sdk_dir, 'sdk')],
                       cwd=engine, stdout=out, stderr=out)

    return open(log, encoding='utf8', errors='replace').read()


def compiled_flow(work):
    """The compiled test level's flow: the data the compiler wrote for it, found as the newest level of version 184."""
    found = []

    for folder, _, files in os.walk(os.path.join(work, 'data', 'data')):
        for f in files:
            path = os.path.join(folder, f)

            with open(path, 'rb') as file:
                head = file.read(4)

            if head == struct.pack('<I', 184):
                found.append((os.path.getmtime(path), path))

    data = open(max(found)[1], 'rb').read()
    head = struct.unpack_from('<42I', data, 0)
    return data[head[7]:head[8]]


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('sdk_dir', help='the Vermintide 2 SDK\'s folder')
    parser.add_argument('work_dir', help='a folder for the test level and what the compiler writes')
    args = parser.parse_args()
    names = compiler_names(args.sdk_dir)
    rejected = {}

    while True:
        level, nodes = test_level(names)
        log = compile_level(args.sdk_dir, args.work_dir, level)
        bad = {nodes[int(n) - 1]['type']: 'needs a value set'
               for n in re.findall(r'error:.*?`00000000-0000-0000-0000-(\d{12})`', log)}
        parse = re.search(r'world\.level\((\d+):\d+\): (.*)', log)

        # A kind the parser rejects: the line it gives is where that node starts
        if parse:
            lines = sjson.dumps(level).split('\n')
            starts = [k for k, line in enumerate(lines, 1) if line == '\t\t{']
            bad[nodes[starts.index(int(parse.group(1)))]['type']] = parse.group(2).strip()

        if not bad:
            break

        for n, why in bad.items():
            rejected[n] = why
            names.remove(n)

    flow = compiled_flow(args.work_dir)
    count, table = struct.unpack_from('<II', flow, 0)

    if count != len(nodes):
        raise ValueError('%d nodes compiled for %d' % (count, len(nodes)))

    offsets = [struct.unpack_from('<I', flow, table + 4 * k)[0] for k in range(count)]
    types = {'relay': 20}

    for k, node in enumerate(nodes):
        if node['type'] != 'relay':
            types[node['type']] = None if offsets.count(offsets[k]) > 1 else struct.unpack_from('<I', flow, offsets[k])[0]

    with open(OUT, 'w', newline='\n') as f:
        json.dump({'types': types, 'rejected': rejected}, f, indent=1, sort_keys=True)

    print('%d kinds of node, %d with no node of their own, %d rejected' % (
        len(types), sum(1 for v in types.values() if v is None), len(rejected)))


if __name__ == '__main__':
    main()
