"""Makes a Vermintide 2 sound bank in Wwise 2018.1 from Wwise Vorbis files that already exist, such as Vermintide 1's.

Wwise makes the bank from silent stand-ins of the same length, channels and rate. The script then puts the real files in
the bank in their place: in the DATA chunk, each at a multiple of 16 bytes, with their ids, offsets and sizes in the DIDX
chunk and each sound's size in HIRC.

The bank keeps its audio in it instead of streaming it. Wwise finds a stream by its id only, and the game's own streams
are all at wwise/<id> or wwise/<language>/<id>, not in a mod's folder. Streamed from a mod, sounds don't play.

The project is a copy of the inn's music project (red_moon_inn/tools/red_moon_inn_music). Each run writes its sounds,
events, bank, busses and attenuations. Each sound has an event of the same name that plays it.
"""
import os, shutil, struct, subprocess, uuid, wave
import xml.etree.ElementTree as ET

# The work units of the copied project that are written, and the conversion its sounds use
ACTOR_MIXER_UNIT = '{EE41AF4E-0A39-46DB-ADAE-080C7CF2116A}'
EVENTS_UNIT = '{CE78E516-F1DA-48FD-8469-6143BE7091AE}'
SOUNDBANKS_UNIT = '{93ED9615-8C44-497F-A4F1-D27FAE825693}'
MASTER_MIXER_UNIT = '{B6A8FDE1-7F30-4C15-93BC-D578C106ACA8}'
ATTENUATIONS_UNIT = '{421FE8BF-DD47-48C6-B22D-AF2CE05A14A7}'
MASTER_BUS = '{1514A4D8-1DA6-412A-A17E-75CA0C2149F3}'
CONVERSION = ('Vorbis Quality High', '{53A9DE0F-3F4F-4B59-8614-3F9E3C7358FC}', '{F6B2880C-85E5-47FA-A126-645B5DFD9ACC}')

# Ids of the project's objects come from their names, so each run writes the same project
NAMESPACE = uuid.UUID('FD215655-CD35-4213-AEBF-85C475C1A2AC')


class Sound:
    """A sound and the event that plays it. bus is one of the game's busses by name. attenuation is the name of one of
    the bank's attenuations, which places the sound at the unit that plays it, or None to play it unplaced. volume is
    the sound's volume in dB. wem is the sound's Wwise Vorbis file. A sound with a wav instead is encoded by Wwise.
    loop plays the whole file over and over. event is the event's name when it isn't the sound's. Sounds with the same
    event play together."""

    def __init__(self, name, wem, bus, attenuation=None, volume=0, wav=None, loop=False, event=None):
        self.name = name
        self.wem = wem
        self.bus = bus
        self.attenuation = attenuation
        self.volume = volume
        self.wav = wav
        self.loop = loop
        self.event = event or name


class RandomSounds:
    """Recordings of a sound, of which its event plays one at random. wavs is each recording's file by its name. The
    ranges are the lowest and highest random change of the volume in dB, the pitch in cents and the low-pass filter. The
    rest is as in Sound."""

    def __init__(self, name, wavs, bus, attenuation=None, volume=0, volume_range=None, pitch_range=None,
                 low_pass_range=None):
        self.name = self.event = name
        self.takes = [Sound(take, None, bus, wav=wav) for take, wav in wavs.items()]
        self.bus = bus
        self.attenuation = attenuation
        self.volume = volume
        self.volume_range = volume_range
        self.pitch_range = pitch_range
        self.low_pass_range = low_pass_range


class Attenuation:
    """An attenuation: the volume falls from 0 dB at 0 m to silence at max_distance along Wwise's curve shape, and the
    high-pass filter grows from 0 at 0 m to max_high_pass at max_distance. With volume, the volume goes through its points
    instead, each a distance in m and a volume in dB. spread is the sound's spread in percent at every distance."""

    def __init__(self, name, max_distance, shape, max_high_pass, volume=None, spread=0):
        self.name = name
        self.max_distance = max_distance
        self.shape = shape
        self.max_high_pass = max_high_pass
        self.volume = volume
        self.spread = spread


