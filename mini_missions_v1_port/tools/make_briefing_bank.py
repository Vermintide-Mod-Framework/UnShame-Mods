"""Makes the briefings bank, tools/briefings/GeneratedSoundBanks/Windows/mini_missions_v1_port_briefings.bnk, from
Lohner's briefings on Vermintide 1's loading screens. Add it to the mod with vmb add soundbank afterwards.

Vermintide 1 has the lines in its wwise/English(US)/npc_innkeeper bank. Each of the events plays one streamed sound. The
streams are Wwise Vorbis files with the same header as Vermintide 2's own, so they are used as they are. Wwise 2018.1
makes the bank from silent stand-ins of the same length, and the script then puts Vermintide 1's files in the bank in
their place.

The bank keeps the lines in it instead of streaming them. Wwise finds a stream by its id only, and the game's own streams
are all at wwise/<id> or wwise/<language>/<id>, not in a mod's folder. Streamed from the mod, the lines didn't play.

The script writes the project's sounds, events, bank and bus from LINES. The sounds play on the game's npc_vo bus.
"""
import argparse, os, struct, subprocess, sys, uuid, wave
import xml.etree.ElementTree as ET

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'red_moon_inn', 'tools'))
import vt1_bundles

PROJECT_DIR = os.path.join(HERE, 'briefings')
PROJECT = os.path.join(PROJECT_DIR, 'briefings.wproj')
ORIGINALS = os.path.join(PROJECT_DIR, 'Originals', 'SFX')
GENERATED = os.path.join(PROJECT_DIR, 'GeneratedSoundBanks', 'Windows')
BANK = 'mini_missions_v1_port_briefings'
BUS = 'npc_vo'

# Each event and the id of the stream its sound plays in Vermintide 1's npc_innkeeper bank. These are the lines Vermintide
# 1's level settings list for the five levels.
LINES = [
    ('nik_loading_screen_courtyard_01', 922581565),
    ('nik_loading_screen_docks_01', 578191033),
    ('nik_loading_screen_docks_02', 638513742),
    ('nik_loading_screen_farm_01', 458414303),
    ('nik_loading_screen_farm_02', 793983733),
    ('nik_loading_screen_bridge_01', 923955313),
    ('nik_loading_screen_bridge_02', 198881635),
    ('nik_loading_screen_bridge_03', 999298448),
    ('nik_loading_screen_bridge_04', 886800143),
    ('nik_loading_screen_city_wall_01', 64398260),
    ('nik_loading_screen_city_wall_02', 178957215),
]

# The Vermintide 1 bundle with the npc_innkeeper bank and its streams. Its patches have newer versions of them.
VT1_BUNDLE = 'ab6453ed0d177bce'

# The work units of the copied project that the script writes, and the conversion its sounds use
ACTOR_MIXER_UNIT = '{EE41AF4E-0A39-46DB-ADAE-080C7CF2116A}'
EVENTS_UNIT = '{CE78E516-F1DA-48FD-8469-6143BE7091AE}'
SOUNDBANKS_UNIT = '{93ED9615-8C44-497F-A4F1-D27FAE825693}'
MASTER_MIXER_UNIT = '{B6A8FDE1-7F30-4C15-93BC-D578C106ACA8}'
MASTER_BUS = '{1514A4D8-1DA6-412A-A17E-75CA0C2149F3}'
CONVERSION = ('Vorbis Quality High', '{53A9DE0F-3F4F-4B59-8614-3F9E3C7358FC}', '{F6B2880C-85E5-47FA-A126-645B5DFD9ACC}')

# Ids of the project's objects come from their names, so each run writes the same project
NAMESPACE = uuid.UUID('FD215655-CD35-4213-AEBF-85C475C1A2AC')


def guid(name):
    return '{%s}' % str(uuid.uuid5(NAMESPACE, name)).upper()


def fnv1(name):
    """Wwise's id of a name"""
    h = 2166136261

    for c in name.lower().encode():
        h = (h * 16777619) & 0xffffffff
        h ^= c

    return h


