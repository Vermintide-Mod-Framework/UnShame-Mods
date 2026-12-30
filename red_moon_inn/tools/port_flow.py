"""Converts a Vermintide 1 level's flow to the level editor's flow graph of the converted Vermintide 2 level.

The editor keeps a level's flow as a graph in the level's editor_metadata (Flow: its nodes and connections), and writes
the flow the game runs (the level's flow) from the graph when the level is saved. This writes the graph and the level's
triggers into a converted world.level, which the level editor then saves. It changes nothing else in the level.

Each node of Vermintide 1's compiled flow (read by compiled_flow.py) becomes the editor node of the same kind. Script
nodes become the node of Vermintide 2 whose definition (global.script_flow_nodes, the SDK's wwise.script_flow_nodes) has
the same function. A node whose function Vermintide 2 doesn't have, and a connection to an event a unit of Vermintide 2
doesn't have, is left out, and the report says so.

Usage: port_flow.py <Vermintide 1 dir> <Content dir> <SDK dir> <vt1 strings file> <package> <vt1 level> <world.level>
"""

import argparse, math, os, re, struct, uuid
from collections import defaultdict

import compiled_flow, compiled_level, convert_level, sjson, vt1_bundles
from vt1_bundles import name_hash32

ID_NAMESPACE = convert_level.ID_NAMESPACE

# Vermintide 1's node types, as numbered in its compiled flow (flow_node_types.json and compiled_flow.py)
EVENT, DEBUG_PRINT, DELAY, LEVEL_UNIT, SCRIPT, ONCE, RELAY, RANDOMIZE, SET_UNIT_VISIBILITY, COUNTER, COMPARE, \
    PARTICLE_EFFECT, TRIGGER, COMPARE_OBJECTS, SUBROUTINE, LINK_UNIT, RANDOM_NUMERIC, SEQUENCE, STORY, MOVE_UNIT = \
    0, 1, 6, 10, 17, 19, 20, 25, 27, 30, 31, 32, 35, 36, 39, 41, 42, 44, 46, 117
# A node of Vermintide 1 that Vermintide 2's numbers don't have (Black Powder's one, whose debug prints say "random 1
# runs" to "random 4"): laid out as a randomize node, a word and then eight lists, and made one
RANDOMIZE_VT1 = 277

# Vermintide 1's flow subroutines that Vermintide 2 has as a script node for each in event, by the subroutine's in
# events: the script node's function for each. A subroutine's own flow is a resource that isn't in the level's bundle.
SUBROUTINES = {
    # The limited item spawner group (Waterfront's and Black Powder's barrels). 76bad1b9 is the hash of "Decrease Pool"
    # and 064dd089 of "Disable Pool", which becomes a deactivate, Vermintide 2's nearest. Its out event "Pool Empty"
    # (44b45e1f) is left out: neither game's system has such an event, so it came from the subroutine itself.
    ('Activate', 'Deactivate', '76bad1b9', '064dd089', 'Register'): {
        'Activate': 'flow_callback_limited_item_spawner_group_activate',
        'Deactivate': 'flow_callback_limited_item_spawner_group_deactivate',
        '76bad1b9': 'flow_callback_limited_item_spawner_group_decrease_pool_size',
        '064dd089': 'flow_callback_limited_item_spawner_group_deactivate',
        'Register': 'flow_callback_limited_item_spawner_group_register',
    },
}
# Their inputs' names in Vermintide 1, and in Vermintide 2's script nodes
SUBROUTINE_INPUTS = {'group_name': 'name', 'pool': 'pool_size'}
# Events of units that have other names in Vermintide 2: the wall torch's
UNIT_EVENT_SUBSTITUTES = {'flame_on': 'turn_on', 'flame_off': 'turn_off', 'f_on': 't_on', 'f_off': 't_off'}

# How a story's curve behaves before and after its keys, by Vermintide 1's number, as the level and the editor name it.
# Each of The Courier's curves with a 2 spans its story and ends at the value it starts with, so it loops.
STORY_BEHAVIORS = {0: ('constant', 'Constant'), 2: ('loop', 'Loop')}
# The parts of the paths of the properties that stories change, by their hash
STORY_PROPERTIES = {name_hash32(name): name for name in (
    'lights', 'omni', 'intensity', 'enabled', 'meshes', 'g_lightning_bolt_01', 'g_lightning_bolt_02',
    'g_lightning_bolt_03', 'materials', 'm_lightning_bolt', 'alpha')}

# The in events of each kind of node, by their number in Vermintide 1's connections, and its out events, by the
# order of its lists of connections
IN_EVENTS = {
    RELAY: ['In', 'Enable', 'Disable'],
    ONCE: ['In'],
    DELAY: ['In'],
    RANDOMIZE: ['In'],
    SEQUENCE: ['In'],
    LINK_UNIT: ['Link', 'Unlink'],
    MOVE_UNIT: ['In'],
    COUNTER: ['Increase', 'Decrease', 'Reset'],
    COMPARE: ['Compare'],
    COMPARE_OBJECTS: ['Compare'],
    TRIGGER: ['Enable', 'Disable'],
    SET_UNIT_VISIBILITY: ['In'],
    PARTICLE_EFFECT: ['Create', 'StopSpawning', 'Kill'],
    STORY: ['Play', 'Stop'],
    DEBUG_PRINT: ['In'],
}
# A compare node has five lists. The third fires when the two are equal: Well Watch and Waterfront compare counters
# with the number they count to there. The others are taken to be in order around it; which of the first and last is
# less and which greater was not found, and Waterfront's one node that uses them connects both to the same node.
OUT_EVENTS = {
    EVENT: ['Out'],
    RELAY: ['Out'],
    ONCE: ['Out'],
    DELAY: ['Out'],
    RANDOMIZE: ['Out%d' % n for n in range(1, 9)],
    SEQUENCE: ['Out%d' % n for n in range(1, 9)],
    LINK_UNIT: ['Linked', 'Unlinked'],
    MOVE_UNIT: ['Out'],
    COUNTER: ['Changed'],
    COMPARE: ['Less', 'LessOrEqual', 'Equal', 'GreaterOrEqual', 'Greater'],
    COMPARE_OBJECTS: ['Equal', 'Unequal'],
    TRIGGER: ['Touched', 'Untouched'],
    SET_UNIT_VISIBILITY: ['Out'],
    STORY: ['Played', 'Stopped'],
    DEBUG_PRINT: ['Out'],
}

# Story event names that Vermintide 1's strings don't have, found by hashing guessed words
STORY_EVENT_NAMES = ['beforearriving', 'bell_sound', 'explosion2', 'flash_02']

# Script nodes that are left out: Vermintide 1's golden dice and its challenges, which Vermintide 2 doesn't have
LEFT_OUT = {'flow_callback_dice_increase', 'flow_callback_increment_goal_mission_data_counter'}

# Vermintide 1's types of flow variables, and Vermintide 2's names for them
VARIABLE_TYPES = {1: 'unit', 4: 'vector3', 5: 'float', 6: 'bool', 7: 'string'}
EDITOR_TYPES = {'unit': 'Unit', 'vector3': 'Vector3', 'float': 'Float', 'bool': 'Bool', 'string': 'String',
                'instance_id': 'InstanceId'}
IN_VARIABLE_CLASSES = {'unit': 'InVariableUnit', 'vector3': 'InVariableVector3', 'float': 'InVariableFloat',
                       'bool': 'InVariableBoolean', 'string': 'InVariableString', 'instance_id': 'InVariableInstanceId'}
OUT_VARIABLE_CLASSES = {'unit': 'OutVariableUnit', 'vector3': 'OutVariableVector3', 'float': 'OutVariableFloat',
                        'bool': 'OutVariableBoolean', 'string': 'OutVariableString',
                        'instance_id': 'OutVariableInstanceId'}
# A unit flow's external inputs, by their node type
EXTERNAL_INPUTS = {'external_input_string': 'string', 'external_input_numeric': 'float',
                   'external_input_boolean': 'bool', 'external_input_unit': 'unit'}

# Space between nodes in the editor's graph
COLUMN, ROW = 420, 200


def editor_name(name):
    """A script node definition's name for an argument as the editor shows it: Existing_Source_Id and existing_source_id
    are ExistingSourceId. The editor drops an argument whose name isn't its own, with its value, when it saves."""
    return ''.join(part[:1].upper() + part[1:] for part in name.split('_'))


def source_name(name):
    """The name of an argument in the flow the game runs: AuxBusName is aux_bus_name."""
    return re.sub(r'([a-z0-9])([A-Z])', r'\1_\2', name).lower()


def node_id(level_resource, k):
    return str(uuid.uuid5(ID_NAMESPACE, 'flow %s %d' % (level_resource, k)))


def read_definitions(content_dir, sdk_dir):
    """{function: (definition, flow nodes resource, in event)} of Vermintide 2's script nodes. An inline Lua function is
    keyed by the name of its local function. A node with a function for each in event (its function_map, as Cutscene
    Logic's Activate and Deactivate) is there for each function, with the in event that calls it; the in event of other
    nodes is None."""
    out = {}

    for path, resource in ((os.path.join(content_dir, 'global.script_flow_nodes'), 'global'),
                           (os.path.join(sdk_dir, 'sdk', 'core', 'wwise', 'wwise.script_flow_nodes'), 'core/wwise/wwise')):
        for d in sjson.loads(open(path, encoding='utf8').read())['nodes']:
            function = d.get('function')

            if isinstance(function, str):
                local = re.search(r'local function (\w+)', function)
                out[local.group(1) if local else function.strip()] = (d, resource, None)

            for event, mapped in d.get('function_map', []):
                out[mapped] = (d, resource, event)

    return out


