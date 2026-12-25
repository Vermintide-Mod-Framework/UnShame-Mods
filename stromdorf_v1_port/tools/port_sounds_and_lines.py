"""Ports the lines, the briefings, the music and some effects of Vermintide 1's Stromdorf levels.

Writes:
- each level's dialogue files, levels/stromdorf_v1_port/<level>/dialogue_<speaker>.lua, from Vermintide 1's
  dialogues/generated, with each line's length in seconds, which Vermintide 2's dialogue takes. Lines without audio are
  left out.
- the lines' English texts, scripts/mods/stromdorf_v1_port/stromdorf_v1_port_lines.lua.
- the banks, in tools/sounds/GeneratedSoundBanks/Windows. Add them to the mod with vmb add soundbank afterwards.

There is a bank for each hero with their lines for both levels, one for the conversations, music and effects, and one
for Lohner's briefings. Wwise without a license takes at most 200 files a project, so each bank is made on its own from
the same project. Most of the boss's lines are in Vermintide 2's own enemy_stormvermin_champion bank. The ones it doesn't
have are with the music and effects.

It uses the Vermintide 1 Mini-Missions' tools: vt1_audio.py, wwise_adpcm.py, wwise_bank.py and port_level_lines.py.
"""
import argparse, math, os, re, struct, sys, tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
MOD = os.path.dirname(HERE)
sys.path.insert(0, os.path.join(MOD, '..', 'mini_missions_v1_port', 'tools'))
sys.path.insert(0, os.path.join(MOD, '..', 'red_moon_inn', 'tools'))
import port_level_lines, port_sounds, vt1_audio, vt1_bundles, wwise_adpcm, wwise_bank

PROJECT = os.path.join(HERE, 'sounds', 'sounds.wproj')
BANK = 'stromdorf_v1_port_%s'

# Each level here and its name in Vermintide 1's dialogue files
LEVELS = [('the_courier', 'stromdorf_hills'), ('reaching_out', 'stromdorf_town')]
HEROES = ['bright_wizard', 'dwarf_ranger', 'empire_soldier', 'witch_hunter', 'wood_elf']
CONVERSATIONS = 'hero_conversations_stromdorf'
BOSS = 'enemy_champion_chieftain_stromdorf_town'

# Vermintide 1's banks, by the hash of their name where the name isn't known
LINES_BANK = 0x4df458aa8b244dbe
MUSIC_BANK = 0x9dc5cda1085db7c6
DUNGEON_BANK = 0xd787a8d29a11034e
BOSS_BANK = 0x4469a74286d5b898
BRIEFINGS_BANK = vt1_bundles.name_hash('wwise/English(US)/npc_innkeeper')

BRIEFINGS = ['nik_loading_screen_stromdorf_%s_0%d' % (level, k) for level in ('hills', 'town') for k in (1, 2)]
MUSIC = ['Play_music_stromdorf_' + name for name in (
    'hills_chamber', 'hills_findings', 'hills_intro', 'hills_stromdorf_is_close', 'town_dangerous_streets',
    'town_darkness', 'town_welcome_to_stromdorf')]
# The music's bus and track lower it in Vermintide 1
MUSIC_VOLUME = -5

# The music in the Thunderwater Inn, heard up to 30 m away. It has two versions that play together. The first is heard
# alone up to 10 m and fades out by 30 m. The second fades in from 10 m to 20 m.
INN_MUSIC = 'Play_ambience_stromdorf_town_inn_music'
INN_MUSIC_RADIUS = 30
INN_MUSIC_SPREAD = 52
# Each version's name, file, and its share of the volume by distance in m
INN_MUSIC_VERSIONS = [
    ('inn_music_near', 872044042, [(0, 1), (10.07, 1), (30, 0)]),
    ('inn_music_far', 762299583, [(0, 0), (9.87, 0), (20.33, 1), (30, 1)]),
]


def inn_music_attenuation(name, shares):
    """Vermintide 1 multiplies a version's share by a volume that falls evenly to nothing at the radius. The curve has the
    product at each metre."""
    points = []

    for distance in range(INN_MUSIC_RADIUS + 1):
        for (x1, y1), (x2, y2) in zip(shares, shares[1:]):
            if x1 <= distance <= x2:
                share = y1 + (y2 - y1) * (distance - x1) / (x2 - x1)

        volume = share * (1 - distance / INN_MUSIC_RADIUS)
        points.append((distance, max(20 * math.log10(volume), -200) if volume > 0 else -200))

    return wwise_bank.Attenuation(name, INN_MUSIC_RADIUS, 'Linear', 0, points, INN_MUSIC_SPREAD)


