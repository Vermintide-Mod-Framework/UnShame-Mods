"""Reads the audio of Vermintide 1's Wwise events from its bundles (<game dir>/bundle).

A bank is a wwise_bank resource, by its name (such as wwise/English(US)/player_wizard_vo). An event plays sounds through
its actions. A sound's file is in the bank's DATA chunk if it's embedded, or a wwise_stream resource named
wwise/English(US)/<id> or wwise/<id> if it's streamed. The files are Wwise Vorbis, with the same header as Vermintide 2's.

The bundles hold names as hashes. Each bundle's table lists its resources, and the last patch of a bundle that has a
resource has its newest version. The resource itself gives the offset of its data in the bundle's .stream file.
"""
import os, re, struct, sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'red_moon_inn', 'tools'))
import vt1_bundles

PLAY = 0x0403
SOUND, ACTION, EVENT, RANDOM_SEQUENCE, MUSIC_SEGMENT, MUSIC_TRACK = 2, 3, 4, 5, 10, 11


def _patch_number(path):
    match = re.search(r'\.patch_(\d+)$', path)
    return int(match.group(1)) if match else 0


def _table(path):
    """(type hash, name hash) of each resource in a bundle's table, from its first chunks only"""
    data = b''

    for chunk in vt1_bundles.chunks(path):
        data += chunk
        count = struct.unpack_from('<I', data, 0)[0]

        if len(data) >= 0x104 + 24 * count + 16:
            break

    size = vt1_bundles._table_entry_size(data, count)
    return [struct.unpack_from('<QQ', data, 0x104 + size * k) for k in range(count)]


def find(bundle_dir, wanted):
    """The bundle files whose tables list each of the wanted (type hash, name hash), newest patches first"""
    found = {}

    for f in os.listdir(bundle_dir):
        if f.endswith('.stream') or ('.' in f and '.patch_' not in f):
            continue

        path = os.path.join(bundle_dir, f)

        try:
            entries = _table(path)
        except (ValueError, struct.error, IndexError):
            continue

        for entry in entries:
            if entry in wanted:
                found.setdefault(entry, []).append(path)

    for paths in found.values():
        paths.sort(key=_patch_number, reverse=True)

    return found


def read_newest(bundle_dir, wanted):
    """The data of each of the wanted (type hash, name hash), from the newest file that has data for it. A patch can
    list a resource with no data."""
    candidates = find(bundle_dir, wanted)
    out = {}

    while candidates:
        by_file = {}

        for key, paths in candidates.items():
            by_file.setdefault(paths.pop(0), set()).add(key)

        for path, keys in by_file.items():
            out.update(read(path, keys))

        candidates = {key: paths for key, paths in candidates.items() if key not in out and paths}

    return out


def read(path, wanted):
    """The data of the wanted (type hash, name hash) in a bundle file. A resource with its data in the .stream file
    gives that data."""
    data = b''.join(vt1_bundles.chunks(path))
    count = struct.unpack_from('<I', data, 0)[0]
    pos = 0x104 + vt1_bundles._table_entry_size(data, count) * count
    out = {}

    for _ in range(count):
        type_hash, name, variant_count, stream_offset = struct.unpack_from('<QQII', data, pos)
        pos += 24
        variants = [struct.unpack_from('<III', data, pos + 12 * k) for k in range(variant_count)]
        pos += 12 * variant_count

        if (type_hash, name) in wanted and variants:
            size, stream_size = variants[0][1], variants[0][2]

            if stream_size:
                with open(path + '.stream', 'rb') as f:
                    f.seek(stream_offset)
                    out[(type_hash, name)] = f.read(stream_size)
            else:
                out[(type_hash, name)] = data[pos:pos + size]

        pos += sum(v[1] for v in variants)

    return out


