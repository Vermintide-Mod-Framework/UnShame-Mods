"""Makes the inn's rooftop rain bank, wwise/red_moon_inn/red_moon_inn_rain, from the game's own rooftop rain.

The game's rooftop rain (Play_emitter_rain_on_roof_hub, in level_sound_share) plays one of three rain loops from a random
container. In the keep's interior sound state the loops are filtered, and in the inn they are quiet. This bank has a copy of
that container and its three loops, with the same audio, settings and filters, but louder, and an event that plays it. The audio
stays in level_sound_share, which the inn loads with the keep's packages: a sound finds its audio in any bank that is loaded.

The bank is written by hand, as the Unreal Tournament mod's are, from the objects of the game's bank. They are in the format
of the game's Wwise version (2018.1). The copied container has no parent: it gets the output bus that the original gets from
its parents, emitter. The bank's header has the version number of the game's own banks.
"""
import argparse, os, struct

HERE = os.path.dirname(os.path.abspath(__file__))
MOD = os.path.dirname(HERE)
# A folder of its own: the SDK's wwise_exporter removes what it didn't make from the folder of the music bank
WWISE_PATH = 'wwise/red_moon_inn_rain'
BANK = 'red_moon_inn_rain'
EVENT = 'Play_red_moon_inn_rain_on_roof'

# How much louder than the game's rain the copy is, in dB
GAIN = 9.0

# The game's objects: the random container of the rain loops, and the loops
CONTAINER = 0x02a4a63e
LOOPS = [0x0c54e02b, 0x171e6187, 0x31b93c05]
# The bus the original gets from its parents
OUTPUT_BUS = 'emitter'

# Where things are in the objects. A container: its id, then whether it overrides its parent's effects, its effects' count and
# whether it overrides its parent's attachments, then its output bus and its parent. A sound: its id and its source (the
# plugin, the stream type, the audio's id, its size and flags), then the same, then its properties: their count, their ids,
# then a value of 4 bytes for each.
CONTAINER_BUS = 7
SOUND_BUS = 21
SOUND_PROPS = 30
PROP_VOLUME = 0x00

# The version number in the header of the game's banks, and the language of a bank without voices
GAME_BANK_VERSION = 0x9211bc28
LANGUAGE_SFX = 0x17705d3e


def fnv1(name):
    h = 2166136261
    for c in name.lower().encode():
        h = (h * 16777619) & 0xffffffff
        h ^= c
    return h


def game_objects(path):
    """The objects of a bank of the game, for Windows: {id: (type, data)}."""
    data = open(path, 'rb').read()
    start = data.find(b'win32\0')
    hirc = data.find(b'HIRC', start)
    count = struct.unpack_from('<I', data, hirc + 8)[0]
    pos = hirc + 12
    objects = {}

    for _ in range(count):
        kind, length = struct.unpack_from('<BI', data, pos)
        body = data[pos + 5:pos + 5 + length]
        objects[struct.unpack_from('<I', body)[0]] = (kind, body)
        pos += 5 + length

    return objects


def with_ids(body, ids):
    """The object with the ids in it changed: {old: new}."""
    body = bytearray(body)

    for old, new in ids.items():
        old_bytes, new_bytes = struct.pack('<I', old), struct.pack('<I', new)
        at = body.find(old_bytes)

        while at >= 0:
            body[at:at + 4] = new_bytes
            at = body.find(old_bytes, at + 4)

    return bytes(body)


def louder(body):
    count = body[SOUND_PROPS]
    ids = list(body[SOUND_PROPS + 1:SOUND_PROPS + 1 + count])
    at = SOUND_PROPS + 1 + count + 4 * ids.index(PROP_VOLUME)
    volume = struct.unpack_from('<f', body, at)[0]
    return body[:at] + struct.pack('<f', volume + GAIN) + body[at + 4:], volume