INN_MUSIC_ATTENUATIONS = [inn_music_attenuation(name, shares) for name, _, shares in INN_MUSIC_VERSIONS]

# The effects: the bank, the volume in Vermintide 1, and whether it is placed at what plays it. The horn of the boss's
# flight is the first of the three sounds Vermintide 1 plays.
EFFECTS = {
    'hud_read_diary_3D': (DUNGEON_BANK, -5, True),
    'Play_environment_dlc_dungeon_enter_darkness_zone': (DUNGEON_BANK, -2, False),
    'Play_enemy_flee': (BOSS_BANK, -4, True),
    'Play_enemy_stormvermin_champion_trash_before_jump': (BOSS_BANK, -4, True),
    'Play_enemy_stormvermin_champion_trash_floor': (BOSS_BANK, 0, True),
}
# Silent at 40 m, as Vermintide 2's sounds of the boss
EFFECT_ATTENUATION = wwise_bank.Attenuation('effects', 40, 'Exp2', 0)

# The boss's lines have several takes in Vermintide 1, which plays one at random. Only the first is ported.
BOSS_LINE_BUS = 'enemy_vo'
BOSS_LINE_VOLUME = -7

# Vermintide 2's category for each of Vermintide 1's that it doesn't have
CATEGORIES = {'boss_talk_2': 'boss_talk'}

DIALOGUE = re.compile(r'\n\t\t(\w+) = \{\n(.*?)\n\t\t\}', re.S)
LIST = re.compile(r'\t\t\t(\w+) = \{(.*?)\n?\t*\}', re.S)
FIELD = re.compile(r'^\t\t\t(\w+) = ("[^"]*"|[\w.]+),?$', re.M)
RULE = re.compile(r'\n\tdefine_rule\(\{\n(.*?)\n\t\}\)', re.S)


def event_files(bundle_dir, bank_hash, events):
    """Each event's first file. Events that aren't in the bank, or play nothing, are left out."""
    bank_key = (vt1_bundles.name_hash('wwise_bank'), bank_hash)
    bank = vt1_audio.Bank(vt1_audio.read_newest(bundle_dir, {bank_key})[bank_key])
    media = {}

    for event in events:
        if vt1_audio.fnv1(event) in bank.objects:
            sources = bank.sources(event)

            if sources:
                media[event] = sources[0]

    stream_type = vt1_bundles.name_hash('wwise_stream')
    names = {}

    for media_id, kind in media.values():
        if kind != 0:
            for name in ('wwise/English(US)/%d' % media_id, 'wwise/%d' % media_id):
                names[(stream_type, vt1_bundles.name_hash(name))] = media_id

    streams = {names[key]: data for key, data in vt1_audio.read_newest(bundle_dir, set(names)).items()}
    return {event: bank.embedded[media_id] if kind == 0 else streams[media_id]
            for event, (media_id, kind) in media.items()}


def stream_file(bundle_dir, media_id):
    """A streamed file by its id"""
    key = (vt1_bundles.name_hash('wwise_stream'), vt1_bundles.name_hash('wwise/%d' % media_id))
    return vt1_audio.read_newest(bundle_dir, {key})[key]


def duration(wem):
    return wwise_adpcm.duration(wem) if wwise_adpcm.is_adpcm(wem) else wwise_bank.duration(wem)


def make_sound(event, wem, folder, *settings):
    """A sound for the bank. A bank's sounds are all Vorbis, so Wwise encodes an ADPCM file again."""
    if not wwise_adpcm.is_adpcm(wem):
        return wwise_bank.Sound(event, wem, *settings)

    wav = os.path.join(folder, event + '.wav')
    wwise_adpcm.write_wav(wav, wem)
    return wwise_bank.Sound(event, None, *settings, wav=wav)


