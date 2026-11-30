"""Reads the flow of a compiled level, of Vermintide 1 or 2.

Both games compile a level's flow the same way. What is known of it was found by comparing levels the Vermintide 2 SDK
compiled with their source: the inn mod's own level, and test levels made for it.

The flow starts with a header of 21 numbers:
  0  the number of nodes
  1  where the table of nodes is: where each node starts
  2  the number of event nodes (Level Loaded, External Event, Trigger and so on)
  3  where the table of event nodes is: for each, the 32 bit hash of its event's name and the node's index, sorted by hash
  19 the length of the flow
  20 how much memory the nodes' state takes

A node starts with a number for its type (TYPES). Its connections to other nodes are each a 32 bit number: the node's index,
and the index of the node's event times 65536. Nodes are in the order of their ids in the source.

Usage:
  compiled_flow.py <Vermintide 1 dir> <package> <level>
"""
import argparse, os, struct

import compiled_level
import vt1_bundles

HEADER_NODES = 0
HEADER_NODE_TABLE = 1
HEADER_EVENTS = 2
HEADER_EVENT_TABLE = 3

# The number of a node's type, found from levels compiled by the Vermintide 2 SDK. Several kinds of node are 0.
TYPES = {
    0: 'event',
    6: 'delay',
    10: 'level_unit',
    17: 'custom_script_node',
    19: 'once',
    20: 'relay',
    31: 'compare_node',
    35: 'trigger',
    36: 'compare_objects',
    39: 'flow_subroutine',
    44: 'sequence',
    55: 'branch',
    67: 'max',
    170: 'timer_node',
}


def target(value):
    """A connection: (the node's index, the event's index)."""
    return value & 0xffff, value >> 16


class Flow:
    def __init__(self, data):
        self.data = data
        self.head = struct.unpack_from('<21I', data, 0)

    def _u32(self, pos):
        return struct.unpack_from('<I', self.data, pos)[0]

    def node_offsets(self):
        table = self.head[HEADER_NODE_TABLE]
        return [self._u32(table + 4 * k) for k in range(self.head[HEADER_NODES])]

    def events(self):
        """(hash of the event's name, the node's index) of each event node."""
        table = self.head[HEADER_EVENT_TABLE]
        return [struct.unpack_from('<II', self.data, table + 8 * k) for k in range(self.head[HEADER_EVENTS])]

    def nodes(self):
        """(type number, the node's words) of each node. A node's words run to where the next one starts."""
        offsets = self.node_offsets()
        ends = sorted(set(offsets)) + [self.head[19]]
        out = []

        for start in offsets:
            end = min(e for e in ends if e > start)
            out.append((self._u32(start), struct.unpack_from('<%dI' % ((end - start) // 4), self.data, start)))

        return out


def level_flow(vt1_dir, package, level):
    data, _ = vt1_bundles.newest_resource(os.path.join(vt1_dir, 'bundle'), '%016x' % vt1_bundles.name_hash(package),
                                          level, 'level')
    head = struct.unpack_from('<42I', data, 0)
    return Flow(data[head[compiled_level.HEADER_FLOW]:head[compiled_level.HEADER_FLOW + 1]])


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('vt1_dir', help='Vermintide 1\'s folder (the one with the bundle folder)')
    parser.add_argument('package', help='the package of the level, as resource_packages/levels/inn')
    parser.add_argument('level', help='the level, as levels/inn/world')
    args = parser.parse_args()
    flow = level_flow(args.vt1_dir, args.package, args.level)
    events = {node: h for h, node in flow.events()}

    for k, (node_type, words) in enumerate(flow.nodes()):
        name = TYPES.get(node_type, str(node_type))
        event = ' %08x' % events[k] if k in events else ''
        print('%d %s%s: %s' % (k, name, event, ' '.join(str(w) for w in words[1:])))


if __name__ == '__main__':
    main()
