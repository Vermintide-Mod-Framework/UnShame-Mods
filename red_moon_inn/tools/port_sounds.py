"""The sounds of a converted level: which Wwise events it plays, and replacing those Vermintide 2 doesn't ship.

Vermintide 1's levels play events of their own banks, which Vermintide 2's Wwise can't load. Vermintide 2's Wwise
metadata still lists many of them (as level_waterfront_v1's), but the banks are not in the Content or the game. Events of
banks Vermintide 2 ships play as they are, once the level's package has their banks (wwise_dep).

  port_sounds.py list <Content dir> <world.level>
      Each event the level's emitters and flow play: its bank, whether that bank ships, its positioning, and where it is
      played. An emitter plays its event where it is, so it needs a 3D event.
  port_sounds.py search <Content dir> <word>...
      The events of banks that ship whose names have all the words, with their bank and positioning.
  port_sounds.py apply <Content dir> <world.level> <replacements.json>
      Replaces events as {"old": "new"} says, in the emitters, the editor's flow graph and the flow the game runs. An
      empty "new" clears an emitter's event, and leaves a flow node as it is. Prints the banks the level's package needs.
"""
import json, os, re, sys

import sjson

WWISE_NODE_ARGUMENTS = ('Name', 'EventName', 'Event', 'AmbientSoundEvent')


def metadata(content_dir):
    m = sjson.loads(open(os.path.join(content_dir, 'wwise', 'project.wwise_metadata'), encoding='utf8').read())
    files = os.listdir(os.path.join(content_dir, 'wwise'))
    shipped = {name for name in m['banks'] if any(f.startswith(name + '.') for f in files)}
    bank_of = {}

    for name, bank in m['banks'].items():
        for event in bank.get('events', []):
            # An event of a bank that ships is played from that bank
            if event not in bank_of or name in shipped:
                bank_of[event] = name

    return m['events'], bank_of, shipped


def uses(level):
    """(where, event) for each event the level plays."""
    out = []

    for u in level['units']:
        event = (u.get('data') or {}).get('Wwise.event_name')

        if event:
            out.append(('emitter %s' % u['name'], event))

    for n in level['editor_metadata']['Flow']['Nodes']:
        if n.get('FlowNodesResource') == 'core/wwise/wwise' or 'Wwise' in n.get('Name', '') or \
                n.get('Name') == 'Register Sound Environment':
            for a in n.get('Arguments', []):
                value = a['Variable'].get('Value')

                # A sound environment's ambience is played as Play_ and stopped as Stop_ with its name
                if a['Name'] == 'AmbientSoundEvent' and value:
                    out.append(('node %s' % n['Name'], 'Play_' + value))
                    out.append(('node %s' % n['Name'], 'Stop_' + value))
                elif a['Name'] in WWISE_NODE_ARGUMENTS and value:
                    out.append(('node %s' % n['Name'], value))

    return out


def list_events(content_dir, level_path):
    events, bank_of, shipped = metadata(content_dir)
    level = sjson.loads(open(level_path, encoding='utf8').read())
    found = {}

    for where, event in uses(level):
        found.setdefault(event, []).append(where)

    # The sound environments' reverbs, which are aux buses
    buses = set(sjson.loads(open(os.path.join(content_dir, 'wwise', 'project.wwise_metadata'), encoding='utf8').read())['aux_buses'])

    for n in level['editor_metadata']['Flow']['Nodes']:
        for a in n.get('Arguments', []):
            value = a['Variable'].get('Value')

            if a['Name'] == 'AuxBusName' and value and value not in buses:
                print('Aux bus %s (%s) is not in Vermintide 2.' % (value, n['Name']))

    for event in sorted(found):
        bank = bank_of.get(event)
        about = events.get(event, {})
        state = 'ships' if bank in shipped else 'not shipped' if bank else 'not in Vermintide 2'
        places = sorted(set(found[event]))
        print('%s: %s (%s), %s, %s; %d use(s): %s' % (event, bank, state, about.get('positioning', '?'),
                                                    about.get('duration_type', '?'), len(found[event]), ', '.join(places[:3])))


def search(content_dir, words):
    events, bank_of, shipped = metadata(content_dir)

    for event in sorted(events):
        if all(w.lower() in event.lower() for w in words) and bank_of.get(event) in shipped:
            about = events[event]
            print('%s: %s, %s, %s, %gm' % (event, bank_of[event], about.get('positioning'), about.get('duration_type'),
                                           about.get('attenuation_max', 0)))


def apply(content_dir, level_path, replacements):
    events, bank_of, shipped = metadata(content_dir)
    text = open(level_path, encoding='utf8', newline='').read()

    for old, new in replacements.items():
        # Emitters: their Wwise.event_name (the game's) and Wwise.event_name in their editor data
        text = re.sub(r'("Wwise\.event_name" = )"%s"' % re.escape(old), r'\1"%s"' % new, text)

        if new:
            # Flow nodes: the editor's argument values and the values of the flow the game runs
            text = re.sub(r'(Value = )"%s"' % re.escape(old), r'\1"%s"' % new, text)
            text = re.sub(r'(\b(?:name|event_name|event) = )"%s"' % re.escape(old), r'\1"%s"' % new, text)

            # A sound environment's ambience, by its name without Play_
            if old.startswith('Play_') and new.startswith('Play_'):
                text = re.sub(r'(Value = |ambient_sound_event = )"%s"' % re.escape(old[5:]), r'\1"%s"' % new[5:], text)

    open(level_path, 'w', encoding='utf8', newline='').write(text)
    level = sjson.loads(text)
    banks = sorted({bank_of[e] for _, e in uses(level) if bank_of.get(e) in shipped})
    missing = sorted({e for _, e in uses(level) if bank_of.get(e) not in shipped})
    print('Banks: %s' % ', '.join(banks))

    if missing:
        print('Still not shipped: %s' % ', '.join(missing))


def main():
    if len(sys.argv) < 3:
        print(__doc__)
        sys.exit(1)

    command, content_dir = sys.argv[1], sys.argv[2]

    if command == 'list':
        list_events(content_dir, sys.argv[3])
    elif command == 'search':
        search(content_dir, sys.argv[3:])
    elif command == 'apply':
        apply(content_dir, sys.argv[3], json.load(open(sys.argv[4], encoding='utf8')))
    else:
        print(__doc__)
        sys.exit(1)


if __name__ == '__main__':
    main()