def guid(name):
    return '{%s}' % str(uuid.uuid5(NAMESPACE, name)).upper()


def fnv1(name):
    """Wwise's id of a name"""
    h = 2166136261

    for c in name.lower().encode():
        h = (h * 16777619) & 0xffffffff
        h ^= c

    return h


def sample_count(wem):
    """The number of samples in a Wwise Vorbis file's fmt chunk"""
    assert wem[12:16] == b'fmt ' and wem[20:22] == b'\xff\xff', 'not a Wwise Vorbis file'
    return struct.unpack_from('<I', wem, 20 + 0x18)[0]


def duration(wem):
    """A Wwise Vorbis file's length in seconds"""
    return sample_count(wem) / struct.unpack_from('<I', wem, 24)[0]


def write_stand_in(path, wem):
    """A silent wav of the same length, channels and rate as the Vorbis file"""
    channels, rate = struct.unpack_from('<HI', wem, 22)

    with wave.open(path, 'wb') as w:
        w.setnchannels(channels)
        w.setsampwidth(2)
        w.setframerate(rate)
        w.writeframes(b'\0' * (2 * channels * sample_count(wem)))


def work_unit(kind, unit_id, children):
    if not children:
        return ('<?xml version="1.0" encoding="utf-8"?>\n'
                '<WwiseDocument Type="WorkUnit" ID="%s" SchemaVersion="89">\n'
                '\t<%s>\n'
                '\t\t<WorkUnit Name="Default Work Unit" ID="%s" PersistMode="Standalone"/>\n'
                '\t</%s>\n'
                '</WwiseDocument>\n') % (unit_id, kind, unit_id, kind)

    return ('<?xml version="1.0" encoding="utf-8"?>\n'
            '<WwiseDocument Type="WorkUnit" ID="%s" SchemaVersion="89">\n'
            '\t<%s>\n'
            '\t\t<WorkUnit Name="Default Work Unit" ID="%s" PersistMode="Standalone">\n'
            '\t\t\t<ChildrenList>\n%s'
            '\t\t\t</ChildrenList>\n'
            '\t\t</WorkUnit>\n'
            '\t</%s>\n'
            '</WwiseDocument>\n') % (unit_id, kind, unit_id, children, kind)


def curve(name, flags, points):
    """A curve's XML: points are (x, y, shape), and the last point's shape is left out"""
    text = ('\t\t\t\t\t\t\t\t<Curve Name="" ID="%s">\n'
            '\t\t\t\t\t\t\t\t\t<PropertyList>\n'
            '\t\t\t\t\t\t\t\t\t\t<Property Name="Flags" Type="int32" Value="%d"/>\n'
            '\t\t\t\t\t\t\t\t\t</PropertyList>\n'
            '\t\t\t\t\t\t\t\t\t<PointList>\n') % (guid(name), flags)

    for k, (x, y, shape) in enumerate(points):
        last = k == len(points) - 1
        text += ('\t\t\t\t\t\t\t\t\t\t<Point>\n'
                 '\t\t\t\t\t\t\t\t\t\t\t<XPos>%g</XPos>\n'
                 '\t\t\t\t\t\t\t\t\t\t\t<YPos>%g</YPos>\n'
                 '\t\t\t\t\t\t\t\t\t\t\t<Flags>%d</Flags>\n') % (x, y, 37 if last else 5 if k == 0 else 0)

        if not last and shape != 'Linear':
            text += '\t\t\t\t\t\t\t\t\t\t\t<SegmentShape>%s</SegmentShape>\n' % shape

        text += '\t\t\t\t\t\t\t\t\t\t</Point>\n'

    return text + '\t\t\t\t\t\t\t\t\t</PointList>\n\t\t\t\t\t\t\t\t</Curve>\n'