def run(*command):
    print(' '.join('"%s"' % c if ' ' in c else c for c in command), flush=True)
    subprocess.run(command, check=True, stdin=subprocess.DEVNULL)


def vt1_streams(bundle_dir):
    """Each line's stream file, from the newest file of the bundle that has it"""
    wanted = {vt1_bundles.name_hash('wwise/English(US)/%d' % stream): event for event, stream in LINES}
    stream_type = vt1_bundles.name_hash('wwise_stream')
    found = {}

    for path in reversed(vt1_bundles.bundle_files(bundle_dir, VT1_BUNDLE)):
        data = b''.join(vt1_bundles.chunks(path))
        count = struct.unpack_from('<I', data, 0)[0]
        pos = 0x104 + vt1_bundles._table_entry_size(data, count) * count

        for _ in range(count):
            type_hash, name, variant_count, stream_offset = struct.unpack_from('<QQII', data, pos)
            pos += 24
            variants = [struct.unpack_from('<III', data, pos + 12 * k) for k in range(variant_count)]
            pos += 12 * variant_count + sum(size for _, size, _ in variants)

            if type_hash == stream_type and name in wanted and wanted[name] not in found:
                with open(path + '.stream', 'rb') as f:
                    f.seek(stream_offset)
                    found[wanted[name]] = f.read(variants[0][2])

    missing = [event for event, _ in LINES if event not in found]
    assert not missing, 'not in the bundle: %s' % missing
    return found


def sample_count(wem):
    """The number of samples in a Wwise Vorbis file's fmt chunk"""
    assert wem[12:16] == b'fmt ' and wem[20:22] == b'\xff\xff', 'not a Wwise Vorbis file'
    return struct.unpack_from('<I', wem, 20 + 0x18)[0]


def write_stand_in(path, wem):
    """A silent wav of the same length, channels and rate as the Vorbis file"""
    channels, rate = struct.unpack_from('<HI', wem, 22)

    with wave.open(path, 'wb') as w:
        w.setnchannels(channels)
        w.setsampwidth(2)
        w.setframerate(rate)
        w.writeframes(b'\0' * (2 * channels * sample_count(wem)))


def work_unit(kind, unit_id, children):
    return ('<?xml version="1.0" encoding="utf-8"?>\n'
            '<WwiseDocument Type="WorkUnit" ID="%s" SchemaVersion="89">\n'
            '\t<%s>\n'
            '\t\t<WorkUnit Name="Default Work Unit" ID="%s" PersistMode="Standalone">\n'
            '\t\t\t<ChildrenList>\n%s'
            '\t\t\t</ChildrenList>\n'
            '\t\t</WorkUnit>\n'
            '\t</%s>\n'
            '</WwiseDocument>\n') % (unit_id, kind, unit_id, children, kind)


