"""Ports the shipped mod's sound banks from its compiled bundle into wwise/the_last_stronghold, as the files vmb's
own banks have: the bank, its events and its dependencies.

A compiled bank is a version, the length of the Wwise bank, its name's hash and the Wwise bank. The sounds are in the
bank, none are streamed. The source .wwise_bank is the Wwise bank after a header of a version, the platform's name in
32 bytes, its length and 0, as the SDK project's own bank has. The bank keeps its version, which is the game's.

The banks' events are named by hashing the scripts' words as Wwise hashes event names (FNV-1, of the lower case
name). The scripts play them at positions or on units, so their metadata gives them 3D positioning. Their durations aren't
known, which "Unknown" says, as vmb writes for an exported bank.

Usage:
  port_sound_banks.py <source dir>
"""
import argparse, os, re, struct, sys

sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', '..', 'red_moon_inn', 'tools'))

import port_unit
import vt1_bundles
from import_sdk_project import ASSETS_BUNDLE, MOD_DIR
from vt1_bundles import name_hash

FOLDER = 'wwise/the_last_stronghold'

# The shipped banks and their names here
BANKS = {
    'wwise/lotr/HelmsDeepBalrog': 'helms_deep_balrog',
    'wwise/lotr/HelmsDeepSiege': 'helms_deep_siege',
    'wwise/lotr/Hornburg': 'hornburg',
}

# The type of an event among a bank's objects
EVENT = 4


def fnv(name):
    h = 2166136261

    for c in name.lower().encode():
        h = (h * 16777619) & 0xffffffff
        h ^= c

    return h


def events(bank, names):
    """The names of a Wwise bank's events, from its objects (HIRC): a type, a length and an id each."""
    pos, objects = 0, None

    while pos < len(bank):
        tag, size = bank[pos:pos + 4], struct.unpack_from('<I', bank, pos + 4)[0]

        if tag == b'HIRC':
            objects = (pos + 8, size)

        pos += 8 + size

    count = struct.unpack_from('<I', bank, objects[0])[0]
    pos, out = objects[0] + 4, []

    for _ in range(count):
        kind, size, object_id = bank[pos], *struct.unpack_from('<II', bank, pos + 1)

        if kind == EVENT:
            if object_id not in names:
                raise ValueError('event %08x has no name in the scripts' % object_id)
            out.append(names[object_id])

        pos += 5 + size

    return out


def metadata(name, event_names):
    events_text = ''.join('\t%s = {\n\t\tattenuation_max = 0\n\t\tduration_max = 0\n\t\tduration_min = 0\n'
                          '\t\tduration_type = "Unknown"\n\t\tpositioning = "3D"\n\t}\n' % e for e in event_names)
    listed = ''.join('\t\t\t"%s"\n' % e for e in event_names)
    return ('\naux_buses = [\n]\nbanks = {\n\tInit = {\n\t\tevents = [\n\t\t]\n\t}\n\t%s = {\n\t\tevents = [\n%s\t\t]\n'
            '\t}\n}\nbuses = [\n]\nevents = {\n%s}\nparameters = [\n]\nstate_groups = {\n}\nswitch_groups = {\n}\n'
            'triggers = [\n]' % (name, listed, events_text))


def port(source):
    words = set()

    for root, _, files in os.walk(os.path.join(source, 'scripts')):
        for f in files:
            words.update(re.findall(r'"(\w+)"', open(os.path.join(root, f), encoding='utf-8').read()))

    names = {fnv(w): w for w in words}
    compiled = {resource: variants[0] for type_hash, resource, variants in
                vt1_bundles.resources(os.path.join(source, ASSETS_BUNDLE)) if type_hash == name_hash('wwise_bank')}
    report = []

    for shipped, name in BANKS.items():
        data = compiled[name_hash(shipped)]
        size = struct.unpack_from('<I', data, 4)[0]
        bank = data[16:16 + size]
        event_names = events(bank, names)
        resource = '%s/%s' % (FOLDER, name)
        path = os.path.join(MOD_DIR, resource)
        os.makedirs(os.path.dirname(path), exist_ok=True)

        with open(path + '.wwise_bank', 'wb') as f:
            f.write(struct.pack('<I32sII', 1, b'win32', len(bank), 0) + bank)

        port_unit.write(path + '.wwise_bank_metadata', '\nevents = [\n%s]' % ''.join('\t"%s"\n' % e for e in event_names))
        port_unit.write(path + '.wwise_metadata', metadata(name, event_names))
        port_unit.write(path + '.wwise_dep', 'win32 = {\n\tbanks = [\n\t\t"%s"\n\t]\n\tmetadata = "%s"\n\tstreams = [\n\t]\n}'
                        % (resource, resource))
        report.append('%s is %s: %s' % (shipped, resource, ', '.join(event_names)))

    return report


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('source', help='the folder with the SDK project and the shipped mod')
    args = parser.parse_args()

    for line in port(args.source):
        print(line)


if __name__ == '__main__':
    main()