def attenuation_xml(a):
    def usage(kind, inner):
        if inner in ('None', 'UseVolumeDry'):
            return ('\t\t\t\t\t\t<%s>\n'
                    '\t\t\t\t\t\t\t<CurveUsageInfo Platform="Linked" CurveToUse="%s"/>\n'
                    '\t\t\t\t\t\t</%s>\n') % (kind, inner, kind)

        return ('\t\t\t\t\t\t<%s>\n'
                '\t\t\t\t\t\t\t<CurveUsageInfo Platform="Linked" CurveToUse="Custom">\n%s'
                '\t\t\t\t\t\t\t</CurveUsageInfo>\n'
                '\t\t\t\t\t\t</%s>\n') % (kind, inner, kind)

    points = [(0, 0, a.shape), (a.max_distance, -200, 'Linear')]

    if a.volume:
        points = [(distance, volume, 'Linear') for distance, volume in a.volume]

    volume = curve('attenuation/%s/volume' % a.name, 3, points)
    spread = 'None'

    if a.spread:
        spread = curve('attenuation/%s/spread' % a.name, 1,
                       [(0, a.spread, 'Linear'), (a.max_distance, a.spread, 'Linear')])

    high_pass = curve('attenuation/%s/high_pass' % a.name, 1,
                      [(0, 0, 'Linear'), (a.max_distance, a.max_high_pass, 'Linear')])
    return ('\t\t\t\t<Attenuation Name="%s" ID="%s" ShortID="%d">\n'
            '\t\t\t\t\t<PropertyList>\n'
            '\t\t\t\t\t\t<Property Name="RadiusMax" Type="Real64">\n'
            '\t\t\t\t\t\t\t<ValueList>\n'
            '\t\t\t\t\t\t\t\t<Value>%g</Value>\n'
            '\t\t\t\t\t\t\t</ValueList>\n'
            '\t\t\t\t\t\t</Property>\n'
            '\t\t\t\t\t</PropertyList>\n'
            '\t\t\t\t\t<CurveUsageInfoList>\n%s%s%s%s%s%s%s'
            '\t\t\t\t\t</CurveUsageInfoList>\n'
            '\t\t\t\t</Attenuation>\n') % (
        a.name, guid('attenuation/' + a.name), fnv1('attenuation/' + a.name), a.max_distance,
        usage('VolumeDryUsage', volume), usage('VolumeWetGameUsage', 'UseVolumeDry'),
        usage('VolumeWetUserUsage', 'UseVolumeDry'), usage('LowPassFilterUsage', 'None'),
        usage('HighPassFilterUsage', high_pass), usage('SpreadUsage', spread), usage('FocusUsage', 'None'))


def source_xml(sound):
    """The XML of a sound's audio file"""
    return ('\t\t\t\t\t<ChildrenList>\n'
            '\t\t\t\t\t\t<AudioFileSource Name="{name}" ID="{source}" ShortID="{source_id}">\n'
            '\t\t\t\t\t\t\t<Language>SFX</Language>\n'
            '\t\t\t\t\t\t\t<AudioFile>{name}.wav</AudioFile>\n'
            '\t\t\t\t\t\t</AudioFileSource>\n'
            '\t\t\t\t\t</ChildrenList>\n'
            '\t\t\t\t\t<ActiveSourceList>\n'
            '\t\t\t\t\t\t<ActiveSource Name="{name}" ID="{source}" Platform="Linked"/>\n'
            '\t\t\t\t\t</ActiveSourceList>\n').format(
        name=sound.name, source=guid('source/' + sound.name), source_id=fnv1('source/' + sound.name))