class Bank:
    def __init__(self, data):
        self.chunks = {}
        pos = data.find(b'BKHD')

        while pos + 8 <= len(data):
            tag, size = data[pos:pos + 4], struct.unpack_from('<I', data, pos + 4)[0]
            self.chunks[tag] = data[pos + 8:pos + 8 + size]
            pos += 8 + size

        self.embedded = {}
        didx = self.chunks.get(b'DIDX', b'')

        for k in range(len(didx) // 12):
            media_id, offset, size = struct.unpack_from('<III', didx, 12 * k)
            self.embedded[media_id] = self.chunks[b'DATA'][offset:offset + size]

        self.objects = {}
        hirc = self.chunks[b'HIRC']
        pos = 4

        for _ in range(struct.unpack_from('<I', hirc, 0)[0]):
            object_type, size, object_id = struct.unpack_from('<BII', hirc, pos)
            self.objects[object_id] = (object_type, hirc[pos + 9:pos + 5 + size])
            pos += 5 + size

    def _ids_of_type(self, body, object_type):
        ids = []

        for q in range(len(body) - 3):
            value = struct.unpack_from('<I', body, q)[0]

            if value in self.objects and self.objects[value][0] == object_type and value not in ids:
                ids.append(value)

        return ids

    def sources(self, event):
        """(media id, stream type) of each file an event plays. Containers give their sounds' files, music segments
        their tracks'."""
        object_type, body = self.objects[fnv1(event)]
        assert object_type == EVENT, '%s is not an event' % event
        out = []

        for k in range(struct.unpack_from('<I', body, 0)[0]):
            action_type, body_action = self.objects[struct.unpack_from('<I', body, 4 + 4 * k)[0]]
            kind, target = struct.unpack_from('<HI', body_action, 0)

            if kind == PLAY:
                out += self._sources_of(target)

        return out

    def _sources_of(self, object_id):
        object_type, body = self.objects[object_id]

        if object_type == SOUND:
            # The plugin, the stream type and the media id
            stream_type, media_id = struct.unpack_from('<BI', body, 4)
            return [(media_id, stream_type)]

        if object_type == MUSIC_TRACK:
            # Flags, the number of sources, then each source's plugin, stream type and media id
            stream_type, media_id = struct.unpack_from('<BI', body, 9)
            return [(media_id, stream_type)]

        if object_type == RANDOM_SEQUENCE:
            return [s for child in self._ids_of_type(body, SOUND) for s in self._sources_of(child)]

        if object_type == MUSIC_SEGMENT:
            return [s for child in self._ids_of_type(body, MUSIC_TRACK) for s in self._sources_of(child)]

        raise ValueError('object %d of type %d plays nothing this reads' % (object_id, object_type))


def fnv1(name):
    """Wwise's id of a name"""
    h = 2166136261

    for c in name.lower().encode():
        h = (h * 16777619) & 0xffffffff
        h ^= c

    return h


def event_takes(bundle_dir, bank_name, event):
    """The files an event plays one of at random. They must be in the bank, not streamed."""
    bank_key = (vt1_bundles.name_hash('wwise_bank'), vt1_bundles.name_hash(bank_name))
    bank = Bank(read_newest(bundle_dir, {bank_key})[bank_key])
    return [bank.embedded[media_id] for media_id, _ in bank.sources(event)]


def event_files(bundle_dir, bank_name, events):
    """Each event's file: the one file it plays, embedded or streamed. The bank's events must play one file each."""
    bank_key = (vt1_bundles.name_hash('wwise_bank'), vt1_bundles.name_hash(bank_name))
    bank = Bank(read_newest(bundle_dir, {bank_key})[bank_key])
    media = {}

    for event in events:
        sources = bank.sources(event)
        assert len({m for m, _ in sources}) == 1, '%s plays %d files' % (event, len(sources))
        media[event] = sources[0]

    stream_type = vt1_bundles.name_hash('wwise_stream')
    names = {}

    for media_id, kind in media.values():
        if kind != 0:
            for name in ('wwise/English(US)/%d' % media_id, 'wwise/%d' % media_id):
                names[(stream_type, vt1_bundles.name_hash(name))] = media_id

    streams = {names[key]: data for key, data in read_newest(bundle_dir, set(names)).items()}
    out = {}

    for event, (media_id, kind) in media.items():
        out[event] = bank.embedded[media_id] if kind == 0 else streams[media_id]

    return out