def main():
    parser = argparse.ArgumentParser(description='Makes the inn\'s rooftop rain bank from the game\'s.')
    parser.add_argument('content', help='the Modding Tools Content\'s content folder')
    args = parser.parse_args()

    objects = game_objects(os.path.join(args.content, 'wwise', 'level_sound_share.wwise_bank'))
    container_id = fnv1(BANK + '_container')
    ids = {CONTAINER: container_id}

    for index, loop in enumerate(LOOPS):
        ids[loop] = fnv1('%s_loop_%d' % (BANK, index + 1))

    hirc = []

    for loop in LOOPS:
        kind, body = objects[loop]
        assert kind == 2 and struct.unpack_from('<I', body, SOUND_BUS + 4)[0] == CONTAINER, 'the loop is not a sound of the container'
        body, volume = louder(with_ids(body, ids))
        hirc.append((2, body))
        print('loop %08x: volume %g dB, now %g dB' % (loop, volume, volume + GAIN))

    kind, body = objects[CONTAINER]
    assert kind == 5, 'the container is not a random container'
    body = bytearray(with_ids(body, ids))
    body[CONTAINER_BUS:CONTAINER_BUS + 8] = struct.pack('<II', fnv1(OUTPUT_BUS), 0)
    hirc.append((5, bytes(body)))

    # The action that plays the container (Play is 0x0403), and the event
    bank_id = fnv1(BANK)
    action_id = fnv1(BANK + '_action')
    hirc.append((3, struct.pack('<I', action_id) + b'\x03\x04' + struct.pack('<I', container_id) + b'\x00\x00\x00\x04'
                 + struct.pack('<I', bank_id)))
    hirc.append((4, struct.pack('<I', fnv1(EVENT)) + b'\x01' + struct.pack('<I', action_id)))

    data = struct.pack('<I', len(hirc)) + b''.join(struct.pack('<BI', kind, len(body)) + body for kind, body in hirc)
    header = struct.pack('<IIIHHI', GAME_BANK_VERSION, bank_id, LANGUAGE_SFX, 0, 0, 0)
    bank = b'BKHD' + struct.pack('<I', len(header)) + header + b'HIRC' + struct.pack('<I', len(data)) + data

    out = os.path.join(MOD, *WWISE_PATH.split('/'))
    os.makedirs(out, exist_ok=True)
    name = WWISE_PATH + '/' + BANK

    # The source the SDK compiles into the wwise_bank resource: a version, then a record for each platform (its name in 32
    # bytes, the length of the bank, the bank)
    with open(os.path.join(out, BANK + '.wwise_bank'), 'wb') as f:
        f.write(struct.pack('<I', 1) + b'win32'.ljust(32, b'\0') + struct.pack('<Q', len(bank)) + bank)

    # What the engine knows of the event: the original's reach, and it loops until it is stopped. The editor looks events
    # up in the list of each bank's events. Written in the same layout as the SDK's exporter.
    with open(os.path.join(out, BANK + '.wwise_metadata'), 'w', newline='\n') as f:
        f.write('aux_buses = [\n]\nbanks = {\n\t%s = {\n\t\tevents = [\n\t\t\t"%s"\n\t\t]\n\t}\n}\nbuses = [\n]\n'
                'events = {\n\t%s = {\n\t\tattenuation_max = 15\n\t\tduration_max = 0\n\t\tduration_min = 0\n'
                '\t\tduration_type = "Infinite"\n\t\tpositioning = "3D"\n\t}\n}\nparameters = [\n]\nstate_groups = {\n}\n'
                'switch_groups = {\n}\ntriggers = [\n]\n' % (BANK, EVENT, EVENT))

    with open(os.path.join(out, BANK + '.wwise_bank_metadata'), 'w', newline='\n') as f:
        f.write('events = [\n\t"%s"\n]' % EVENT)

    with open(os.path.join(out, BANK + '.wwise_dep'), 'w', newline='\n') as f:
        f.write('win32 = {\n\tbanks = [\n\t\t"%s"\n\t]\n\tstreams = [\n\t]\n\tmetadata = "%s"\n}\n' % (name, name))

    print('wrote', name, len(bank), 'bytes, event', EVENT)


if __name__ == '__main__':
    main()
