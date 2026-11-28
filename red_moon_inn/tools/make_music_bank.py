"""Makes the inn's music bank, wwise/red_moon_inn/red_moon_inn_music, from Vermintide 1's soundtrack.

Vermintide 1's inn plays its music from a playlist that picks a track at random each time one ends, never the same one twice
in a row. Which tracks depends on the act. Once the game is finished, they are all eleven of its inn tracks. Six of them are
on the soundtrack. The bank's event plays those six the same way, from a random container, at -12 dB as the game's playlist
does.

The bank is made in Wwise 2018.1, the version of the game's sound engine, from the Wwise project in red_moon_inn_music. Its
music plays on the game's exploration_music bus, which the keep's music plays on and the music volume setting turns up and
down. The SDK's wwise_exporter turns the bank into the game's resources, and the bank's header then gets the version number
of the game's own banks, which the game's sound engine checks.
"""
import argparse, os, struct, subprocess, tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
MOD = os.path.dirname(HERE)
PROJECT = os.path.join(HERE, 'red_moon_inn_music', 'red_moon_inn_music.wproj')
ORIGINALS = os.path.join(HERE, 'red_moon_inn_music', 'Originals', 'SFX')

# The soundtrack's files, in its folder, the sounds of the project that play them, and the length of the game's music segment
# for each, in seconds. They are the tracks of the game whose length is the same to a hundredth of a second, and Elegy 2, which
# is 0.05 seconds longer. The game plays the next track at the end of the segment, which is longer than the track, so a track
# is followed by silence. Here each track is padded with silence to its segment's length.
TRACKS = [
    ('4. Bonus Music/4.03 Red Moon Inn 1.wav', 'red_moon_inn_1', 109.64),
    ('4. Bonus Music/4.04 Red Moon Inn 2.wav', 'red_moon_inn_2', 86.0),
    ('4. Bonus Music/4.05 Red Moon Inn 3.wav', 'red_moon_inn_3', 141.5),
    ('4. Bonus Music/4.06 Red Moon Inn 4.wav', 'red_moon_inn_4', 82.48),
    ('4. Bonus Music/4.07 Red Moon Inn 5.wav', 'red_moon_inn_5', 88.0),
    ('4. Bonus Music/4.09 Elegy 2.mp3', 'elegy_2', 104.14),
]

GENERATED = os.path.join(HERE, 'red_moon_inn_music', 'GeneratedSoundBanks', 'Windows')
BANK = 'red_moon_inn_music'
# Where the bank's resources go in the mod
WWISE_PATH = 'wwise/red_moon_inn'

# The version number in the header of the game's banks, and where it is in a .wwise_bank: after the resource's header
# (a version, the platform's name in 32 bytes, the bank's length) and the bank's BKHD tag and length
GAME_BANK_VERSION = bytes.fromhex('28bc1192')
RESOURCE_HEADER = 44
VERSION_OFFSET = RESOURCE_HEADER + 8


def run(*command):
    print(' '.join('"%s"' % c if ' ' in c else c for c in command), flush=True)
    subprocess.run(command, check=True)


def main():
    parser = argparse.ArgumentParser(description='Makes the inn\'s music bank from Vermintide 1\'s soundtrack.')
    parser.add_argument('soundtrack', help='the soundtrack\'s folder, the Collector\'s Edition\'s "Vermintide Soundtrack"')
    parser.add_argument('wwise', help='Wwise 2018.1\'s folder (the one with Authoring)')
    parser.add_argument('sdk', help='the Vermintide 2 SDK\'s folder')
    args = parser.parse_args()

    # Wwise imports wav only, of 16 bits
    os.makedirs(ORIGINALS, exist_ok=True)

    for track, sound, segment in TRACKS:
        run('ffmpeg', '-y', '-loglevel', 'error', '-i', os.path.join(args.soundtrack, track), '-af', 'apad=whole_dur=%g' % segment,
            '-c:a', 'pcm_s16le', os.path.join(ORIGINALS, sound + '.wav'))

    cli = os.path.join(args.wwise, 'Authoring', 'x64', 'Release', 'bin', 'WwiseCLI.exe')
    run(cli, PROJECT, '-GenerateSoundBanks', '-Bank', BANK, '-Platform', 'Windows')

    out = os.path.join(MOD, *WWISE_PATH.split('/'))
    os.makedirs(out, exist_ok=True)
    exporter = os.path.join(args.sdk, 'sdk', 'tools', 'wwise', 'wwise_exporter.exe')

    with tempfile.TemporaryDirectory() as temp:
        banks = os.path.join(temp, 'banks.txt')

        with open(banks, 'w') as f:
            f.write(BANK + '\n')

        run(exporter, 'Windows', GENERATED, MOD, WWISE_PATH, banks)

    # The exporter leaves the event's duration type empty, and the game's compiler needs one: the sound loops
    metadata = os.path.join(out, 'project.wwise_metadata')

    with open(metadata, encoding='utf8') as f:
        text = f.read()

    assert text.count('duration_type = null') == 1, 'the duration type is not where it is expected'

    with open(metadata, 'w', encoding='utf8', newline='\n') as f:
        f.write(text.replace('duration_type = null', 'duration_type = "Infinite"'))

    path = os.path.join(out, BANK + '.wwise_bank')

    with open(path, 'r+b') as f:
        data = f.read(VERSION_OFFSET)
        assert data[RESOURCE_HEADER:RESOURCE_HEADER + 4] == b'BKHD', 'no bank header where it is expected'
        f.seek(VERSION_OFFSET)
        f.write(GAME_BANK_VERSION)

    print('wrote', path, os.path.getsize(path), 'bytes')


if __name__ == '__main__':
    main()
