"""Ports the heroes' and Olesya's lines in the five levels, Well Watch's music and the grain sack's landing sound from Vermintide 1.

Writes:
- each level's dialogue files, levels/mini_missions_v1_port/<level>/dialogue_<hero>.lua: Vermintide 1's
  dialogues/generated/<hero>_<level>.lua with each line's length in seconds (sound_events_duration), which Vermintide 2's
  dialogue takes.
- Olesya's lines in Black Powder, black_powder/dialogue_ferry_lady.lua. They come from Vermintide 1's
  dialogues/generated/npcs.lua, which has the lines of every level.
- the lines' texts, scripts/mods/mini_missions_v1_port/mini_missions_v1_port_level_lines.lua, from Vermintide 1's
  localization/game.
- a bank for each level, tools/level_sounds/GeneratedSoundBanks/Windows/mini_missions_v1_port_<level>_sounds.bnk. Add
  them to the mod with vmb add soundbank afterwards. Wwise without a license takes at most 200 files a project, and
  each level has fewer, so each bank is made on its own from the same project.

The lines play like Vermintide 2's own hero lines: on the vo_player bus, at the speaker, with the attenuation of
Vermintide 2's player_honduras_vo bank (silent at 40 m, and a high-pass filter that grows with distance). The music
plays once, unplaced, on the music bus, 12 dB lower as in Vermintide 1.

Vermintide 2's grain sack still plays its landing sound's event, but no bank of the game has it. Wheat and Chaff's bank
has it, as in Vermintide 1: one of four recordings, with random changes. It falls off as Vermintide 2's barrel does.
"""
import argparse, os, re, struct, tempfile

import vt1_audio, vt1_bundles, wwise_adpcm, wwise_bank

HERE = os.path.dirname(os.path.abspath(__file__))
MOD = os.path.dirname(HERE)
PROJECT = os.path.join(HERE, 'level_sounds', 'level_sounds.wproj')
BANK = 'mini_missions_v1_port_%s_sounds'

# Each level here and its name in Vermintide 1's dialogue files
LEVELS = [
    ('well_watch', 'courtyard'),
    ('waterfront', 'docks'),
    ('wheat_and_chaff', 'farm'),
    ('black_powder', 'bridge'),
    ('man_the_ramparts', 'city_wall'),
]

# Each hero with lines in the levels, and Vermintide 1's bank of their lines. Vermintide 1 has none for Kruber here.
HEROES = [
    ('bright_wizard', 'wwise/English(US)/player_wizard_vo'),
    ('dwarf_ranger', 'wwise/English(US)/player_dwarf_vo'),
    ('witch_hunter', 'wwise/English(US)/player_witch_hunter_vo'),
    ('wood_elf', 'wwise/English(US)/player_wood_elf_vo'),
]

# Olesya's lines, by level. They play like the heroes' lines
FERRY_LADY = 'ferry_lady'
FERRY_LADY_BANK = 'wwise/English(US)/npc_ferry_lady'
FERRY_LADY_LINES = {
    'black_powder': ['nfl_objective_getaway_bridge_orders', 'nfl_objective_getaway_bridge_done'],
}

LINE_BUS = 'vo_player'
LINE_ATTENUATION = wwise_bank.Attenuation('vo_player', 40, 'Exp2', 40)

MUSIC = 'courtyard_time_running_out_while_getting_ready_for_skaven_attack'
MUSIC_LEVEL = 'well_watch'
MUSIC_BANK = 'wwise/level_merchant_music'
MUSIC_BUS = 'music'
# Vermintide 1 plays the music about 12 dB lower: its segment, its bus and its track each lower it
MUSIC_VOLUME = -12

SACK = 'Play_object_bag_hit_ground'
SACK_LEVEL = 'wheat_and_chaff'
SACK_BANK = 'wwise/general_props'
SACK_ATTENUATION = wwise_bank.Attenuation('props', 25, 'Linear', 0)

SOUND_EVENTS = re.compile(r'(\n(\t+)sound_events = \{([^}]*)\},)')
LOCALIZATION_STRINGS = re.compile(r'localization_strings = \{([^}]*)\}')


def sack_sound(bundle_dir, folder):
    """The grain sack's landing sound. Its files are ADPCM, so they are written to the folder for Wwise to encode."""
    wavs = {}

    for k, wem in enumerate(vt1_audio.event_takes(bundle_dir, SACK_BANK, SACK)):
        name = '%s_%d' % (SACK, k + 1)
        wavs[name] = os.path.join(folder, name + '.wav')
        wwise_adpcm.write_wav(wavs[name], wem)

    return wwise_bank.RandomSounds(SACK, wavs, 'sfx', SACK_ATTENUATION.name, volume=-8, volume_range=(-4, 0),
                                   pitch_range=(-253, 101), low_pass_range=(0, 13))


def names(block):
    return re.findall(r'"([^"]+)"', block)


def pick_lines(text, lines):
    """A dialogue file with only the rules and the dialogues of the lines, from the text of one that has more"""
    rules, dialogues = [], []

    for line in lines:
        rules.append(re.search(r'\tdefine_rule\(\{\n\t\tresponse = "%s",\n.*?\n\t\}\)\n' % line, text, re.S).group(0))
        dialogues.append(re.search(r'\t\t%s = \{\n.*?\n\t\t\}' % line, text, re.S).group(0))

    return 'return function ()\n%s\tadd_dialogues({\n%s\n\t})\nend\n' % (''.join(rules), ',\n'.join(dialogues))