def read_dialogue(path):
    """A dialogue file's rules, as text by name, and its dialogues: each one's lists and other fields"""
    with open(path, encoding='utf8') as f:
        text = f.read().replace('\r\n', '\n')

    rules = {re.search(r'\bname = "(\w+)"', m.group(1)).group(1): m.group(1) for m in RULE.finditer(text)}
    dialogues = {}

    for m in DIALOGUE.finditer(text[text.index('\tadd_dialogues('):]):
        lists = {}

        for item in LIST.finditer(m.group(2)):
            lists[item.group(1)] = re.findall(r'(?:\[[\d.]+\] = )?("[^"]*"|\b\d+(?:\.\d+)?\b)', item.group(2))

        dialogues[m.group(1)] = (lists, dict(FIELD.findall(m.group(2))))

    return rules, dialogues


def lines_of(dialogues):
    return [line.strip('"') for lists, _ in dialogues.values() for line in lists['sound_events']]


def write_dialogue(path, source, rules, dialogues, durations):
    """Writes a dialogue file with the lines that have a length in durations. Returns the ids of its texts."""
    text_ids = set()
    out = ['-- Vermintide 1\'s dialogues/generated/%s.lua, with each line\'s length in seconds.' % source,
           '-- tools/port_sounds_and_lines.py writes this file.', 'return function ()']
    kept = {}

    for name, (lists, fields) in dialogues.items():
        keep = [k for k, line in enumerate(lists['sound_events']) if line.strip('"') in durations]

        if keep:
            kept[name] = (keep, lists, fields)

    for name, rule in rules.items():
        if re.search(r'\bresponse = "(\w+)"', rule).group(1) in kept:
            out += ['\tdefine_rule({', rule, '\t})']

    out.append('\tadd_dialogues({')

    for name, (keep, lists, fields) in kept.items():
        out.append('\t\t%s = {' % name)
        category = fields['category'].strip('"')
        out.append('\t\t\tcategory = "%s",' % CATEGORIES.get(category, category))
        out.append('\t\t\tdatabase = %s,' % fields['database'])

        for field, values in lists.items():
            # The game writes the order of the lines here when it shuffles them. Lists of one line have none.
            values = [] if field == 'randomize_indexes' else [values[k] for k in keep]
            out += ['\t\t\t%s_n = %d,' % (field, len(values)), '\t\t\t%s = {' % field]
            out += ['\t\t\t\t%s,' % v for v in values] + ['\t\t\t},']

        out.append('\t\t\tsound_events_duration = {')
        out += ['\t\t\t\t%.4f,' % durations[lists['sound_events'][k].strip('"')] for k in keep] + ['\t\t\t},', '\t\t},']
        text_ids.update(lists['localization_strings'][k].strip('"') for k in keep)

    out += ['\t})', 'end', '']

    with open(path, 'w', encoding='utf8', newline='\n') as f:
        f.write('\n'.join(out))

    left_out = [line for line in lines_of(dialogues) if line not in durations]
    print(os.path.basename(path), len(rules), 'rules', len(kept), 'dialogues', 'left out:', left_out or 'nothing')
    return text_ids