def write_work_units():
    sounds = events = inclusions = ''

    for event, _ in LINES:
        sound = guid('sound/' + event)
        source = guid('source/' + event)
        sounds += ('\t\t\t\t<Sound Name="{event}" ID="{sound}" ShortID="{sound_id}">\n'
                   '\t\t\t\t\t<ReferenceList>\n'
                   '\t\t\t\t\t\t<Reference Name="Conversion">\n'
                   '\t\t\t\t\t\t\t<ObjectRef Name="{conversion}" ID="{conversion_id}" WorkUnitID="{conversion_unit}"/>\n'
                   '\t\t\t\t\t\t</Reference>\n'
                   '\t\t\t\t\t\t<Reference Name="OutputBus">\n'
                   '\t\t\t\t\t\t\t<ObjectRef Name="{bus}" ID="{bus_id}" WorkUnitID="{bus_unit}"/>\n'
                   '\t\t\t\t\t\t</Reference>\n'
                   '\t\t\t\t\t</ReferenceList>\n'
                   '\t\t\t\t\t<ChildrenList>\n'
                   '\t\t\t\t\t\t<AudioFileSource Name="{event}" ID="{source}" ShortID="{source_id}">\n'
                   '\t\t\t\t\t\t\t<Language>SFX</Language>\n'
                   '\t\t\t\t\t\t\t<AudioFile>{event}.wav</AudioFile>\n'
                   '\t\t\t\t\t\t</AudioFileSource>\n'
                   '\t\t\t\t\t</ChildrenList>\n'
                   '\t\t\t\t\t<ActiveSourceList>\n'
                   '\t\t\t\t\t\t<ActiveSource Name="{event}" ID="{source}" Platform="Linked"/>\n'
                   '\t\t\t\t\t</ActiveSourceList>\n'
                   '\t\t\t\t</Sound>\n').format(
            event=event, sound=sound, sound_id=fnv1('sound/' + event), source=source,
            source_id=fnv1('source/' + event), conversion=CONVERSION[0], conversion_id=CONVERSION[1],
            conversion_unit=CONVERSION[2], bus=BUS, bus_id=guid('bus/' + BUS), bus_unit=MASTER_MIXER_UNIT)
        events += ('\t\t\t\t<Event Name="{event}" ID="{event_guid}">\n'
                   '\t\t\t\t\t<ChildrenList>\n'
                   '\t\t\t\t\t\t<Action Name="" ID="{action}" ShortID="{action_id}">\n'
                   '\t\t\t\t\t\t\t<PropertyList>\n'
                   '\t\t\t\t\t\t\t\t<Property Name="ActionType" Type="int16" Value="1"/>\n'
                   '\t\t\t\t\t\t\t</PropertyList>\n'
                   '\t\t\t\t\t\t\t<ReferenceList>\n'
                   '\t\t\t\t\t\t\t\t<Reference Name="Target">\n'
                   '\t\t\t\t\t\t\t\t\t<ObjectRef Name="{event}" ID="{sound}" WorkUnitID="{sound_unit}"/>\n'
                   '\t\t\t\t\t\t\t\t</Reference>\n'
                   '\t\t\t\t\t\t\t</ReferenceList>\n'
                   '\t\t\t\t\t\t</Action>\n'
                   '\t\t\t\t\t</ChildrenList>\n'
                   '\t\t\t\t</Event>\n').format(
            event=event, event_guid=guid('event/' + event), action=guid('action/' + event),
            action_id=fnv1('action/' + event), sound=sound, sound_unit=ACTOR_MIXER_UNIT)
        inclusions += ('\t\t\t\t\t\t<ObjectRef Name="%s" ID="%s" WorkUnitID="%s" Filter="7" Origin="Manual"/>\n'
                       % (event, guid('event/' + event), EVENTS_UNIT))

    bank = ('\t\t\t\t<SoundBank Name="%s" ID="%s">\n'
            '\t\t\t\t\t<ObjectInclusionList>\n%s'
            '\t\t\t\t\t</ObjectInclusionList>\n'
            '\t\t\t\t\t<ObjectExclusionList/>\n'
            '\t\t\t\t\t<GameSyncExclusionList/>\n'
            '\t\t\t\t</SoundBank>\n') % (BANK, guid('bank/' + BANK), inclusions)
    busses = ('\t\t\t\t<Bus Name="Master Audio Bus" ID="%s">\n'
              '\t\t\t\t\t<ReferenceList>\n'
              '\t\t\t\t\t\t<Reference Name="AudioDevice">\n'
              '\t\t\t\t\t\t\t<ObjectRef Name="System" ID="{1B98E300-725C-48C6-822A-B657469B720F}" '
              'WorkUnitID="{624629F4-C70D-4080-855E-D2D24E329CE1}"/>\n'
              '\t\t\t\t\t\t</Reference>\n'
              '\t\t\t\t\t</ReferenceList>\n'
              '\t\t\t\t\t<ChildrenList>\n'
              '\t\t\t\t\t\t<Bus Name="%s" ID="%s" ShortID="%d"/>\n'
              '\t\t\t\t\t</ChildrenList>\n'
              '\t\t\t\t</Bus>\n') % (MASTER_BUS, BUS, guid('bus/' + BUS), fnv1(BUS))

    for folder, kind, unit_id, children in [
        ('Actor-Mixer Hierarchy', 'AudioObjects', ACTOR_MIXER_UNIT, sounds),
        ('Events', 'Events', EVENTS_UNIT, events),
        ('SoundBanks', 'SoundBanks', SOUNDBANKS_UNIT, bank),
        ('Master-Mixer Hierarchy', 'Busses', MASTER_MIXER_UNIT, busses),
    ]:
        with open(os.path.join(PROJECT_DIR, folder, 'Default Work Unit.wwu'), 'w', encoding='utf8', newline='\n') as f:
            f.write(work_unit(kind, unit_id, children))