def vt1_texts(bundle_dir, ids):
    """Vermintide 1's English texts of the ids. The strings resource is a version, a count, each text's 32 bit id hash
    and offset, then the texts."""
    key = (vt1_bundles.name_hash('strings'), vt1_bundles.name_hash('localization/game'))
    data = vt1_audio.read_newest(bundle_dir, {key})[key]
    offsets = {}

    for k in range(struct.unpack_from('<I', data, 4)[0]):
        id_hash, offset = struct.unpack_from('<II', data, 8 + 8 * k)
        offsets[id_hash] = offset

    texts = {}

    for text_id in ids:
        offset = offsets[vt1_bundles.name_hash32(text_id)]
        texts[text_id] = data[offset:data.index(b'\0', offset)].decode('utf8')

    return texts


def lua_string(text):
    return '"%s"' % text.replace('\\', '\\\\').replace('"', '\\"')


def main():
    parser = argparse.ArgumentParser(description='Ports the lines in the levels and Well Watch\'s music.')
    parser.add_argument('vt1_source', help='Vermintide 1\'s source code (the folder with dialogues)')
    parser.add_argument('vt1', help='Vermintide 1\'s folder (the one with bundle)')
    parser.add_argument('wwise', help='Wwise 2018.1\'s folder (the one with Authoring)')
    args = parser.parse_args()
    bundle_dir = os.path.join(args.vt1, 'bundle')

    sources = {}

    for level, vt1_level in LEVELS:
        for hero, _ in HEROES:
            path = os.path.join(args.vt1_source, 'dialogues', 'generated', '%s_%s.lua' % (hero, vt1_level))

            with open(path, encoding='utf8') as f:
                sources[(level, vt1_level, hero)] = f.read()

    with open(os.path.join(args.vt1_source, 'dialogues', 'generated', 'npcs.lua'), encoding='utf8') as f:
        npcs = f.read()

    for level, vt1_level in LEVELS:
        if level in FERRY_LADY_LINES:
            sources[(level, vt1_level, FERRY_LADY)] = pick_lines(npcs, FERRY_LADY_LINES[level])

    files = {}

    for hero, vt1_bank in HEROES + [(FERRY_LADY, FERRY_LADY_BANK)]:
        lines = sorted({line for (_, _, h), text in sources.items() if h == hero
                        for match in SOUND_EVENTS.finditer(text) for line in names(match.group(3))})
        files.update(vt1_audio.event_files(bundle_dir, vt1_bank, lines))
        print(hero, len(lines), 'lines')

    files[MUSIC] = vt1_audio.event_files(bundle_dir, MUSIC_BANK, [MUSIC])[MUSIC]

    text_ids = set()
    level_lines = {level: [] for level, _ in LEVELS}

    for (level, vt1_level, hero), text in sources.items():
        level_lines[level] += [line for match in SOUND_EVENTS.finditer(text) for line in names(match.group(3))]

        def add_durations(match):
            durations = ''.join('%s\t[%d] = %.4f,\n' % (match.group(2), k + 1, wwise_bank.duration(files[line]))
                                for k, line in enumerate(names(match.group(3))))
            return '%s\n%ssound_events_duration = {\n%s%s},' % (match.group(1), match.group(2), durations,
                                                                  match.group(2))

        ported = SOUND_EVENTS.sub(add_durations, text)
        text_ids.update(line for match in LOCALIZATION_STRINGS.finditer(text) for line in names(match.group(1)))
        source = 'npcs' if hero == FERRY_LADY else '%s_%s' % (hero, vt1_level)
        header = ('-- Vermintide 1\'s %s lines in this level (dialogues/generated/%s.lua), with each line\'s length in\n'
                  '-- seconds. tools/port_level_lines.py writes this file.\n' % (hero, source))
        path = os.path.join(MOD, 'levels', 'mini_missions_v1_port', level, 'dialogue_%s.lua' % hero)

        with open(path, 'w', encoding='utf8', newline='\n') as f:
            f.write(header + ported.replace('\r\n', '\n'))

    texts = vt1_texts(bundle_dir, text_ids)
    path = os.path.join(MOD, 'scripts', 'mods', 'mini_missions_v1_port', 'mini_missions_v1_port_level_lines.lua')

    with open(path, 'w', encoding='utf8', newline='\n') as f:
        f.write('-- The texts of the lines in the levels, from Vermintide 1. tools/port_level_lines.py writes this file.\n'
                'return {\n')

        for text_id in sorted(texts):
            f.write('\t%s = {\n\t\ten = %s,\n\t},\n' % (text_id, lua_string(texts[text_id])))

        f.write('}\n')

    print(len(texts), 'texts')

    for level, _ in LEVELS:
        sounds = [wwise_bank.Sound(line, files[line], LINE_BUS, LINE_ATTENUATION.name)
                  for line in sorted(set(level_lines[level]))]

        if level == MUSIC_LEVEL:
            sounds.append(wwise_bank.Sound(MUSIC, files[MUSIC], MUSIC_BUS, volume=MUSIC_VOLUME))

        attenuations = [LINE_ATTENUATION]

        with tempfile.TemporaryDirectory() as folder:
            if level == SACK_LEVEL:
                sounds.append(sack_sound(bundle_dir, folder))
                attenuations.append(SACK_ATTENUATION)

            path = wwise_bank.build(PROJECT, BANK % level, sounds, args.wwise, attenuations)

        print('wrote', path, os.path.getsize(path), 'bytes')


if __name__ == '__main__':
    main()
