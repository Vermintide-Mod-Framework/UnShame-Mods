"""Reads the flow of a compiled level of Vermintide 1 (level version 0xa1), and prints it.

What is known of it was found by comparing levels the Vermintide 2 SDK compiled with their source: the inn mod's own level,
and test levels made for it. Vermintide 2 compiles flow the same way, with a few differences, which are noted.

The level keeps three things for its flow:
  the flow (level header 7 to 8)
  the memory the nodes start with (level header 8, as long as the flow says): the values set in the editor, such as strings,
    numbers and booleans, at the place of each node's variable
  the level units in the flow (level header 11 and 12): the unit's index, the node's index and a number, 12 bytes each

The flow starts with a header of 21 numbers:
  0  the number of nodes
  1  where the table of nodes is: where each node starts
  2  the number of event nodes (Level Loaded, External Event and so on)
  3  where the table of event nodes is: for each, the 32 bit hash of its event's name and the node's index, sorted by hash
  19 the length of the flow
  20 the length of the nodes' memory

A node starts with a number for its type (TYPES), where its inputs that come from other nodes are listed (0 if none), and
where its memory starts. Nodes are in the order of their ids in the source. A connection to another node is a 32 bit
number: the node's index, and the index of the node's input event times 65536.

An input that comes from another node's output has that output's place in memory.
"""
import argparse, json, os, re, struct

import compiled_level
import vt1_bundles

LEVEL_FLOW = 7
LEVEL_FLOW_MEMORY = 8
LEVEL_FLOW_UNITS = 11

HEADER_NODES = 0
HEADER_NODE_TABLE = 1
HEADER_EVENTS = 2
HEADER_EVENT_TABLE = 3
HEADER_LENGTH = 19
HEADER_MEMORY = 20

# The numbers of the kinds of node, from flow_node_types.py: what the Vermintide 2 SDK compiles them to. Vermintide 1's
# nodes up to 46 match these: its inn's Level Story nodes (46) have the indices of its 8 stories, its Level Particle Effect
# nodes (32) those of its effects, and it has a Trigger node (35) for each of its triggers. Higher numbers are Vermintide
# 2's, and may name other kinds in Vermintide 1.
# The test level can't have nodes that need a unit, effect, story or shape set; their numbers are from the inn mod's level
# and the keep, compiled with their source.
FOUND_IN_LEVELS = {
    'custom_script_node': 17,
    'level_unit': 10,
    'trigger': 35,
    'level_particle_effect': 32,
    'level_story': 46,
}


def read_types():
    with open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'flow_node_types.json'), encoding='utf8') as f:
        found = json.load(f)['types']

    found.update(FOUND_IN_LEVELS)
    types = {}

    for name, number in sorted(found.items()):
        if number is not None:
            types[number] = name if number not in types else types[number] + ' / ' + name

    return types


TYPES = read_types()

# The types of variables
VARIABLE_TYPES = {1: 'unit', 4: 'vector3', 5: 'float', 6: 'bool', 7: 'string', 10: 'instance_id'}


def target(value):
    """A connection: (the node's index, the index of its input event)."""
    return value & 0xffff, value >> 16