def media_ids():
    """The id of each sound's media in the bank, by the sound's name"""
    info = ET.parse(os.path.join(GENERATED, 'SoundbanksInfo.xml')).getroot()
    ids = {}

    for f in info.iter('File'):
        if f.findtext('ShortName'):
            ids[os.path.splitext(f.findtext('ShortName'))[0]] = int(f.get('Id'))

    return ids


def replace_media(bank_path, media):
    """Puts other files in place of the bank's media: media is each media id's new file. The DATA chunk has each file at
    a multiple of 16 bytes, the DIDX chunk has each one's id, offset and size, and each sound in HIRC has its file's
    size."""
    with open(bank_path, 'rb') as f:
        data = f.read()

    chunks = []
    pos = 0

    while pos + 8 <= len(data):
        tag, size = data[pos:pos + 4], struct.unpack_from('<I', data, pos + 4)[0]
        chunks.append([tag, data[pos + 8:pos + 8 + size]])
        pos += 8 + size

    chunk = {c[0]: c for c in chunks}
    ids = [struct.unpack_from('<I', chunk[b'DIDX'][1], 12 * k)[0] for k in range(len(chunk[b'DIDX'][1]) // 12)]
    assert sorted(ids) == sorted(media), 'the bank has other media than the ones to put in'
    index = b''
    blob = b''

    for media_id in ids:
        blob += b'\0' * (-len(blob) % 16)
        index += struct.pack('<III', media_id, len(blob), len(media[media_id]))
        blob += media[media_id]

    chunk[b'DIDX'][1] = index
    chunk[b'DATA'][1] = blob

    # Each sound starts with its plugin, its stream type, its media id and its media's size
    hirc = bytearray(chunk[b'HIRC'][1])
    pos = 4

    for _ in range(struct.unpack_from('<I', hirc, 0)[0]):
        object_type, size = struct.unpack_from('<BI', hirc, pos)

        if object_type == 2:
            stream_type, media_id = struct.unpack_from('<BI', hirc, pos + 9 + 4)
            assert stream_type == 0 and media_id in media, 'a sound that does not play media in the bank'
            struct.pack_into('<I', hirc, pos + 9 + 9, len(media[media_id]))

        pos += 5 + size

    chunk[b'HIRC'][1] = bytes(hirc)

    with open(bank_path, 'wb') as f:
        for tag, body in chunks:
            f.write(tag + struct.pack('<I', len(body)) + body)


def main():
    parser = argparse.ArgumentParser(description='Makes the briefings bank from Vermintide 1\'s loading screen lines.')
    parser.add_argument('vt1', help='Vermintide 1\'s folder (the one with bundle)')
    parser.add_argument('wwise', help='Wwise 2018.1\'s folder (the one with Authoring)')
    args = parser.parse_args()

    streams = vt1_streams(os.path.join(args.vt1, 'bundle'))
    os.makedirs(ORIGINALS, exist_ok=True)

    for event, _ in LINES:
        write_stand_in(os.path.join(ORIGINALS, event + '.wav'), streams[event])

    write_work_units()
    cli = os.path.join(args.wwise, 'Authoring', 'x64', 'Release', 'bin', 'WwiseCLI.exe')
    run(cli, PROJECT, '-GenerateSoundBanks', '-Bank', BANK, '-Platform', 'Windows')

    ids = media_ids()
    bank = os.path.join(GENERATED, BANK + '.bnk')
    replace_media(bank, {ids[event]: streams[event] for event, _ in LINES})
    print('wrote', bank, 'with Vermintide 1\'s lines,', os.path.getsize(bank), 'bytes')


if __name__ == '__main__':
    main()