def random_property(owner, name, kind, value, limits):
    """A property's XML, with a random change between the limits"""
    return ('\t\t\t\t\t\t<Property Name="%s" Type="%s">\n'
            '\t\t\t\t\t\t\t<ValueList>\n'
            '\t\t\t\t\t\t\t\t<Value>%g</Value>\n'
            '\t\t\t\t\t\t\t</ValueList>\n'
            '\t\t\t\t\t\t\t<ModifierList>\n'
            '\t\t\t\t\t\t\t\t<ModifierInfo>\n'
            '\t\t\t\t\t\t\t\t\t<Modifier Name="" ID="%s">\n'
            '\t\t\t\t\t\t\t\t\t\t<PropertyList>\n'
            '\t\t\t\t\t\t\t\t\t\t\t<Property Name="Enabled" Type="bool" Value="True"/>\n'
            '\t\t\t\t\t\t\t\t\t\t\t<Property Name="Max" Type="Real64" Value="%g"/>\n'
            '\t\t\t\t\t\t\t\t\t\t\t<Property Name="Min" Type="Real64" Value="%g"/>\n'
            '\t\t\t\t\t\t\t\t\t\t</PropertyList>\n'
            '\t\t\t\t\t\t\t\t\t</Modifier>\n'
            '\t\t\t\t\t\t\t\t</ModifierInfo>\n'
            '\t\t\t\t\t\t\t</ModifierList>\n'
            '\t\t\t\t\t\t</Property>\n') % (
        name, kind, value, guid('modifier/%s/%s' % (owner, name)), limits[1], limits[0])