class Flow:
    def __init__(self, level):
        head = struct.unpack_from('<42I', level, 0)
        self.data = level[head[LEVEL_FLOW]:head[LEVEL_FLOW_MEMORY]]
        self.head = struct.unpack_from('<21I', self.data, 0)
        start = head[LEVEL_FLOW_MEMORY]
        self.memory = level[start:start + self.head[HEADER_MEMORY]]
        self.unit_nodes = {node: unit for unit, node, _ in (
            struct.unpack_from('<3I', level, head[LEVEL_FLOW_UNITS + 1] + 12 * k) for k in range(head[LEVEL_FLOW_UNITS]))}
        offsets = [self._u32(self.head[HEADER_NODE_TABLE] + 4 * k) for k in range(self.head[HEADER_NODES])]
        ends = sorted(set(offsets)) + [self.head[HEADER_LENGTH]]
        self.nodes = [(start, min(e for e in ends if e > start)) for start in offsets]
        self.events = {node: h for h, node in (
            struct.unpack_from('<II', self.data, self.head[HEADER_EVENT_TABLE] + 8 * k) for k in range(self.head[HEADER_EVENTS]))}

    def _u32(self, pos):
        return struct.unpack_from('<I', self.data, pos)[0]

    def words(self, k):
        start, end = self.nodes[k]
        return struct.unpack_from('<%dI' % ((end - start) // 4), self.data, start)

    def string(self, pos):
        end = self.data.index(b'\0', pos)
        return self.data[pos:end].decode('utf8', 'replace'), end + 1

    def memory_string(self, pos):
        end = self.memory.index(b'\0', pos)
        return self.memory[pos:end].decode('utf8', 'replace')

    def value(self, variable_type, pos):
        """The value a node's memory starts with at pos. A value that isn't set has no place (0xffffffff)."""
        if pos == 0xffffffff:
            return 'not set'
        if variable_type == 7:
            return repr(self.memory_string(pos))
        if variable_type == 5:
            return '%g' % struct.unpack_from('<f', self.memory, pos)[0]
        if variable_type == 6:
            return 'true' if struct.unpack_from('<I', self.memory, pos)[0] else 'false'
        if variable_type == 4:
            return '(%g, %g, %g)' % struct.unpack_from('<3f', self.memory, pos)
        return '?'

    def script_node(self, k):
        """A custom script node: (function, [(type, memory, name)] of inputs, [(type, memory, name hash)] of outputs,
        [[targets] of each out event])."""
        start, _ = self.nodes[k]
        w = self.words(k)
        _, links, memory, _, _, function_at, inputs, inputs_at, outputs, outputs_at, events, events_at = w[:12]
        kind = self.data[function_at]
        name, pos = self.string(function_at + 1)

        if kind == 1:
            method, _ = self.string(pos)
            name = '%s.%s' % (name, method)

        ins, pos = [], inputs_at

        for _ in range(inputs):
            variable_type, at = struct.unpack_from('<II', self.data, pos)
            text, end = self.string(pos + 8)
            ins.append((variable_type, at, text))
            pos = (end + 3) // 4 * 4

        outs = [struct.unpack_from('<3I', self.data, outputs_at + 12 * n) for n in range(outputs)]
        lists, pos = [], start + 48

        for _ in range(events):
            count = self._u32(pos)
            lists.append([target(self._u32(pos + 4 + 4 * n)) for n in range(count)])
            pos += 4 + 4 * count

        return name, ins, outs, lists

    def target_lists(self, k, first):
        """The lists of connections that follow a node's words from word first: a number and the connections, each."""
        w = self.words(k)
        lists, n = [], first

        while n < len(w) and 0 < w[n] < 1000 and n + w[n] < len(w):
            lists.append([target(t) for t in w[n + 1:n + 1 + w[n]]])
            n += 1 + w[n]

        return lists


def level_data(vt1_dir, package, level):
    data, _ = vt1_bundles.newest_resource(os.path.join(vt1_dir, 'bundle'), '%016x' % vt1_bundles.name_hash(package),
                                          level, 'level')
    return data


def describe(flow, names, unit_names):
    """Lines that describe each node."""
    outputs = {}

    for k, (start, _) in enumerate(flow.nodes):
        if flow._u32(start) == 17:
            for variable_type, at, name_h in flow.script_node(k)[2]:
                outputs[at] = '%d.%s' % (k, names.get(name_h, '%08x' % name_h))
        elif flow._u32(start) == 10:
            outputs[flow.words(k)[2]] = '%d.unit' % k

    def targets(lists):
        return ' | '.join(', '.join('%d' % n if e == 0 else '%d:%d' % (n, e) for n, e in l) for l in lists)

    lines = []
    first_at = {}

    for k, (start, _) in enumerate(flow.nodes):
        first_at.setdefault(start, k)

    for k, (start, _) in enumerate(flow.nodes):
        node_type = flow._u32(start)
        w = flow.words(k)
        name = TYPES.get(node_type, 'type %d' % node_type)

        # Data nodes and Relay Unit have no node of their own: their place is another node's
        if first_at[start] != k:
            line = 'shares its place with node %d: one of them is a data node or Relay Unit' % first_at[start]
        elif node_type == 17:
            function, ins, outs, lists = flow.script_node(k)
            args = ', '.join('%s = %s' % (n, outputs.get(at) or flow.value(t, at)) for t, at, n in ins)
            returns = ', '.join(names.get(h, '%08x' % h) for _, _, h in outs)
            line = '%s(%s)' % (function, args)

            if returns:
                line += ' -> ' + returns
            if lists:
                line += ' => ' + targets(lists)
        elif node_type == 0:
            event = names.get(flow.events.get(k), '%08x' % flow.events.get(k, 0))
            line = 'event %s => %s' % (event, targets(flow.target_lists(k, 3)))
        elif node_type == 10:
            unit = flow.unit_nodes.get(k)
            line = 'level_unit %s' % unit_names(unit)
            in_events = [names.get(flow._u32(w[4] + 4 * n), '%08x' % flow._u32(w[4] + 4 * n)) for n in range(w[3])]
            out_events = [names.get(flow._u32(w[6] + 4 * n), '%08x' % flow._u32(w[6] + 4 * n)) for n in range(w[5])]
            lists = flow.target_lists(k, 11)

            # The unit's flow inputs set in the level: a name (32 bit hash), where its value is in memory (no place:
            # not set) and its size. A string's size is 128.
            inputs = []

            for n in range(w[7]):
                name_h, at, size = struct.unpack_from('<3I', flow.data, w[8] + 12 * n)
                value = flow.value(7 if size == 128 else 5, at)
                inputs.append('%s = %s' % (names.get(name_h, '%08x' % name_h), value))

            if inputs:
                line += ' (%s)' % ', '.join(inputs)
            if in_events:
                line += ' in: ' + ', '.join(in_events)
            if out_events:
                line += ' out: ' + ', '.join('%s => %s' % (e, targets(lists[n:n + 1])) for n, e in enumerate(out_events))
        elif name in ('relay', 'once', 'randomize'):
            line = '%s => %s' % (name, targets(flow.target_lists(k, 3)))
        elif name == 'delay':
            line = 'delay %s s => %s' % (flow.value(5, w[2]), targets(flow.target_lists(k, 3)))
        elif name == 'level_story':
            line = 'level_story %d' % w[2]
        elif name == 'level_particle_effect':
            line = 'level_particle_effect %d' % w[2]
        elif name == 'debug_print':
            line = 'debug_print %s' % flow.value(7, w[3])
        else:
            line = '%s: %s' % (name, ' '.join(str(x) for x in w[1:]))

        lines.append('%d %s' % (k, line))

    return lines


def read_flow_strings(root, by32):
    """Adds the quoted strings of the flow files under a folder to {hash32: string}: the names of units' flow events,
    which can have spaces."""
    for folder, _, files in os.walk(root):
        for f in files:
            if f.endswith('.flow'):
                text = open(os.path.join(folder, f), encoding='utf8', errors='replace').read()

                for s in set(re.findall(r'"([^"\n]+)"', text)):
                    by32.setdefault(vt1_bundles.name_hash32(s), s)


def main():
    import convert_level
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('vt1_dir', help='Vermintide 1\'s folder (the one with the bundle folder)')
    parser.add_argument('content_dir', help='the Modding Tools Content\'s content folder, for names')
    parser.add_argument('strings', help='the strings of Vermintide 1\'s bundles, made by vt1_strings.py')
    parser.add_argument('package', help='the package of the level, as resource_packages/levels/inn')
    parser.add_argument('level', help='the level, as levels/inn/world')
    args = parser.parse_args()
    data = level_data(args.vt1_dir, args.package, args.level)
    flow = Flow(data)
    by64, by32 = convert_level.read_strings(args.strings)

    for h, (name, _) in convert_level.read_resource_names(args.content_dir).items():
        by64.setdefault(h, name)

    convert_level.read_words(os.path.join(args.content_dir, 'scripts'), by32)
    read_flow_strings(os.path.join(args.content_dir, 'units'), by32)
    units = compiled_level.Level(data).units()

    def unit_name(index):
        if index is None or index >= len(units):
            return '?'

        u = units[index]
        return '%s at (%.1f, %.1f, %.1f)' % (by64.get(u['type'], '%016x' % u['type']), *u['pos'])

    for line in describe(flow, by32, unit_name):
        print(line)


if __name__ == '__main__':
    main()
