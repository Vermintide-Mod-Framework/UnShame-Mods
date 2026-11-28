"""Makes the inn's music bank, wwise/red_moon_inn/red_moon_inn_music, from a recording of the track.

The bank is made in Wwise 2018.1, the version of the game's sound engine, from the Wwise project in red_moon_inn_music. Its
sound loops and plays on the game's exploration_music bus, which the keep's music plays on and the music volume setting turns
up and down. The SDK's wwise_exporter turns the bank into the game's resources, and the bank's header then gets the version
number of the game's own banks, which the game's sound engine checks.
"""
import argparse, os, struct, subprocess, tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
MOD = os.path.dirname(HERE)
PROJECT = os.path.join(HERE, 'red_moon_inn_music', 'red_moon_inn_music.wproj')
SOURCE = os.path.join(HERE, 'red_moon_inn_music', 'Originals', 'SFX', 'red_moon_inn_saracena.wav')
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
    parser = argparse.ArgumentParser(description='Makes the inn\'s music bank from a recording of the track.')
    parser.add_argument('track', help='the recording, in any format ffmpeg reads')
    parser.add_argument('wwise', help='Wwise 2018.1\'s folder (the one with Authoring)')
    parser.add_argument('sdk', help='the Vermintide 2 SDK\'s folder')
    args = parser.parse_args()

    # Wwise imports wav only
    os.makedirs(os.path.dirname(SOURCE), exist_ok=True)
    run('ffmpeg', '-y', '-loglevel', 'error', '-i', args.track, '-c:a', 'pcm_s16le', SOURCE)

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