def unit_flow_events(content_dir, mod_dir, unit_type):
    """A unit type's flow: its in events, out events and external inputs ({name: type}), or None if it has no flow."""
    for root in (mod_dir, content_dir):
        path = os.path.join(root, unit_type + '.flow')

        if os.path.exists(path):
            nodes = sjson.loads(open(path, encoding='utf8').read())['nodes']
            ins = sorted({n['variable_values']['event_name'] for n in nodes if n['type'] == 'external_event'})
            outs = sorted({n['variable_values']['event'] for n in nodes if n['type'] == 'level_flow_event'})
            inputs = {n['variable_values']['name']: EXTERNAL_INPUTS[n['type']] for n in nodes if n['type'] in EXTERNAL_INPUTS}
            return ins, outs, inputs

    return None


def normal(name):
    """A name to compare names by, whatever their case, spaces or underscores."""
    return re.sub(r'[\s_]', '', name).lower()


class FlowPort:

    def __init__(self, vt1_dir, content_dir, sdk_dir, strings_path, package, vt1_level, level_path, level_resource):
        data = compiled_flow.level_data(vt1_dir, package, vt1_level)
        self.flow = compiled_flow.Flow(data)
        self.vt1 = compiled_level.Level(data)
        self.units = self.vt1.units()
        self.level_resource = level_resource
        self.content_dir = content_dir
        self.mod_dir = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(level_path))))
        self.definitions = read_definitions(content_dir, sdk_dir)
        self.report = []

        by64, self.names = convert_level.read_strings(strings_path)
        convert_level.read_words(os.path.join(content_dir, 'scripts'), self.names)
        compiled_flow.read_flow_strings(os.path.join(content_dir, 'units'), self.names)
        compiled_flow.read_flow_strings(os.path.join(self.mod_dir, 'levels'), self.names)

        for name in STORY_EVENT_NAMES:
            self.names.setdefault(name_hash32(name), name)

        self.level = sjson.loads(open(level_path, encoding='utf8').read())
        self.level_units = {u['id']: u for u in self.level['units']}

        # Which node of the editor's graph each Vermintide 1 node is
        self.ids = {k: node_id(level_resource, k) for k in range(len(self.flow.nodes))}
        self.nodes = {}
        self.connections = []
        # What each place in the flow's memory holds when a node's output is kept there: (node, its output's name, type)
        self.outputs = {}
        # The places of the outputs level units have of their own, such as a boat's number of barrels: (node, its name)
        self.unit_outputs = {}
        # Vermintide 1 nodes left out, and the in and out events of each node, by Vermintide 1's numbers
        self.left_out = set()
        self.in_events = {}
        self.out_events = {}
        # Sound emitters that the flow turns on, whose own events are to be cleared
        self.emitters = set()
        # Numbers of the node table that are an earlier number's node: {later: earlier}
        self.alias = {}

    def name(self, h):
        return self.names.get(h, '%08x' % h)

    def story_event_name(self, h):
        """A story event's name. An unknown one is "event_" and its hash, so the editor shows it as an event."""
        return self.names.get(h, 'event_%08x' % h)

    def level_unit(self, unit_index):
        """The converted level's unit for a Vermintide 1 unit, or the unit of the same type in the same place, which
        the converter kept of copies in one place."""
        u = self.units[unit_index]
        found = self.level_units.get(str(uuid.uuid5(ID_NAMESPACE, '%016x' % u['id'])))

        if found:
            return found

        for other in self.units:
            if other['type'] == u['type'] and all(abs(a - b) < 0.01 for a, b in zip(other['pos'], u['pos'])):
                found = self.level_units.get(str(uuid.uuid5(ID_NAMESPACE, '%016x' % other['id'])))

                if found:
                    return found

        return None

    def lists(self, k, first, count):
        """count lists of connections that follow a node's words from word first: a number and the connections, each.
        Each connection is (node, in event)."""
        w = self.flow.words(k)
        out, n = [], first

        for _ in range(count):
            if n >= len(w):
                out.append([])
                continue

            out.append([compiled_flow.target(t) for t in w[n + 1:n + 1 + w[n]]])
            n += 1 + w[n]

        return out

    def value(self, variable_type, pos):
        """The value Vermintide 1 sets an input to, or None."""
        if pos == 0xffffffff:
            return None
        if variable_type == 'string':
            return self.flow.memory_string(pos)
        if variable_type == 'float':
            return round(struct.unpack_from('<f', self.flow.memory, pos)[0], 6)
        if variable_type == 'bool':
            return struct.unpack_from('<I', self.flow.memory, pos)[0] != 0
        if variable_type == 'vector3':
            return [round(x, 6) for x in struct.unpack_from('<3f', self.flow.memory, pos)]
        return None

    def connect_variable(self, k, item, variable_type, pos):
        """Connects an input of node k to the output that Vermintide 1 keeps at pos in memory, if there is one."""
        source = self.outputs.get(pos)

        if source is None:
            if pos in self.unit_outputs:
                self.report.append('Node %d: its %s is output %s of the unit of node %d. Not connected: do it by hand.' % (
                    k, item, self.unit_outputs[pos][1], self.unit_outputs[pos][0]))

            return False

        from_k, from_item, _ = source
        self.connections.append({
            'Class': 'Stingray.Flow.VariableConnection',
            'FromItem': from_item,
            'FromNode': self.ids[from_k],
            'Id': str(uuid.uuid5(ID_NAMESPACE, 'variable %s %d %s' % (self.level_resource, k, item))),
            'ToItem': item,
            'ToNode': self.ids[k],
            'Type': EDITOR_TYPES[variable_type],
        })
        return True

    # Each kind of node

    def script_definition(self, function):
        """Vermintide 2's definition for a Vermintide 1 script node's function, keyed as read_definitions keys them, or
        None for a function Vermintide 2 doesn't have or that is left out."""
        local = re.search(r'local function (\w+)', function)
        key = local.group(1) if local else function

        if key in LEFT_OUT:
            return None

        return self.definitions.get(key)

    def read_outputs(self):
        """Finds where each node keeps its outputs, before the nodes are made, so that inputs can be connected to them."""
        for k, (start, _) in enumerate(self.flow.nodes):
            if k in self.alias:
                continue

            node_type = self.flow._u32(start)
            w = self.flow.words(k)

            if node_type == LEVEL_UNIT:
                self.outputs[w[2]] = (k, 'Unit', 'unit')

                for n in range(w[9]):
                    name_h, at, _ = struct.unpack_from('<3I', self.flow.data, w[10] + 12 * n)
                    self.unit_outputs[at] = (k, self.name(name_h))
            elif node_type == STORY:
                # The id of the story the node plays, which the networked story nodes are given
                self.outputs[w[8]] = (k, 'StoryId', 'instance_id')
            elif node_type == COUNTER:
                self.outputs[w[4]] = (k, 'Value', 'float')
            elif node_type == RANDOM_NUMERIC:
                self.outputs[w[4]] = (k, 'Value', 'float')
            elif node_type == TRIGGER:
                # The unit that touched the trigger, as a dialogue's source: at the start of the trigger's memory
                self.outputs[w[2]] = (k, 'TouchingUnit', 'unit')
            elif node_type == SCRIPT:
                function, _, outs, _ = self.flow.script_node(k)
                found = self.script_definition(function)

                if found:
                    returns = {vt1_bundles.name_hash32(source_name(n)): (n, t) for n, t in found[0].get('returns', {}).items()}

                    for t, pos, h in outs:
                        if h in returns:
                            n, rt = returns[h]
                            self.outputs[pos] = (k, editor_name(n), rt)

    def make(self, k):
        start, _ = self.flow.nodes[k]
        node_type = self.flow._u32(start)
        w = self.flow.words(k)
        node = {'Id': self.ids[k], 'Width': 160}

        if node_type == EVENT:
            # The table of events can name the node by another of its numbers
            numbers = [k] + [alias for alias, original in self.alias.items() if original == k]
            event = self.name(next((self.flow.events[n] for n in numbers if n in self.flow.events), 0))

            if event == 'level_loaded':
                node['Class'] = 'Stingray.Flow.LevelLoaded'
            else:
                node['Class'] = 'Stingray.Flow.ExternalEvent'
                node['EventName'] = {'Value': event}

            node['Out'] = {}
            self.out_events[k] = (OUT_EVENTS[EVENT], self.lists(k, 3, 1))
        elif node_type == RELAY:
            node.update({'Class': 'Stingray.Flow.Relay', 'Disable': {}, 'Enable': {}, 'Enabled': {}, 'In': {}, 'Out': {},
                         'StartEnabled': {'Value': self.value('bool', w[2]) is not False}, 'Toggle': {}})
            self.out_events[k] = (OUT_EVENTS[RELAY], self.lists(k, 3, 1))
        elif node_type == ONCE:
            node.update({'Class': 'Stingray.Flow.Once', 'In': {}, 'Out': {}})
            self.out_events[k] = (OUT_EVENTS[ONCE], self.lists(k, 3, 1))
        elif node_type == DELAY:
            node.update({'Class': 'Stingray.Flow.Delay', 'In': {}, 'Out': {}})
            # A time from another node's output (as a random number's) or a value
            node['Time'] = {} if self.connect_variable(k, 'Time', 'float', w[2]) else {'Value': self.value('float', w[2])}
            self.out_events[k] = (OUT_EVENTS[DELAY], self.lists(k, 3, 1))
        elif node_type in (RANDOMIZE, RANDOMIZE_VT1):
            node_type = RANDOMIZE
            node.update({'Class': 'Stingray.Flow.Randomize', 'In': {}})
            node.update({o: {} for o in OUT_EVENTS[RANDOMIZE]})
            self.out_events[k] = (OUT_EVENTS[RANDOMIZE], self.lists(k, 3, 8))
        elif node_type == SEQUENCE:
            # Fires its outs in their order. Its lists start a word earlier than a randomize node's.
            node.update({'Class': 'Stingray.Flow.Sequence', 'In': {}})
            node.update({o: {} for o in OUT_EVENTS[SEQUENCE]})
            self.out_events[k] = (OUT_EVENTS[SEQUENCE], self.lists(k, 2, 8))
        elif node_type == RANDOM_NUMERIC:
            # A number between its min and max, which the node that reads it gets: words min, max, the number
            node.update({'Class': 'Stingray.Flow.RandomNumeric', 'Max': {'Value': self.value('float', w[3])},
                         'Min': {'Value': self.value('float', w[2])}, 'Value': {}})
            self.in_events[k] = []
            self.out_events[k] = ([], [])
            return node
        elif node_type == LINK_UNIT:
            # Words: the child unit, the child's node, the parent unit and the parent's node, then the outs' lists
            node.update({'Class': 'Stingray.Flow.LinkUnit', 'Link': {}, 'Linked': {}, 'Parent': {'UseMyUnit': False},
                         'ParentNode': {}, 'Unlink': {}, 'Unlinked': {}})
            self.connect_variable(k, 'Child', 'unit', w[2])
            self.connect_variable(k, 'Parent', 'unit', w[4])
            self.out_events[k] = (OUT_EVENTS[LINK_UNIT], self.lists(k, 6, 2))
        elif node_type == MOVE_UNIT:
            # Words: the unit, then (as far as Waterfront's one node shows) the move, then the out's list. The editor
            # writes a vector as text.
            delta = self.value('vector3', w[4])
            node.update({'Class': 'Stingray.Flow.MoveUnit', 'In': {}, 'Object': {}, 'Out': {}, 'Teleport': {},
                         'Unit': {'UseMyUnit': False}, 'Velocity': {},
                         'DeltaPosition': {'Value': ' '.join('%g' % x for x in delta)} if delta else {}})
            self.connect_variable(k, 'Unit', 'unit', w[2])
            self.out_events[k] = (OUT_EVENTS[MOVE_UNIT], self.lists(k, 7, 1))
        elif node_type == COUNTER:
            node.update({'Changed': {}, 'Class': 'Stingray.Flow.Counter', 'Decrease': {}, 'Increase': {},
                         'Increment': {'Value': self.value('float', w[3])}, 'Reset': {},
                         'StartValue': {'Value': self.value('float', w[2])}, 'Value': {}})
            self.out_events[k] = (OUT_EVENTS[COUNTER], self.lists(k, 5, 1))
        elif node_type == COMPARE:
            node.update({'Class': 'Stingray.Flow.CompareNode', 'Compare': {}, 'Equal': {}, 'Greater': {},
                         'GreaterOrEqual': {}, 'Less': {}, 'LessOrEqual': {}})

            for item, pos in (('A', w[2]), ('B', w[3])):
                node[item] = {} if self.connect_variable(k, item, 'float', pos) else {'Value': self.value('float', pos)}

            self.out_events[k] = (OUT_EVENTS[COMPARE], self.lists(k, 4, 5))
        elif node_type == COMPARE_OBJECTS:
            return self.make_compare_objects(k, node)
        elif node_type == TRIGGER:
            node.update({'Class': 'Stingray.Flow.Trigger', 'Disable': {}, 'Enable': {},
                         'Shape': {'Id': self.trigger_id(k)}, 'Touched': {}, 'TouchingActor': {}, 'TouchingUnit': {},
                         'Untouched': {}})
            self.out_events[k] = (OUT_EVENTS[TRIGGER], self.lists(k, 3, 2))
        elif node_type == SET_UNIT_VISIBILITY:
            node.update({'Class': 'Stingray.Flow.SetUnitVisibility', 'Group': {}, 'In': {}, 'Out': {},
                         'Unit': {'UseMyUnit': False}, 'Visible': {'Value': self.value('bool', w[4]) is True}, 'Width': 180})
            self.connect_variable(k, 'Unit', 'unit', w[2])
            self.out_events[k] = (OUT_EVENTS[SET_UNIT_VISIBILITY], self.lists(k, 5, 1))
        elif node_type == PARTICLE_EFFECT:
            effect_id = str(uuid.uuid5(ID_NAMESPACE, 'particle %d' % w[2]))

            # The editor saves a node whose effect isn't in the level with no effect, and the level doesn't compile
            if effect_id not in {p['id'] for p in self.level['particle_effects']}:
                self.report.append('Node %d: its particle effect (Vermintide 1 effect %d) is not in the level. Left out.' % (
                    k, w[2]))
                return None

            node.update({'Class': 'Stingray.Flow.LevelParticleEffect', 'Create': {}, 'EffectId': {}, 'Kill': {},
                         'ParticleEffect': {'Id': effect_id}, 'StopSpawning': {}})
            self.out_events[k] = ([], [])
        elif node_type == STORY:
            # Word 9 is the number of the node's named out events, and word 10 is where their names are in the flow's
            # memory. They are the story's events, and can also be "played" and "stopped". The node's lists of
            # connections are Played, Stopped, then one for each named out event.
            named = [self.story_event_name(struct.unpack_from('<I', self.flow.memory, w[10] + 4 * n)[0])
                     for n in range(w[9])]
            outs = [{'played': 'Played', 'stopped': 'Stopped'}.get(name, name) for name in named]
            node.update({'Class': 'Stingray.Flow.LevelStory', 'LoopEnd': {}, 'LoopMode': {}, 'LoopStart': {},
                         'OutEvents': [name for name in outs if name not in ('Played', 'Stopped')], 'Play': {},
                         'Played': {}, 'Speed': {}, 'Stop': {}, 'Stopped': {},
                         'Story': {'Id': str(uuid.uuid5(ID_NAMESPACE, 'story %s %d' % (self.level_resource, w[2])))},
                         'StoryId': {}, 'Time': {}, 'Width': 240})
            self.out_events[k] = (OUT_EVENTS[STORY] + outs, self.lists(k, 11, 2 + len(outs)))
        elif node_type == DEBUG_PRINT:
            node.update({'Class': 'Stingray.Flow.DebugPrint', 'In': {}, 'Label': {}, 'Out': {},
                         'Text': {'Value': self.value('string', w[3]) or ''}})
            self.out_events[k] = (OUT_EVENTS[DEBUG_PRINT], self.lists(k, 4, 1))
        elif node_type == SUBROUTINE:
            return self.make_subroutine(k)
        elif node_type == LEVEL_UNIT:
            return self.make_level_unit(k, node)
        elif node_type == SCRIPT:
            return self.make_script(k, node)
        else:
            self.report.append('Node %d: Vermintide 1 node type %d is not converted.' % (k, node_type))
            return None

        self.in_events[k] = IN_EVENTS.get(node_type, ['In'])
        return node

    def make_subroutine(self, k):
        """A flow subroutine of SUBROUTINES, as a script node for each in event that something sends it. The record:
        its resource (64 bit hash), and then pairs of a count and where a table is: its in events' names, its out
        events' names and its inputs (name, where its value is, size). The out events' lists follow."""
        w = self.flow.words(k)
        start = self.flow.nodes[k][0]

        def table(n, size):
            count, at = w[n], w[n + 1]
            return [w[(at - start) // 4 + size * i:(at - start) // 4 + size * (i + 1)] for i in range(count)]

        ins = tuple(self.name(x[0]) for x in table(8, 1))
        functions = SUBROUTINES.get(ins)

        if functions is None:
            self.report.append('Node %d: Vermintide 1 flow subroutine %08x%08x (in events %s) is not converted.' % (
                k, w[3], w[2], ', '.join(ins)))
            return None

        values = {}

        for name_h, at, _ in table(12, 3):
            name = SUBROUTINE_INPUTS.get(self.name(name_h))

            if name:
                values[name] = at

        self.in_events[k] = []
        nodes = []

        for event in ins:
            function = functions.get(event)

            if function is None:
                self.in_events[k].append(None)
                continue

            node_id = str(uuid.uuid5(ID_NAMESPACE, 'flow %s %d %s' % (self.level_resource, k, event)))
            given = {name: self.value(arg_type, values.get(source_name(name), 0xffffffff))
                     for name, arg_type in self.definitions[function][0].get('args', {}).items()}
            nodes.append(self.simple_script_node(node_id, function, given))
            self.in_events[k].append((node_id, 'In'))

        # The out events' lists follow the 16 words above
        for name, targets in zip((self.name(x[0]) for x in table(10, 1)), self.lists(k, 16, w[10])):
            if targets:
                self.report.append('Node %d: the subroutine\'s out event %s sends %s. Not connected: do it by hand.' % (
                    k, name, ', '.join('node %d (in %d)' % t for t in targets)))

        self.out_events[k] = ([], [])
        return nodes

    def simple_script_node(self, node_id, function, values):
        """A script node with an In and an Out, of Vermintide 2's definition for function, with values ({argument name
        as the definition has it: value}) for some of its arguments."""
        definition, resource, _ = self.definitions[function]
        arguments, returns = [], []

        for name, arg_type in definition.get('args', {}).items():
            variable = {'Class': 'Stingray.Flow.' + IN_VARIABLE_CLASSES.get(arg_type, 'InVariableString')}

            if arg_type == 'unit':
                variable['UseMyUnit'] = False
            elif values.get(name) is not None and arg_type != 'vector3':
                variable['Value'] = values[name]

            arguments.append({'Name': editor_name(name), 'Type': arg_type, 'Variable': variable})

        for name, return_type in definition.get('returns', {}).items():
            returns.append({'Name': editor_name(name), 'Type': return_type,
                            'Variable': {'Class': 'Stingray.Flow.' + OUT_VARIABLE_CLASSES.get(return_type, 'OutVariableFloat')}})

        return {'Arguments': arguments, 'Class': 'Stingray.Flow.CustomScriptNode',
                'CustomCategory': definition.get('category', ''), 'EnumArguments': [], 'FlowNodesResource': resource,
                'FlowNodesResourceKey': 'flow_nodes_resource', 'Id': node_id, 'InEvents': ['In'], 'IsQuery': False,
                'Name': definition['name'], 'OutEvents': ['Out'], 'Resources': [], 'ReturnValues': returns, 'Width': 240}

    def make_emitter(self, k, node, unit):
        """A sound emitter that the flow turns on: Vermintide 1's sound source unit, which became Vermintide 2's
        wwise_source, whose event plays from when it spawns. Its enable becomes a Wwise Trigger Event of its event at it;
        its disable is left out. Its own event is to be cleared (EMITTERS in the report)."""
        w = self.flow.words(k)
        vt1_ins = [self.name(self.flow._u32(w[4] + 4 * n)) for n in range(w[3])]
        event = unit['data']['Wwise.event_name']
        trigger_id = str(uuid.uuid5(ID_NAMESPACE, 'flow %s %d enable' % (self.level_resource, k)))
        trigger = self.simple_script_node(trigger_id, 'WwiseFlowCallbacks.wwise_trigger_event', {'name': event})
        self.connections.append({
            'Class': 'Stingray.Flow.VariableConnection', 'FromItem': 'Unit', 'FromNode': self.ids[k],
            'Id': str(uuid.uuid5(ID_NAMESPACE, 'variable %s %d emitter' % (self.level_resource, k))),
            'ToItem': 'Unit', 'ToNode': trigger_id, 'Type': 'Unit'})
        self.in_events[k] = [(trigger_id, 'In') if e == 'enable' else None for e in vt1_ins]
        self.out_events[k] = ([], [])
        self.emitters.add(unit['name'])
        node.update({'Class': 'Stingray.Flow.LevelUnit', 'InEvents': [], 'InVariableNames': [], 'InVariables': [],
                     'OutEvents': [], 'OutVariableNames': [], 'OutVariables': [], 'SetUnit': {'Id': unit['id']},
                     'Type': unit['type'], 'Unit': {}, 'Width': 220})
        return [node, trigger]

    def make_compare_objects(self, k, node):
        """A compare of a string the level sets with the dialogue that ended, which the game gives the flow before the
        event dialogue_ended. Words: the type and place of a and of b, and then two lists."""
        w = self.flow.words(k)
        strings = [self.value('string', pos) if t == 7 and pos not in self.outputs else None for t, pos in (w[2:4], w[4:6])]

        if None in strings or sum(1 for s in strings if s) != 1:
            self.report.append('Node %d: a compare of %s is not converted.' % (k, strings))
            return None

        string_id, dialogue_id = (str(uuid.uuid5(ID_NAMESPACE, 'compared %s %d %s' % (self.level_resource, k, name)))
                                  for name in ('string', 'dialogue'))
        node.update({'A': {}, 'B': {}, 'Class': 'Stingray.Flow.CompareObjects', 'Compare': {}, 'Equal': {}, 'Unequal': {}})

        for item, from_id, from_item in (('A', string_id, 'Value'), ('B', dialogue_id, 'String')):
            self.connections.append({
                'Class': 'Stingray.Flow.VariableConnection', 'FromItem': from_item, 'FromNode': from_id,
                'Id': str(uuid.uuid5(ID_NAMESPACE, 'variable %s %d %s' % (self.level_resource, k, item))),
                'ToItem': item, 'ToNode': self.ids[k], 'Type': 'String'})

        self.out_events[k] = (OUT_EVENTS[COMPARE_OBJECTS], self.lists(k, 6, 2))
        return [node,
                {'Class': 'Stingray.Flow.StringData', 'Id': string_id,
                 'Set': {'Value': strings[0] or strings[1]}, 'Value': {}, 'Width': 220},
                {'Class': 'Stingray.Flow.ExternalInputString', 'Id': dialogue_id, 'Name': {'Value': 'dialogue_identifier'},
                 'String': {}, 'Width': 200}]

    def make_level_unit(self, k, node):
        w = self.flow.words(k)
        unit_index = self.flow.unit_nodes.get(k)

        # The level's unit can name the node by another of its numbers
        for alias, original in self.alias.items():
            if unit_index is None and original == k:
                unit_index = self.flow.unit_nodes.get(alias)
        unit = self.level_unit(unit_index) if unit_index is not None else None

        if unit is None:
            self.report.append('Node %d: its unit (Vermintide 1 unit %s) is not in the level. Left out.' % (k, unit_index))
            return None

        if unit['type'] == 'core/units/wwise_source' and (unit.get('data') or {}).get('Wwise.event_name'):
            return self.make_emitter(k, node, unit)

        events = unit_flow_events(self.content_dir, self.mod_dir, unit['type'])
        ins, outs, inputs = events or ([], [], {})
        vt1_ins = [self.name(self.flow._u32(w[4] + 4 * n)) for n in range(w[3])]
        vt1_outs = [self.name(self.flow._u32(w[6] + 4 * n)) for n in range(w[5])]

        # Vermintide 1's events by their number, as Vermintide 2's unit has them (None: it doesn't)
        def unit_event(event, events):
            return next((e for e in (event, UNIT_EVENT_SUBSTITUTES.get(event)) if e in events), None)

        self.in_events[k] = [unit_event(e, ins) for e in vt1_ins]
        self.out_events[k] = ([unit_event(e, outs) for e in vt1_outs], self.lists(k, 11, len(vt1_outs)))

        # The unit's inputs that the level sets. Vermintide 1 keeps an input's name as a hash of the name in lower case
        # without spaces ("waitformanualcreate" for "wait for manual create"), which the strings may not have.
        input_hashes = {name_hash32(form): name for name in inputs for form in (name, name.lower(), normal(name))}
        values = {}

        for n in range(w[7]):
            name_h, at, size = struct.unpack_from('<3I', self.flow.data, w[8] + 12 * n)
            values[normal(input_hashes.get(name_h) or self.name(name_h))] = (at, size)

        in_names, in_variables = [], []

        for name, variable_type in sorted(inputs.items()):
            variable = {'Class': 'Stingray.Flow.' + IN_VARIABLE_CLASSES[variable_type]}
            set_value = values.get(normal(name))

            if set_value:
                value = self.value(variable_type, set_value[0])

                if value is not None:
                    variable['Value'] = value

            in_names.append(name)
            in_variables.append(variable)

        node.update({'Class': 'Stingray.Flow.LevelUnit', 'InEvents': ins, 'InVariableNames': in_names,
                     'InVariables': in_variables, 'OutEvents': outs, 'OutVariableNames': [], 'OutVariables': [],
                     'SetUnit': {'Id': unit['id']}, 'Type': unit['type'], 'Unit': {}, 'Width': 220})
        return node

    def make_script(self, k, node):
        function, ins, outs, lists = self.flow.script_node(k)
        found = self.script_definition(function)
        label = re.search(r'local function (\w+)', function)
        label = label.group(1) if label else function

        if found is None:
            why = 'is left out (LEFT_OUT)' if label in LEFT_OUT else 'is not in Vermintide 2'
            self.report.append('Node %d: %s %s. Left out.' % (k, label, why))
            return None

        definition, resource, in_event = found
        args = definition.get('args', {})

        # A Wwise state group Vermintide 2 doesn't have (as Well Watch's level_mix_courtyard) makes Wwise log an error
        # each time it is set, and does nothing
        if function == 'WwiseFlowCallbacks.wwise_set_state':
            group = next((self.value('string', pos) for t, pos, n in ins if n == 'group'), None)

            if group not in self.state_groups():
                self.report.append('Node %d: Wwise state group %s is not in Vermintide 2. Left out.' % (k, group))
                return None

        # An object set with nothing in it (as Well Watch's leave) is left out of the level when the editor saves it,
        # and the game stops on turning on a set it doesn't have
        if function == 'flow_callback_set_flow_object_set_enabled':
            name = next((self.value('string', pos) for t, pos, n in ins if n == 'set'), None)
            members = self.level['editor_metadata'].get('LevelObjectSets', {}).get('ObjectIdsBySetName', {})

            if not members.get('flow_%s' % name):
                self.report.append('Node %d: object set flow_%s has nothing in it. Left out.' % (k, name))
                return None
        given = {name: (VARIABLE_TYPES.get(variable_type), pos) for variable_type, pos, name in ins}
        arguments, enums = [], []

        for name, arg_type in args.items():
            item = editor_name(name)
            variable_type, pos = given.get(source_name(name), (None, 0xffffffff))

            if variable_type and not isinstance(arg_type, list) and variable_type != arg_type:
                self.report.append('Node %d (%s): %s is a %s in Vermintide 1 and a %s in Vermintide 2. Not set.' % (
                    k, definition['name'], item, variable_type, arg_type))
                pos = 0xffffffff

            if isinstance(arg_type, list):
                variable = {'Class': 'Stingray.Flow.CustomScriptNode+InCustomScriptNodeEnum', 'Enums': list(arg_type)}
                value = self.value('string', pos)
                variable['Value'] = value if value in arg_type else arg_type[0]
                enums.append({'Enums': list(arg_type), 'Name': item, 'Type': 'enum', 'Variable': variable})
                continue

            variable = {'Class': 'Stingray.Flow.' + IN_VARIABLE_CLASSES.get(arg_type, 'InVariableString')}

            if arg_type == 'unit':
                variable['UseMyUnit'] = False

            if not self.connect_variable(k, item, arg_type, pos):
                value = self.value(arg_type, pos)

                # The editor can't read a vector given as a list, which is how its other values are written ("Container
                # type System.String has no default constructor"); a vector that isn't zero is listed instead
                if arg_type == 'vector3':
                    if value and any(value):
                        self.report.append('Node %d (%s): %s is %s in Vermintide 1. Not set.' % (
                            k, definition['name'], item, value))
                elif value is not None:
                    variable['Value'] = value

            arguments.append({'Name': item, 'Type': arg_type, 'Variable': variable})

        returns, event_returns = [], []

        for name, return_type in definition.get('returns', {}).items():
            if return_type == 'event':
                event_returns.append(name)
            else:
                returns.append({'Name': editor_name(name), 'Type': return_type,
                                'Variable': {'Class': 'Stingray.Flow.' + OUT_VARIABLE_CLASSES.get(return_type, 'OutVariableFloat')}})

        query = definition.get('query', False)
        out_names = [] if query else ['Out']

        # A node whose out events are its returns (Is Server: yes and no) fires Vermintide 1's one list of connections
        # when it is "yes"
        if event_returns:
            out_names = sorted(event_returns)
            self.out_events[k] = (['yes' if 'yes' in event_returns else out_names[0]], lists[:1])
        else:
            self.out_events[k] = (out_names, lists[:1])

        # A node with a function for each in event has them in the same order in both games
        in_events = [e for e, _ in definition['function_map']] if in_event else [] if query else ['In']
        self.in_events[k] = in_events
        node.update({'Arguments': arguments, 'Class': 'Stingray.Flow.CustomScriptNode',
                     'CustomCategory': definition.get('category', ''), 'EnumArguments': enums,
                     'FlowNodesResource': resource, 'FlowNodesResourceKey': 'flow_nodes_resource',
                     'InEvents': in_events, 'IsQuery': query, 'Name': definition['name'],
                     'OutEvents': out_names, 'Resources': [], 'ReturnValues': returns, 'Width': 240})
        return node

    def state_groups(self):
        """The Wwise state groups Vermintide 2 has, from its Wwise project's metadata in the Content."""
        if not hasattr(self, '_state_groups'):
            text = open(os.path.join(self.content_dir, 'wwise', 'project.wwise_metadata'), encoding='utf8').read()
            self._state_groups = set(sjson.loads(text)['state_groups'])

        return self._state_groups

    def trigger_id(self, k):
        # A trigger can be in the flow twice, as two nodes with one place, and its record can name the second
        k = self.flow.nodes.index(self.flow.nodes[k])
        return str(uuid.uuid5(ID_NAMESPACE, 'trigger %s %d' % (self.level_resource, k)))

    def triggers(self):
        """The level's triggers: a box each, at a pose, with the node of the flow that uses it. The record is a matrix
        (rows are the axes and then the position), the box's half size, the node, and its actor and shape templates
        (32 bit hashes)."""
        count, pos = self.vt1.head[compiled_level.HEADER_TRIGGERS], self.vt1.head[compiled_level.HEADER_TRIGGERS + 1]
        templates = {vt1_bundles.name_hash32(n): n for n in ('static', 'player_and_husk_trigger', 'local_player_trigger',
                                                              'local_player_camera_trigger', 'player_trigger')}
        out = []

        for n in range(count):
            record = pos + 88 * n
            matrix = struct.unpack_from('<16f', self.vt1.data, record)
            radius = list(struct.unpack_from('<3f', self.vt1.data, record + 64))
            k, actor, shape = struct.unpack_from('<3I', self.vt1.data, record + 76)
            position, rotation, _ = convert_level.matrix_pose([matrix[0:4], matrix[4:8], matrix[8:12], matrix[12:16]])
            out.append({
                'actor_template': templates.get(actor, 'static'),
                'id': self.trigger_id(k),
                'pos': [round(x, 6) for x in position],
                'radius': [round(x, 6) for x in radius],
                'rot': [round(x, 6) for x in rotation],
                'scl': [1, 1, 1],
                'shape_template': templates.get(shape, 'player_and_husk_trigger'),
            })

        return out

    def stories(self):
        """The level's stories that the flow plays, as the level's stories and the editor's, and the others' names.

        Found by compiling a level with stories of known keys with the Vermintide 2 SDK, which lays them out as
        Vermintide 1 does but for a longer story header. The section is the number of stories and each one's name (32
        bit hash) and place, from after that table. A story is a header (6 numbers in Vermintide 1: a 4, the number of
        curves, the number of events, where the events are from the story's start, the start and the end) and its
        curves, then their keys. A curve is 11 numbers (the first its type, the second its level unit) and 6 (2, the
        number of keys, its kind: 3 for cubic, how it behaves before and after its keys: STORY_BEHAVIORS, and where its
        keys start, in floats). A curve of type 0 moves its unit: its fourth number is position x, y, z, scale x, y, z,
        rotation x, y, z. One of type 1 changes a property of its unit: its third number is the hash of the unit's name
        and those after it are the hashes of the property's path, as STORY_PROPERTIES has them. A key is its time, value and
        two tangents; a stepped key's first tangent is the largest float. An event is its name (32 bit hash), a 0, the
        number of times it fires and those times."""
        played = {self.flow.words(k)[2] for k, (start, _) in enumerate(self.flow.nodes) if self.flow._u32(start) == STORY}
        base = self.vt1.head[compiled_level.HEADER_STORIES]
        data = self.vt1.data
        count = struct.unpack_from('<I', data, base)[0]
        first = base + 4 + 8 * count
        sources, editors = [], []

        for n in range(count):
            name_h, offset = struct.unpack_from('<II', data, base + 4 + 8 * n)
            name = self.names.get(name_h, 'story_vt1_%d' % n)

            if n not in played:
                self.report.append('Story %d (%s): the flow doesn\'t play it. Left out.' % (n, name))
                continue

            start = first + offset
            _, curve_count, event_count, events_at, story_start, story_end = struct.unpack_from('<4I2f', data, start)
            pos, curves = start + 24, []

            for _ in range(curve_count):
                about = struct.unpack_from('<11I', data, pos)
                _, key_count, kind, left, right, key_at = struct.unpack_from('<6I', data, pos + 44)
                curves.append((about, key_count, kind, left, right, key_at))
                pos += 68

            keys_at = pos
            story_id = str(uuid.uuid5(ID_NAMESPACE, 'story %s %d' % (self.level_resource, n)))
            source = {'animations': [], 'curves': [], 'end': round(story_end, 6), 'events': [], 'id': story_id,
                      'name': name, 'start': round(story_start, 6), 'unit_ids': []}
            editor = {'Curves': [], 'End': source['end'], 'Id': story_id, 'Keys': [], 'Name': name,
                      'OnionSkinning': {'Color': {'A': 25, 'B': 255, 'G': 255, 'R': 0}, 'Enabled': False, 'SkinStep': 4,
                                        'SkinsAfter': 10, 'SkinsBefore': 10},
                      'Start': source['start'],
                      'StorySettings': {'CameraPreviewTrack': '00000000-0000-0000-0000-000000000000', 'LoopMode': 'None'},
                      'Tracks': []}
            tracks = {}

            for c, (about, key_count, kind, left, right, key_at) in enumerate(curves):
                curve_type, unit_index, _, channel = about[:4]
                unit = self.level_unit(unit_index)
                path = [STORY_PROPERTIES.get(h) for h in about[3:] if h] if curve_type == 1 else None
                known = None not in path if path else curve_type == 0 and channel <= 8

                if unit is None or not known or kind != 3 or left not in STORY_BEHAVIORS or right not in STORY_BEHAVIORS:
                    self.report.append('Story %d (%s), curve %d: not converted (unit %d, type %d, channel %s, kind %d, %d, '
                                       '%d).' % (n, name, c, unit_index, curve_type,
                                                 ' '.join('%x' % h for h in about[3:] if h) or '0', kind, left, right))
                    continue

                if unit['id'] not in tracks:
                    tracks[unit['id']] = str(uuid.uuid5(ID_NAMESPACE, 'track %s %d %s' % (self.level_resource, n, unit['id'])))
                    source['unit_ids'].append({'unit_id': unit['id']})
                    editor['Tracks'].append({'Id': tracks[unit['id']], 'Name': unit['name'],
                                             'Unit': {'Id': unit['id'], 'Index': 0}})

                curve_id = str(uuid.uuid5(ID_NAMESPACE, 'curve %s %d %d' % (self.level_resource, n, c)))
                times, values, steps = [], [], []

                for k in range(key_count):
                    time, value, tangent_in, tangent_out = struct.unpack_from('<4f', data, keys_at + 4 * key_at + 16 * k)
                    step = tangent_in > 3e38
                    tangent_in = 0 if step else tangent_in
                    times.append(round(time, 6))
                    values += [round(value, 6), round(tangent_in, 6), round(tangent_out, 6)]
                    steps.append(step)
                    editor['Keys'].append({'AnimationId': '', 'BlendSet': '', 'CurveId': curve_id, 'Duration': 0,
                                           'Id': str(uuid.uuid5(ID_NAMESPACE, 'key %s %d %d %d' % (self.level_resource, n, c, k))),
                                           'KeyType': 'Spline', 'Step': step, 'Time': round(time, 6),
                                           'Value0': round(value, 6), 'Value1': round(tangent_in, 6),
                                           'Value2': round(tangent_out, 6), 'Value3': 0})

                (left, editor_left), (right, editor_right) = STORY_BEHAVIORS[left], STORY_BEHAVIORS[right]
                source_curve = {'curve_type': 'cubic', 'left_behavior': left, 'right_behavior': right, 'step': steps,
                                'times': times, 'unit_id': unit['id'], 'values': values}
                editor_curve = {'Id': curve_id, 'LeftBehavior': editor_left, 'RightBehavior': editor_right,
                                'TrackId': tracks[unit['id']]}

                if path:
                    path = [unit['name']] + path
                    source_curve.update({'property_path': path, 'type': 'unit_property'})
                    editor_curve.update({'PropertyPath': path, 'Type': 'UnitPropertyCurveModel'})
                else:
                    parameter = ('position', 'scale', 'rotation')[channel // 3]
                    component = 'xyz'[channel % 3]
                    source_curve.update({'component': component, 'node': '', 'parameter': parameter, 'type': 'unit_node'})
                    editor_curve.update({'Component': component, 'Node': '', 'Parameter': parameter,
                                         'Type': 'UnitNodeCurveModel'})

                source['curves'].append(source_curve)
                editor['Curves'].append(editor_curve)

            # Each event is a track of its own, with a key at each time it fires. The story node has an out event of
            # the same name.
            pos = start + events_at

            for e in range(event_count):
                event_h, _, time_count = struct.unpack_from('<3I', data, pos)
                times = [round(t, 6) for t in struct.unpack_from('<%df' % time_count, data, pos + 12)]
                pos += 12 + 4 * time_count
                event = self.story_event_name(event_h)
                track_id = str(uuid.uuid5(ID_NAMESPACE, 'event track %s %d %s' % (self.level_resource, n, event)))
                source['events'].append({'name': event, 'times': times, 'track_id': track_id})
                editor['Tracks'].append({'EventName': event, 'Id': track_id, 'Name': event})

                for t, time in enumerate(times):
                    editor['Keys'].append({'AnimationId': '', 'BlendSet': '', 'Duration': 0,
                                           'Id': str(uuid.uuid5(ID_NAMESPACE, 'event key %s %d %s %d' % (
                                               self.level_resource, n, event, t))),
                                           'KeyType': 'NoCurve', 'Step': False, 'Time': time, 'TrackId': track_id,
                                           'Value0': 0, 'Value1': 0, 'Value2': 0, 'Value3': 0})

            sources.append(source)
            editors.append(editor)

        return sources, editors

    def connect_events(self):
        made = set()

        for k, (names, lists) in self.out_events.items():
            for n, targets in enumerate(lists):
                from_item = names[n] if n < len(names) else None

                for to_k, to_event in targets:
                    to_k = self.alias.get(to_k, to_k)
                    to_events = self.in_events.get(to_k)

                    if to_k in self.left_out or to_events is None:
                        continue

                    to_item = to_events[to_event] if to_event < len(to_events) else None

                    if from_item is None or to_item is None:
                        self.report.append('Connection from node %d (out %d) to node %d (in %d): one of its events is not in '
                                           'Vermintide 2. Left out.' % (k, n, to_k, to_event))
                        continue

                    # An in event that is a node of its own (a subroutine's): (that node, its in event)
                    to_node = self.ids[to_k]

                    if isinstance(to_item, tuple):
                        to_node, to_item = to_item

                    # A story node can have the same connection twice: in its Played list and in its "played" one
                    link = (self.ids[k], from_item, to_node, to_item)

                    if link in made:
                        continue

                    made.add(link)
                    self.connections.append({
                        'Class': 'Stingray.Flow.EventConnection',
                        'FromItem': from_item,
                        'FromNode': self.ids[k],
                        'Id': str(uuid.uuid5(ID_NAMESPACE, 'event %s %d %d %d %d' % (self.level_resource, k, n, to_k, to_event))),
                        'Priority': 0,
                        'ToItem': to_item,
                        'ToNode': to_node,
                    })

    def convert(self):
        # Two numbers of the node table can be the same node (Wheat and Chaff has 94): the later one is the earlier, and
        # the level's units can name either
        first = {}

        for k, (start, _) in enumerate(self.flow.nodes):
            if start in first:
                self.alias[k] = first[start]
            else:
                first[start] = k

        self.read_outputs()

        for k in range(len(self.flow.nodes)):
            if k in self.alias:
                continue

            node = self.make(k)

            if node is None:
                self.left_out.add(k)
            else:
                self.nodes[k] = node

        self.connect_events()
        # A subroutine is a list of nodes
        nodes = [n for k in sorted(self.nodes) for n in (self.nodes[k] if isinstance(self.nodes[k], list) else [self.nodes[k]])]
        flow = {'Connections': self.connections, 'Groups': [], 'Nodes': nodes}

        if merge_level_units(flow):
            self.report.append('Level unit nodes of the same unit were merged into one.')

        lay_out(flow, {u['id']: u['name'] for u in self.level['units']}, self.level_resource)
        return flow, self.triggers(), self.stories()


def fill_values(level, converted):
    """Gives the script nodes and level unit nodes of a level's flow the values of the converted flow's nodes of the
    same id that they are missing: in the editor's graph (by argument or input name) and in the flow the game runs (by
    the names the game uses). Returns lines saying what was filled."""
    by_id = {n['Id']: n for n in converted['Nodes'] if n['Class'] == 'Stingray.Flow.CustomScriptNode'}
    runtime = {n['id']: n for n in level.get('flow', {}).get('nodes', [])}
    filled = []

    for node in level['editor_metadata']['Flow']['Nodes']:
        source = by_id.get(node['Id'])

        if source is None:
            continue

        for key in ('Arguments', 'EnumArguments'):
            values = {a['Name']: a['Variable'].get('Value') for a in source[key]}

            for argument in node.get(key, []):
                value = values.get(argument['Name'])
                current = argument['Variable'].get('Value')

                # An enum argument the editor made again has its first choice
                if key == 'EnumArguments' and current == argument.get('Enums', [None])[0] and value != current:
                    current = None

                if value is not None and current is None:
                    argument['Variable']['Value'] = value
                    filled.append('%s, %s: %s' % (node['Name'], argument['Name'], value))

                # The flow the game runs keeps the value under the game's name for the argument. A value it has is
                # kept, as the editor's is: it can be one set since (a sound's stand-in).
                game_node = runtime.get(node['Id'])

                if value is not None and game_node is not None:
                    game_name = source_name(argument['Name'])
                    game_values = game_node.setdefault('variable_values', {})

                    if game_name in game_node.get('in_variables', {}) and 'node' not in game_node['in_variables'][game_name] \
                            and game_values.get(game_name) is None:
                        game_values[game_name] = value

    # Level unit nodes: the values of the unit's inputs, by the input's name. They are found by their unit, as a level
    # has one node for each unit, and a node's id changes with the level's name.
    units = {n['SetUnit']['Id']: n for n in converted['Nodes'] if n['Class'] == 'Stingray.Flow.LevelUnit'}

    for node in level['editor_metadata']['Flow']['Nodes']:
        if node.get('Class') != 'Stingray.Flow.LevelUnit':
            continue

        source = units.get(node['SetUnit']['Id'])

        if source is None:
            continue

        values = {name: variable.get('Value') for name, variable in zip(source['InVariableNames'], source['InVariables'])}
        game_node = runtime.get(node['Id'])

        for name, variable in zip(node.get('InVariableNames', []), node.get('InVariables', [])):
            value = values.get(name)

            if value is None or variable.get('Value') is not None:
                continue

            variable['Value'] = value
            filled.append('%s, %s: %s' % (node['Id'], name, value))

            # The flow the game runs names the input in its own way ("waitformanualcreate", "state_name")
            if game_node is not None:
                game_values = game_node.setdefault('variable_values', {})

                for game_name in game_values:
                    if normal(game_name) == normal(name) and game_values[game_name] is None:
                        game_values[game_name] = value

    # Inputs that take another node's output and have no connection in the level (a dialogue's source from a trigger):
    # the converted flow's connection, when both of its nodes are in the level. Nodes are found by id, so the flow has
    # to be converted under the name the level's flow was converted under.
    flow = level['editor_metadata']['Flow']
    in_level = {n['Id'] for n in flow['Nodes']}
    connected = {(c['ToNode'], c['ToItem']) for c in flow['Connections'] if c['Class'] == 'Stingray.Flow.VariableConnection'}

    for c in converted['Connections']:
        if c['Class'] != 'Stingray.Flow.VariableConnection' or (c['ToNode'], c['ToItem']) in connected:
            continue

        if c['FromNode'] not in in_level or c['ToNode'] not in in_level:
            continue

        flow['Connections'].append(dict(c))
        connected.add((c['ToNode'], c['ToItem']))
        filled.append('%s, %s: from %s, %s' % (c['ToNode'], c['ToItem'], c['FromNode'], c['FromItem']))

        # The flow the game runs keeps the connection in the taking node's input, under the game's names
        game_from, game_to = runtime.get(c['FromNode']), runtime.get(c['ToNode'])

        if game_from is None or game_to is None:
            continue

        inputs = [name for name in game_to.get('in_variables', {}) if normal(name) == normal(c['ToItem'])]

        if not inputs:
            continue

        variable_type = game_to['in_variables'][inputs[0]]['type']
        outputs = [name for name in game_from.get('out_variables', {}) if normal(name) == normal(c['FromItem'])]

        # A node's output that nothing took when the editor saved isn't in the flow the game runs (a trigger's
        # touching_unit), so it is added under the game's name
        if not outputs:
            outputs = [source_name(c['FromItem'])]
            game_from.setdefault('out_variables', {})[outputs[0]] = {'type': variable_type}

        game_to['in_variables'][inputs[0]] = {'node': c['FromNode'], 'type': variable_type, 'variable': outputs[0]}

    return filled


def add_story_events(level, converted, stories, editor_stories):
    """Gives a level's stories and story nodes the converted flow's story events: each story's event tracks and keys
    (in the editor's stories and the level's), each story node's out events, and their connections, with the
    connections of each story node's story id. Nodes and stories
    are found by id, so the flow has to be converted under the name the level's flow was converted under. The flow the
    game runs is not changed: the editor writes it when the level is saved. Returns lines saying what was added."""
    flow = level['editor_metadata']['Flow']
    nodes = {n['Id']: n for n in flow['Nodes']}
    added = []

    story_nodes = {n['Id']: n for n in converted['Nodes'] if n['Class'] == 'Stingray.Flow.LevelStory'}

    for node_id_, source in story_nodes.items():
        node = nodes.get(node_id_)

        if node is not None and source['OutEvents'] and not node.get('OutEvents'):
            node['OutEvents'] = source['OutEvents']
            added.append('Story node %s: out events %s' % (node_id_, ', '.join(source['OutEvents'])))

    links = {(c['FromNode'], c['FromItem'], c['ToNode'], c['ToItem']) for c in flow['Connections']
             if c['Class'] == 'Stingray.Flow.EventConnection'}
    # An input takes one variable connection, so an input that has one already is left as it is
    connected_inputs = {(c['ToNode'], c['ToItem']) for c in flow['Connections']
                        if c['Class'] == 'Stingray.Flow.VariableConnection'}

    for c in converted['Connections']:
        link = (c.get('FromNode'), c.get('FromItem'), c.get('ToNode'), c.get('ToItem'))

        if c.get('FromNode') not in story_nodes or c['FromNode'] not in nodes or c['ToNode'] not in nodes:
            continue

        if c['Class'] == 'Stingray.Flow.EventConnection':
            if link in links:
                continue
            links.add(link)
        elif c['Class'] == 'Stingray.Flow.VariableConnection':
            if (c['ToNode'], c['ToItem']) in connected_inputs:
                continue
            connected_inputs.add((c['ToNode'], c['ToItem']))
        else:
            continue

        flow['Connections'].append(dict(c))
        added.append('Connection: %s %s to %s %s' % link)

    for editor_story in editor_stories:
        story = next((s for s in level['editor_metadata']['Stories'] if s['Id'] == editor_story['Id']), None)

        if story is None:
            continue

        have = {t.get('EventName') for t in story['Tracks']}

        for track in editor_story['Tracks']:
            if 'EventName' not in track or track['EventName'] in have:
                continue

            story['Tracks'].append(track)
            story['Keys'] += [k for k in editor_story['Keys'] if k.get('TrackId') == track['Id']]
            added.append('Story %s: event %s' % (story['Name'], track['EventName']))

    for source in stories:
        story = next((s for s in level.get('stories', []) if s['id'] == source['id']), None)

        if story is not None and source['events'] and not story.get('events'):
            story['events'] = source['events']

    return added


def merge_level_units(flow):
    """Merges level unit nodes of the same unit into the first: a level may have only one for each unit. Vermintide 1's
    flow can have two, when the converter kept one of two copies of a unit in one place. Returns how many were merged."""
    first, merged = {}, {}

    for node in flow['Nodes']:
        if node['Class'] == 'Stingray.Flow.LevelUnit':
            unit = node['SetUnit']['Id']

            if unit in first:
                merged[node['Id']] = first[unit]
            else:
                first[unit] = node['Id']

    if not merged:
        return 0

    flow['Nodes'] = [n for n in flow['Nodes'] if n['Id'] not in merged]
    seen = set()
    connections = []

    for c in flow['Connections']:
        c['FromNode'] = merged.get(c['FromNode'], c['FromNode'])
        c['ToNode'] = merged.get(c['ToNode'], c['ToNode'])
        key = (c['FromNode'], c['FromItem'], c['ToNode'], c['ToItem'])

        if key not in seen:
            seen.add(key)
            connections.append(c)

    flow['Connections'] = connections

    for group in flow.get('Groups', []):
        group['Nodes'] = [i for i in group['Nodes'] if i not in merged]

    return len(merged)


def merge_runtime_level_units(flow):
    """merge_level_units for the flow the game runs, which the editor writes from the graph when the level is saved: for
    a level saved before its graph was merged. Returns how many were merged."""
    first, merged = {}, {}

    for node in flow['nodes']:
        if node['type'] == 'level_unit':
            unit = node['variable_values']['set_unit']['id']

            if unit in first:
                merged[node['id']] = first[unit]
            else:
                first[unit] = node['id']

    if not merged:
        return 0

    flow['nodes'] = [n for n in flow['nodes'] if n['id'] not in merged]

    for node in flow['nodes']:
        for variable in node.get('in_variables', {}).values():
            if variable.get('node') in merged:
                variable['node'] = merged[variable['node']]

        for name, targets in node.get('out_events', {}).items():
            for target in targets:
                if target['node'] in merged:
                    target['node'] = merged[target['node']]
                    target['id'] = '%s:%d' % (target['node'], target['event'])

    return len(merged)


def node_height(node):
    """About how tall the editor draws a node: a title and a row for each of its events and values."""
    rows = len(node.get('Arguments', [])) + len(node.get('EnumArguments', [])) + len(node.get('ReturnValues', []))
    rows += max(len(node.get('InEvents', [])), len(node.get('OutEvents', [])))
    rows += len(node.get('InVariables', [])) + len(node.get('OutVariables', []))

    if node['Class'] == 'Stingray.Flow.LevelUnit':
        rows += 1

    # A node of the editor's own kinds keeps its inputs and outputs as keys (Compare has A, B, Compare, Equal, Less and
    # so on), drawn on both sides, so about half of them make a row each
    pins = sum(1 for k, v in node.items() if isinstance(v, dict) and k not in ('NodeLocation', 'SetUnit'))
    rows = max(rows, (pins + 1) // 2 + 1, 3)

    return 40 + 22 * rows


def lane_title(node, unit_names):
    c = node['Class']

    if c == 'Stingray.Flow.LevelLoaded':
        return 'Level loaded'
    if c == 'Stingray.Flow.ExternalEvent':
        return 'Event: %s' % node['EventName']['Value']
    if c == 'Stingray.Flow.LevelUnit':
        return '%s: %s' % (unit_names.get(node['SetUnit']['Id'], node['Type'].split('/')[-1]), ', '.join(node['OutEvents']))
    if c == 'Stingray.Flow.Trigger':
        return 'Trigger'

    return 'Nothing triggers this: %s' % (node.get('Name') or c.split('.')[-1])


def lay_out(flow, unit_names, level_resource):
    """Lays the graph out to be read: a row for each node that starts a chain of events (the level's events, units' out
    events, triggers), in a group titled after it, with the chain going right from it.
    - A node reached from more than one start is in the row of the nearest start (the first of those as near).
    - In its row, a node is a column right of every node that sends it an event (but for loops), so events go right.
    - Nodes that only give values (level units, queries such as Get Random Player) go a column left of the first node
      that takes them.
    - In a column, nodes sit at the height of the nodes they come from, in that order, so wires run as flat as they can.
    - Rows that send each other events or values are put next to each other, so wires between rows are short."""
    nodes = {n['Id']: n for n in flow['Nodes']}
    order = {n['Id']: k for k, n in enumerate(flow['Nodes'])}
    events, values = defaultdict(list), defaultdict(list)

    for c in flow['Connections']:
        if c['FromNode'] in nodes and c['ToNode'] in nodes:
            (events if c['Class'] == 'Stingray.Flow.EventConnection' else values)[c['FromNode']].append(c['ToNode'])

    senders = defaultdict(list)

    for i, targets in events.items():
        for t in targets:
            senders[t].append(i)

    has_event_in = set(senders)
    rank = {'Stingray.Flow.LevelLoaded': 0, 'Stingray.Flow.ExternalEvent': 1, 'Stingray.Flow.Trigger': 2,
            'Stingray.Flow.LevelUnit': 3}
    starts = sorted((i for i in nodes if i not in has_event_in and events[i]),
                    key=lambda i: (rank.get(nodes[i]['Class'], 4), order[i]))
    lane_of, distance_of = {}, {}
    lane = 0

    # Each start gets a row. A chain that no start reaches (a trigger or a loop that only nodes of that chain turn on)
    # starts a row of its own, from its first node that sends events.
    while True:
        if lane == len(starts):
            unreached = [i for i in nodes if i not in lane_of and events[i]]

            if not unreached:
                break

            starts.append(min(unreached, key=lambda i: (rank.get(nodes[i]['Class'], 4), order[i])))

        start = starts[lane]
        distance = {start: 0}
        queue = [start]

        while queue:
            i = queue.pop(0)

            for t in sorted(set(events[i]), key=order.get):
                if t not in distance:
                    distance[t] = distance[i] + 1
                    queue.append(t)

        for i, d in distance.items():
            if i not in lane_of or d < distance_of[i]:
                lane_of[i], distance_of[i] = lane, d

        lane += 1

    # Columns in a row: each node right of every node of its row that sends it an event. A loop's last event is the
    # one that goes back, found by walking from the start.
    column_of = {}

    for lane, start in enumerate(starts):
        members = {i for i, l in lane_of.items() if l == lane}
        topological, state = [], {}

        def visit(i):
            state[i] = 'open'

            for t in sorted(set(events[i]), key=order.get):
                if t in members and t not in state:
                    visit(t)

            state[i] = 'done'
            topological.append(i)

        visit(start)

        for i in sorted(members - set(state), key=order.get):
            visit(i)

        position = {i: k for k, i in enumerate(reversed(topological))}

        for i in reversed(topological):
            column_of.setdefault(i, 0)

            for t in events[i]:
                if t in members and position[t] > position[i]:
                    column_of[t] = max(column_of.get(t, 0), column_of[i] + 1)

    # Nodes that only give values go a column to the left of the first node that takes them, and a value node that
    # gives to another goes left of that one
    pending = [i for i in sorted(nodes, key=order.get) if i not in lane_of]

    while pending:
        placed = []

        for i in pending:
            takers = [t for t in values[i] if t in lane_of]

            if takers:
                first = min(takers, key=lambda t: (lane_of[t], column_of[t]))
                lane_of[i], column_of[i] = lane_of[first], column_of[first] - 1
                placed.append(i)

        if not placed:
            break

        pending = [i for i in pending if i not in lane_of]

    # Anything left (nodes connected to nothing) gets a row of its own at the end
    rest = [i for i in nodes if i not in lane_of]

    for i in rest:
        lane_of[i], column_of[i] = len(starts), 0

    lanes = list(range(len(starts) + (1 if rest else 0)))

    # The order of the rows: from the first start, each next row is the one with the most wires to the rows so far
    links = defaultdict(int)

    for source in (events, values):
        for i, targets in source.items():
            for t in targets:
                if lane_of[i] != lane_of[t]:
                    links[(lane_of[i], lane_of[t])] += 1
                    links[(lane_of[t], lane_of[i])] += 1

    lane_order = [lanes[0]] if lanes else []

    while len(lane_order) < len(lanes):
        placed = set(lane_order)
        best = max((l for l in lanes if l not in placed),
                   key=lambda l: (sum(links[(l, p)] for p in placed), -l))
        lane_order.append(best)

    # Where each node's wires come from: the nodes that send it events or give it values, and for a value node, the
    # nodes it gives to
    sources = defaultdict(list)

    for source in (events, values):
        for i, targets in source.items():
            for t in targets:
                sources[t].append(i)

    for i, targets in values.items():
        if i not in has_event_in:
            sources[i].extend(targets)

    groups, boxes = [], []

    # Each group is laid out on its own, from its own top left corner
    for lane in lane_order:
        members = sorted((i for i in nodes if lane_of[i] == lane), key=order.get)
        shift = -min(column_of[i] for i in members)
        columns = defaultdict(list)
        y_of = {}

        for i in members:
            columns[column_of[i] + shift].append(i)

        # Columns left to right: a node wants the height of the placed nodes of its group its wires come from, and
        # keeps clear of the node above it. The second time round, value nodes (left of their takers) have their
        # takers' heights.
        for _ in range(2):
            bottom = 0
            placed = dict(y_of)

            for column in sorted(columns):
                def wanted(i):
                    ys = [placed[s] for s in sources[i] if s in placed and s != i]
                    return sum(ys) / len(ys) if ys else order[i] * 0.001

                free = 0

                for i in sorted(columns[column], key=lambda i: (wanted(i), order[i])):
                    y = max(int(wanted(i)), free)
                    y_of[i] = placed[i] = y
                    nodes[i]['NodeLocation'] = {'X': column * COLUMN, 'Y': y}
                    free = y + node_height(nodes[i]) + 40

                bottom = max(bottom, free)

        width = max(nodes[i]['NodeLocation']['X'] + nodes[i].get('Width', 160) for i in members)
        boxes.append((members, width, bottom))
        title = lane_title(nodes[starts[lane]], unit_names) if lane < len(starts) else 'Not connected'
        groups.append({'Collapsed': False, 'Groups': [], 'Id': str(uuid.uuid5(ID_NAMESPACE, 'group %s %d' % (level_resource, lane))),
                       'Nodes': members, 'Title': title})

    # The groups go in rows across, in their order, each row as wide as a canvas about twice as wide as it is tall
    area = sum((w + COLUMN) * (h + ROW) for _, w, h in boxes)
    row_width = max([w for _, w, _ in boxes] + [int(math.sqrt(area * 2))])
    x = y = row_height = 0

    for members, width, height in boxes:
        if x and x + width > row_width:
            x, y, row_height = 0, y + row_height + ROW, 0

        for i in members:
            location = nodes[i]['NodeLocation']
            nodes[i]['NodeLocation'] = {'X': location['X'] + x, 'Y': location['Y'] + y}

        x += width + COLUMN
        row_height = max(row_height, height)

    flow['Groups'] = groups


def editor_trigger(trigger, n):
    return {
        'ActorTemplate': trigger['actor_template'],
        'Id': trigger['id'],
        'Layer': 'Default',
        'Name': 'trigger_vt1_%d' % n,
        'Path': 'trigger',
        'Pivot': {'X': -trigger['radius'][0], 'Y': -trigger['radius'][1], 'Z': -trigger['radius'][2]},
        'Pos': {'X': trigger['pos'][0], 'Y': trigger['pos'][1], 'Z': trigger['pos'][2]},
        'Radius': {'X': trigger['radius'][0], 'Y': trigger['radius'][1], 'Z': trigger['radius'][2]},
        'Rot': {'W': trigger['rot'][3], 'X': trigger['rot'][0], 'Y': trigger['rot'][1], 'Z': trigger['rot'][2]},
        'Scl': {'X': 1, 'Y': 1, 'Z': 1},
        'ShapeTemplate': trigger['shape_template'],
    }


def indented(text, tabs):
    return '\n'.join(('\t' * tabs + line) if line else line for line in text.split('\n'))


def clear_emitters(text, names):
    """The level's text with the events of these sound emitters cleared, in the editor's entry (ScriptData, after its
    Name) and the game's (data, before its name)."""
    for name in names:
        editor = r'(\t\t\tName = "%s"\n(?:(?!\t\t\tName = ).*\n)*?\t\t\t\t"Wwise\.event_name" = )"[^"]*"' % re.escape(name)
        game = r'(\t\t\t"Wwise\.event_name" = )"[^"]*"(\n(?:(?!\t\tname = ).*\n)*?\t\tname = "%s"\n)' % re.escape(name)
        text, editor_count = re.subn(editor, r'\1""', text)
        text, game_count = re.subn(game, r'\1""\2', text)
        assert editor_count == 1 and game_count == 1, name

    return text


def replace_block(text, start, end, new):
    """Replaces the one block of the level's text from the line start to the line end."""
    at = text.index(start)
    assert text.count(start) == 1, start
    stop = text.index(end, at) + len(end)
    return text[:at] + new + text[stop:]


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('vt1_dir')
    parser.add_argument('content_dir')
    parser.add_argument('sdk_dir')
    parser.add_argument('strings')
    parser.add_argument('package', help='the Vermintide 1 package of the level, as resource_packages/levels/courtyard_level')
    parser.add_argument('vt1_level', help='the Vermintide 1 level, as levels/courtyard_level/world')
    parser.add_argument('level', help='the converted world.level to write the flow into')
    parser.add_argument('--level-resource', required=True, help='the converted level, as levels/mod/name/world')
    parser.add_argument('--fill-values', action='store_true',
                        help='convert the flow again and give the level\'s script and level unit nodes the values they are missing, in '
                             'the graph and in the flow the game runs, by node; nothing else is changed')
    parser.add_argument('--story-events', action='store_true',
                        help='convert the flow again and give the level\'s stories and story nodes their events and the '
                             'events\' connections; nothing else is changed')
    parser.add_argument('--layout-only', action='store_true',
                        help='only lay out the flow graph the level has, in rows and groups, after merging level unit '
                             'nodes of the same unit (Vermintide 1 is not read)')
    args = parser.parse_args()

    if args.layout_only:
        text = open(args.level, encoding='utf8', newline='').read()
        level = sjson.loads(text)
        flow = level['editor_metadata']['Flow']
        merged = merge_level_units(flow)
        lay_out(flow, {u['id']: u['name'] for u in level['units']}, args.level_resource)
        text = replace_block(text, '\tFlow = {\n', '\n\t}\n', indented(sjson.dumps({'Flow': flow}).rstrip('\n'), 1) + '\n')

        if level.get('flow', {}).get('nodes') and merge_runtime_level_units(level['flow']):
            text = replace_block(text, '\nflow = {\n', '\n}\n', '\n' + sjson.dumps({'flow': level['flow']}).rstrip('\n') + '\n')
            print('Merged level unit nodes of the same unit in the flow the game runs.')
        open(args.level, 'w', encoding='utf8', newline='').write(text)
        print('Merged %d level unit nodes. Laid out %d nodes in %d groups.' % (merged, len(flow['Nodes']), len(flow['Groups'])))
        return

    port = FlowPort(args.vt1_dir, args.content_dir, args.sdk_dir, args.strings, args.package, args.vt1_level, args.level,
                    args.level_resource)
    flow, triggers, (stories, editor_stories) = port.convert()
    text = open(args.level, encoding='utf8', newline='').read()

    if args.fill_values:
        level = sjson.loads(text)
        filled = fill_values(level, flow)
        text = replace_block(text, '\tFlow = {\n', '\n\t}\n',
                             indented(sjson.dumps({'Flow': level['editor_metadata']['Flow']}).rstrip('\n'), 1) + '\n')

        if level.get('flow', {}).get('nodes'):
            text = replace_block(text, '\nflow = {\n', '\n}\n', '\n' + sjson.dumps({'flow': level['flow']}).rstrip('\n') + '\n')

        open(args.level, 'w', encoding='utf8', newline='').write(text)

        for line in filled:
            print(line)

        print('%d values filled.' % len(filled))
        return

    if args.story_events:
        level = sjson.loads(text)
        added = add_story_events(level, flow, stories, editor_stories)
        text = replace_block(text, '\tFlow = {\n', '\n\t}\n',
                             indented(sjson.dumps({'Flow': level['editor_metadata']['Flow']}).rstrip('\n'), 1) + '\n')
        text = replace_block(text, '\tStories = [\n', '\n\t]\n',
                             indented(sjson.dumps({'Stories': level['editor_metadata']['Stories']}).rstrip('\n'), 1) + '\n')
        text = replace_block(text, '\nstories = [\n', '\n]\n', '\n' + sjson.dumps({'stories': level['stories']}))
        open(args.level, 'w', encoding='utf8', newline='').write(text)

        for line in added:
            print(line)

        print('%d story events and connections added.' % len(added))
        return

    # Each part is written only into a level that doesn't have it yet, so that what was done in the editor is kept
    if '\t\tNodes = [\n\t\t]\n\t}' in text[:text.index('\n\tGroups = [')]:
        text = replace_block(text, '\tFlow = {\n', '\n\t}\n', indented(sjson.dumps({'Flow': flow}).rstrip('\n'), 1) + '\n')
        text = clear_emitters(text, sorted(port.emitters))
        print('Flow: %d nodes, %d connections.' % (len(flow['Nodes']), len(flow['Connections'])))

        if port.emitters:
            print('Sound emitters the flow starts, whose own events are cleared: %s.' % ', '.join(sorted(port.emitters)))
    else:
        print('The level already has a flow graph: it is kept.')

    if '\ntriggers = [\n]\n' in text:
        editor = [editor_trigger(t, n) for n, t in enumerate(triggers)]
        text = replace_block(text, '\tTriggers = [\n', '\t]\n', indented(sjson.dumps({'Triggers': editor}).rstrip('\n'), 1) + '\n')
        text = replace_block(text, '\ntriggers = [\n', ']\n', '\n' + sjson.dumps({'triggers': triggers}))
        print('Triggers: %d.' % len(triggers))
    else:
        print('The level already has triggers: they are kept.')

    if '\nstories = [\n]\n' in text:
        text = replace_block(text, '\tStories = [\n', '\t]\n',
                             indented(sjson.dumps({'Stories': editor_stories}).rstrip('\n'), 1) + '\n')
        text = replace_block(text, '\nstories = [\n', ']\n', '\n' + sjson.dumps({'stories': stories}))
        print('Stories: %d.' % len(stories))
    else:
        print('The level already has stories: they are kept.')

    open(args.level, 'w', encoding='utf8', newline='').write(text)

    for line in port.report:
        print(line)


if __name__ == '__main__':
    main()