def main():
    parser = argparse.ArgumentParser(description='Ports the lines, music and effects of the Stromdorf levels.')
    parser.add_argument('vt1_source', help='Vermintide 1\'s source code (the folder with dialogues)')
    parser.add_argument('vt1', help='Vermintide 1\'s folder (the one with bundle)')
    parser.add_argument('content', help='The Modding Tools Content\'s content folder')
    parser.add_argument('wwise', help='Wwise 2018.1\'s folder (the one with Authoring)')
    parser.add_argument('--no-banks', action='store_true', help='Only write the dialogue files and the texts')
    parser.add_argument('--bank', help='Only make this bank, such as sounds')
    args = parser.parse_args()
    bundle_dir = os.path.join(args.vt1, 'bundle')

    def source(name):
        return read_dialogue(os.path.join(args.vt1_source, 'dialogues', 'generated', name + '.lua'))

    # (level, the speaker in the file's name, Vermintide 1's file)
    files = [(level, hero, '%s_%s' % (hero, vt1_level)) for level, vt1_level in LEVELS for hero in HEROES]
    files += [(level, 'conversations', CONVERSATIONS) for level, _ in LEVELS]
    files.append(('reaching_out', 'boss', BOSS))
    read = {name: source(name) for name in {name for _, _, name in files}}

    hero_lines = sorted({line for name, (_, dialogues) in read.items() if name != BOSS for line in lines_of(dialogues)})
    audio = event_files(bundle_dir, LINES_BANK, hero_lines)
    durations = {line: wwise_bank.duration(wem) for line, wem in audio.items()}

    # The boss's lines that Vermintide 2 has, with its lengths, and the others from Vermintide 1
    events, bank_of, shipped = port_sounds.metadata(args.content)
    boss_lines = lines_of(read[BOSS][1])
    boss_audio = event_files(bundle_dir, BOSS_BANK, [line for line in boss_lines if bank_of.get(line) not in shipped])

    for line in boss_lines:
        if line in boss_audio:
            durations[line] = duration(boss_audio[line])
        elif bank_of.get(line) in shipped:
            durations[line] = events[line]['duration_max']

    text_ids = set()

    for level, speaker, name in files:
        path = os.path.join(MOD, 'levels', 'stromdorf_v1_port', level, 'dialogue_%s.lua' % speaker)
        text_ids |= write_dialogue(path, name, *read[name], durations)

    texts = port_level_lines.vt1_texts(bundle_dir, text_ids | set(BRIEFINGS))

    with open(os.path.join(MOD, 'scripts', 'mods', 'stromdorf_v1_port', 'stromdorf_v1_port_lines.lua'), 'w',
              encoding='utf8', newline='\n') as f:
        f.write('-- The texts of the lines in the levels and on their loading screens, from Vermintide 1.\n'
                '-- tools/port_sounds_and_lines.py writes this file.\n'
                'return {\n')

        for text_id in sorted(texts):
            f.write('\t%s = {\n\t\ten = %s,\n\t},\n' % (text_id, port_level_lines.lua_string(texts[text_id])))

        f.write('}\n')

    print(len(texts), 'texts')

    if args.no_banks:
        return

    def line_sound(line):
        return wwise_bank.Sound(line, audio[line], port_level_lines.LINE_BUS, port_level_lines.LINE_ATTENUATION.name)

    banks = {}

    for hero in HEROES:
        lines = {line for _, vt1_level in LEVELS for line in lines_of(read['%s_%s' % (hero, vt1_level)][1])}
        banks[hero] = [line_sound(line) for line in sorted(lines) if line in audio]

    sounds = [line_sound(line) for line in sorted(set(lines_of(read[CONVERSATIONS][1]))) if line in audio]
    wavs = tempfile.TemporaryDirectory()
    sounds += [make_sound(line, wem, wavs.name, BOSS_LINE_BUS, port_level_lines.LINE_ATTENUATION.name, BOSS_LINE_VOLUME)
               for line, wem in sorted(boss_audio.items())]
    music = event_files(bundle_dir, MUSIC_BANK, MUSIC)
    sounds += [wwise_bank.Sound(event, music[event], 'music', volume=MUSIC_VOLUME) for event in MUSIC]
    sounds += [wwise_bank.Sound(name, stream_file(bundle_dir, media_id), 'sfx', name, loop=True, event=INN_MUSIC)
               for name, media_id, _ in INN_MUSIC_VERSIONS]

    for event, (bank_hash, volume, placed) in EFFECTS.items():
        wem = event_files(bundle_dir, bank_hash, [event])[event]
        sounds.append(make_sound(event, wem, wavs.name, 'sfx', EFFECT_ATTENUATION.name if placed else None, volume))

    banks['sounds'] = sounds
    briefings = event_files(bundle_dir, BRIEFINGS_BANK, BRIEFINGS)
    banks['briefings'] = [wwise_bank.Sound(line, briefings[line], 'npc_vo') for line in BRIEFINGS]

    for name, bank_sounds in banks.items():
        if args.bank and name != args.bank:
            continue

        used = {s.attenuation for s in bank_sounds}
        attenuations = [a for a in (port_level_lines.LINE_ATTENUATION, EFFECT_ATTENUATION, *INN_MUSIC_ATTENUATIONS)
                        if a.name in used]
        path = wwise_bank.build(PROJECT, BANK % name, bank_sounds, args.wwise, attenuations)
        print('wrote', path, len(bank_sounds), 'sounds', os.path.getsize(path), 'bytes')


if __name__ == '__main__':
    main()
