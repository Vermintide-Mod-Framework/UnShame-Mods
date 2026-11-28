"""Makes the inn's music bank, wwise/red_moon_inn/red_moon_inn_music, from Vermintide 1's soundtrack.

Vermintide 1's inn plays its music from a playlist that picks a track at random each time one ends, never the same one twice
in a row. Which tracks depends on the act. Once the game is finished, they are all eleven of its inn tracks. Six of them are
on the soundtrack. The bank's event plays those six the same way, from a random container, at -12 dB as the game's playlist
does, each with the game's fades and the silence after it.

The bank is made in Wwise 2018.1, the version of the game's sound engine, from the Wwise project in red_moon_inn_music. Its
music plays on the game's exploration_music bus, which the keep's music plays on and the music volume setting turns up and
down. The SDK's wwise_exporter turns the bank into the game's resources, and the bank's header then gets the version number
of the game's own banks, which the game's sound engine checks.
"""
import argparse, math, os, struct, subprocess, tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
MOD = os.path.dirname(HERE)
PROJECT = os.path.join(HERE, 'red_moon_inn_music', 'red_moon_inn_music.wproj')
ORIGINALS = os.path.join(HERE, 'red_moon_inn_music', 'Originals', 'SFX')

# The soundtrack's files, in its folder, and the sounds of the project that play them. They are the tracks of the game whose
# length is the same to a hundredth of a second, and Elegy 2, which is 0.05 seconds longer.
#
# The game plays each track as a clip in a music segment, and the next one at the end of the segment. Each sound here is made
# the same way, from the game's music bank, in seconds: the segment's length, when the clip starts, the clip's length (a clip
# longer than its track plays the track again), how long it fades in, and when it starts fading out. The rest of the segment
# is silence. The game's fades are sine curves.
TRACKS = [
    ('4. Bonus Music/4.03 Red Moon Inn 1.wav', 'red_moon_inn_1', 109.64, 0, 72.0, 13.181, 60.285),
    ('4. Bonus Music/4.04 Red Moon Inn 2.wav', 'red_moon_inn_2', 86.0, 0, 49.0, 0, 46.976),
    ('4. Bonus Music/4.05 Red Moon Inn 3.wav', 'red_moon_inn_3', 141.5, 0, 101.5, 0, 100.798),
    ('4. Bonus Music/4.06 Red Moon Inn 4.wav', 'red_moon_inn_4', 82.48, 0, 52.18, 0, 50.239),
    ('4. Bonus Music/4.07 Red Moon Inn 5.wav', 'red_moon_inn_5', 88.0, 0, 75.181, 0, 73.058),
    ('4. Bonus Music/4.09 Elegy 2.mp3', 'elegy_2', 104.14, 19.97, 59.669, 0, None),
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
    # (no input: the exporter waits for a key when it finds files it didn't make)
    subprocess.run(command, check=True, stdin=subprocess.DEVNULL)


def main():
    parser = argparse.ArgumentParser(description='Makes the inn\'s music bank from Vermintide 1\'s soundtrack.')
    parser.add_argument('soundtrack', help='the soundtrack\'s folder, the Collector\'s Edition\'s "Vermintide Soundtrack"')
    parser.add_argument('wwise', help='Wwise 2018.1\'s folder (the one with Authoring)')
    parser.add_argument('sdk', help='the Vermintide 2 SDK\'s folder')
    args = parser.parse_args()

    # Wwise imports wav only, of 16 bits
    os.makedirs(ORIGINALS, exist_ok=True)

    for track, sound, segment, start, length, fade_in, fade_out in TRACKS:
        filters = ['atrim=0:%g' % length]

        if fade_in:
            filters.append('afade=t=in:st=0:d=%g:curve=qsin' % fade_in)

        if fade_out is not None:
            filters.append('afade=t=out:st=%g:d=%g:curve=qsin' % (fade_out, length - fade_out))

        filters += ['adelay=%d:all=1' % round(start * 1000), 'apad=whole_dur=%g' % segment, 'atrim=0:%g' % segment]
        # The track plays as many more times as the clip needs (ffmpeg doesn't end with an mp3 looped for ever)
        path = os.path.join(args.soundtrack, track)
        duration = float(subprocess.run(['ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', path],
                                        check=True, capture_output=True, text=True).stdout)
        loops = math.ceil(length / duration) - 1
        run('ffmpeg', '-y', '-loglevel', 'error', '-stream_loop', str(loops), '-i', path, '-af', ','.join(filters),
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