def write_work_units(project_dir, bank, sounds, attenuations):
    sound_xml = inclusions = ''
    actions = {}

    for s in sounds:
        sound = guid('sound/' + s.name)
        properties = references = ''
        takes = getattr(s, 'takes', None)
        volume_range = getattr(s, 'volume_range', None)

        if s.attenuation:
            properties = ('\t\t\t\t\t\t<Property Name="3DSpatialization" Type="int16" Value="1"/>\n'
                          '\t\t\t\t\t\t<Property Name="ListenerRelativeRouting" Type="bool" Value="True"/>\n'
                          '\t\t\t\t\t\t<Property Name="OverridePositioning" Type="bool" Value="True"/>\n')

        if getattr(s, 'loop', False):
            properties += '\t\t\t\t\t\t<Property Name="IsLoopingEnabled" Type="bool" Value="True"/>\n'

        if volume_range:
            properties += random_property(s.name, 'Volume', 'Real64', s.volume, volume_range)
        elif s.volume:
            properties += ('\t\t\t\t\t\t<Property Name="Volume" Type="Real64">\n'
                           '\t\t\t\t\t\t\t<ValueList>\n'
                           '\t\t\t\t\t\t\t\t<Value>%g</Value>\n'
                           '\t\t\t\t\t\t\t</ValueList>\n'
                           '\t\t\t\t\t\t</Property>\n') % s.volume

        if takes and s.pitch_range:
            properties += random_property(s.name, 'Pitch', 'int32', 0, s.pitch_range)

        if takes and s.low_pass_range:
            properties += random_property(s.name, 'Lowpass', 'int16', 0, s.low_pass_range)

        if properties:
            properties = '\t\t\t\t\t<PropertyList>\n%s\t\t\t\t\t</PropertyList>\n' % properties

        if s.attenuation:
            references = ('\t\t\t\t\t\t<Reference Name="Attenuation">\n'
                          '\t\t\t\t\t\t\t<ObjectRef Name="%s" ID="%s" WorkUnitID="%s"/>\n'
                          '\t\t\t\t\t\t</Reference>\n') % (
                s.attenuation, guid('attenuation/' + s.attenuation), ATTENUATIONS_UNIT)

        if takes:
            children = ''.join('\t\t\t\t\t\t<Sound Name="%s" ID="%s" ShortID="%d">\n%s\t\t\t\t\t\t</Sound>\n' % (
                take.name, guid('sound/' + take.name), fnv1('sound/' + take.name), source_xml(take)) for take in takes)
            children = '\t\t\t\t\t<ChildrenList>\n%s\t\t\t\t\t</ChildrenList>\n' % children
        else:
            children = source_xml(s)

        sound_xml += ('\t\t\t\t<{kind} Name="{name}" ID="{sound}" ShortID="{sound_id}">\n'
                      '{properties}'
                      '\t\t\t\t\t<ReferenceList>\n'
                      '{references}'
                      '\t\t\t\t\t\t<Reference Name="Conversion">\n'
                      '\t\t\t\t\t\t\t<ObjectRef Name="{conversion}" ID="{conversion_id}" WorkUnitID="{conversion_unit}"/>\n'
                      '\t\t\t\t\t\t</Reference>\n'
                      '\t\t\t\t\t\t<Reference Name="OutputBus">\n'
                      '\t\t\t\t\t\t\t<ObjectRef Name="{bus}" ID="{bus_id}" WorkUnitID="{bus_unit}"/>\n'
                      '\t\t\t\t\t\t</Reference>\n'
                      '\t\t\t\t\t</ReferenceList>\n'
                      '{children}'
                      '\t\t\t\t</{kind}>\n').format(
            kind='RandomSequenceContainer' if takes else 'Sound', name=s.name, sound=sound,
            sound_id=fnv1('sound/' + s.name), children=children, properties=properties, references=references,
            conversion=CONVERSION[0], conversion_id=CONVERSION[1], conversion_unit=CONVERSION[2], bus=s.bus,
            bus_id=guid('bus/' + s.bus), bus_unit=MASTER_MIXER_UNIT)
        actions.setdefault(s.event, []).append(
                     ('\t\t\t\t\t\t<Action Name="" ID="{action}" ShortID="{action_id}">\n'
                      '\t\t\t\t\t\t\t<PropertyList>\n'
                      '\t\t\t\t\t\t\t\t<Property Name="ActionType" Type="int16" Value="1"/>\n'
                      '\t\t\t\t\t\t\t</PropertyList>\n'
                      '\t\t\t\t\t\t\t<ReferenceList>\n'
                      '\t\t\t\t\t\t\t\t<Reference Name="Target">\n'
                      '\t\t\t\t\t\t\t\t\t<ObjectRef Name="{name}" ID="{sound}" WorkUnitID="{sound_unit}"/>\n'
                      '\t\t\t\t\t\t\t\t</Reference>\n'
                      '\t\t\t\t\t\t\t</ReferenceList>\n'
                      '\t\t\t\t\t\t</Action>\n').format(
            name=s.name, action=guid('action/' + s.name), action_id=fnv1('action/' + s.name), sound=sound,
            sound_unit=ACTOR_MIXER_UNIT))

    event_xml = ''

    for event, children in actions.items():
        event_xml += ('\t\t\t\t<Event Name="%s" ID="%s">\n'
                      '\t\t\t\t\t<ChildrenList>\n%s'
                      '\t\t\t\t\t</ChildrenList>\n'
                      '\t\t\t\t</Event>\n') % (event, guid('event/' + event), ''.join(children))
        inclusions += ('\t\t\t\t\t\t<ObjectRef Name="%s" ID="%s" WorkUnitID="%s" Filter="7" Origin="Manual"/>\n'
                       % (event, guid('event/' + event), EVENTS_UNIT))

    bank_xml = ('\t\t\t\t<SoundBank Name="%s" ID="%s">\n'
                '\t\t\t\t\t<ObjectInclusionList>\n%s'
                '\t\t\t\t\t</ObjectInclusionList>\n'
                '\t\t\t\t\t<ObjectExclusionList/>\n'
                '\t\t\t\t\t<GameSyncExclusionList/>\n'
                '\t\t\t\t</SoundBank>\n') % (bank, guid('bank/' + bank), inclusions)
    bus_children = ''.join('\t\t\t\t\t\t<Bus Name="%s" ID="%s" ShortID="%d"/>\n' % (bus, guid('bus/' + bus), fnv1(bus))
                           for bus in sorted({s.bus for s in sounds}))
    busses = ('\t\t\t\t<Bus Name="Master Audio Bus" ID="%s">\n'
              '\t\t\t\t\t<ReferenceList>\n'
              '\t\t\t\t\t\t<Reference Name="AudioDevice">\n'
              '\t\t\t\t\t\t\t<ObjectRef Name="System" ID="{1B98E300-725C-48C6-822A-B657469B720F}" '
              'WorkUnitID="{624629F4-C70D-4080-855E-D2D24E329CE1}"/>\n'
              '\t\t\t\t\t\t</Reference>\n'
              '\t\t\t\t\t</ReferenceList>\n'
              '\t\t\t\t\t<ChildrenList>\n%s'
              '\t\t\t\t\t</ChildrenList>\n'
              '\t\t\t\t</Bus>\n') % (MASTER_BUS, bus_children)

    for folder, kind, unit_id, children in [
        ('Actor-Mixer Hierarchy', 'AudioObjects', ACTOR_MIXER_UNIT, sound_xml),
        ('Events', 'Events', EVENTS_UNIT, event_xml),
        ('SoundBanks', 'SoundBanks', SOUNDBANKS_UNIT, bank_xml),
        ('Master-Mixer Hierarchy', 'Busses', MASTER_MIXER_UNIT, busses),
        ('Attenuations', 'Attenuations', ATTENUATIONS_UNIT, ''.join(attenuation_xml(a) for a in attenuations)),
    ]:
        with open(os.path.join(project_dir, folder, 'Default Work Unit.wwu'), 'w', encoding='utf8', newline='\n') as f:
            f.write(work_unit(kind, unit_id, children))


def media_ids(generated):
    """The id of each sound's media in the bank, by the sound's name"""
    info = ET.parse(os.path.join(generated, 'SoundbanksInfo.xml')).getroot()
    ids = {}

    for f in info.iter('File'):
        if f.findtext('ShortName'):
            ids[os.path.splitext(f.findtext('ShortName'))[0]] = int(f.get('Id'))

    return ids


def replace_media(bank_path, media):
    """Puts other files in place of the bank's media: media is each media id's new file, or None to keep the bank's"""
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
    media = dict(media)
    index = b''
    blob = b''

    for k in range(len(ids)):
        media_id, offset, size = struct.unpack_from('<III', chunk[b'DIDX'][1], 12 * k)

        if media[media_id] is None:
            media[media_id] = chunk[b'DATA'][1][offset:offset + size]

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


def build(project_file, bank, sounds, wwise_dir, attenuations=()):
    """Makes the bank in the project's GeneratedSoundBanks/Windows and returns its path"""
    project_dir = os.path.dirname(project_file)
    originals = os.path.join(project_dir, 'Originals', 'SFX')
    generated = os.path.join(project_dir, 'GeneratedSoundBanks', 'Windows')
    os.makedirs(originals, exist_ok=True)

    files = [take for s in sounds for take in getattr(s, 'takes', [s])]

    for s in files:
        original = os.path.join(originals, s.name + '.wav')

        if s.wav:
            shutil.copyfile(s.wav, original)
        else:
            write_stand_in(original, s.wem)

    write_work_units(project_dir, bank, sounds, attenuations)
    cli = os.path.join(wwise_dir, 'Authoring', 'x64', 'Release', 'bin', 'WwiseCLI.exe')
    command = [cli, project_file, '-GenerateSoundBanks', '-Bank', bank, '-Platform', 'Windows']
    print(' '.join('"%s"' % c if ' ' in c else c for c in command), flush=True)
    subprocess.run(command, check=True, stdin=subprocess.DEVNULL)

    ids = media_ids(generated)
    path = os.path.join(generated, bank + '.bnk')
    replace_media(path, {ids[s.name]: s.wem for s in files})
    return path
