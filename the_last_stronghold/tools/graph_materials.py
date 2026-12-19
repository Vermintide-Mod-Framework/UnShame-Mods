"""Stands the game's materials in for the shipped mod's own materials made as shader graphs: the boss bodies' and the
flail's. A compiled shader graph can't be made into source again, so their textures are put on a parent material of
the game's, in the channels it reads them from.

The graphs read glTF's textures, as the models came from .glb files: base_color, normal, metallic_roughness and, for
the Fire Demon, emissive. metallic_roughness has ambient occlusion in red, roughness in green and metallic in blue. The
game's parents name the channels of their textures in their samplers' display names, such as NM/x/R for a normal map
with roughness in alpha, and M/AO/x/x for metallic in red and ambient occlusion in green.

The textures are BC7 or BC1 DDS files in the bundle. They are decoded and written as PNGs, which the game's texture
settings for the same slot of the parent compile.
"""
import os, struct, zlib

import texture2ddecoder

import port_unit
import sjson
from vt1_bundles import name_hash, name_hash32

# The graphs' samplers
BASE_COLOR = name_hash32('base_color')
NORMAL = name_hash32('normal')
METALLIC_ROUGHNESS = name_hash32('metallic_roughness')
EMISSIVE = name_hash32('emissive')

# The parents that stand in: a skinned enemy skin with a glow for the Fire Demon, and the game's basic skinned and
# unskinned materials for the rest
EMISSIVE_PARENT = 'shaders/characters/enemy/skin_emissive_darken'
SKINNED_PARENT = 'shaders/basic_alpha_masked_skinned'
PARENT = 'shaders/basic_alpha_masked'

# The DXGI formats of the bundle's DDS files, with their decoder and the bytes of a 4 by 4 block
FORMATS = {71: (texture2ddecoder.decode_bc1, 8), 72: (texture2ddecoder.decode_bc1, 8),
           98: (texture2ddecoder.decode_bc7, 16), 99: (texture2ddecoder.decode_bc7, 16)}


def read_material(data):
    """A shader graph material's textures: {sampler hash32: texture hash}. The table is where a material with a parent
    has it."""
    count = struct.unpack_from('<I', data, 0x24)[0]
    return dict(struct.unpack_from('<IQ', data, 0x28 + 12 * k) for k in range(count))


def decode(dds):
    """A DDS file with a DX10 header as its largest picture: (width, height, [red, green, blue, alpha] bytes)."""
    height, width = struct.unpack_from('<II', dds, 12)
    decoder, block = FORMATS[struct.unpack_from('<I', dds, 128)[0]]
    size = ((width + 3) // 4) * ((height + 3) // 4) * block
    bgra = decoder(dds[148:148 + size], width, height)
    return width, height, [bgra[2::4], bgra[1::4], bgra[0::4], bgra[3::4]]


def write_png(path, width, height, channels):
    """An 8 bit RGBA PNG of four channels of bytes."""
    rgba = bytearray(width * height * 4)

    for k, channel in enumerate(channels):
        rgba[k::4] = channel

    stride = width * 4
    raw = b''.join(b'\0' + bytes(rgba[y * stride:(y + 1) * stride]) for y in range(height))

    def chunk(kind, data):
        return struct.pack('>I', len(data)) + kind + data + struct.pack('>I', zlib.crc32(kind + data))

    os.makedirs(os.path.dirname(path), exist_ok=True)

    with open(path, 'wb') as f:
        f.write(b'\x89PNG\r\n\x1a\n' + chunk(b'IHDR', struct.pack('>IIBBBBB', width, height, 8, 6, 0, 0, 0))
                + chunk(b'IDAT', zlib.compress(raw, 6)) + chunk(b'IEND', b''))


def parent_slots(content_dir, parent):
    """A parent material's texture slots by their display name."""
    material = sjson.loads(open(os.path.join(content_dir, parent + '.material'), encoding='utf-8').read())
    return {sampler['display_name']: sampler['slot_name'] for node in material['shader']['nodes']
            for sampler in (node.get('samplers') or {}).values()}


def emissive_color(channels):
    """The colour of an emissive map: the average of its bright pixels, as the brightest of the three is 1."""
    bright = [k for k in range(0, len(channels[0]), 7) if max(channels[0][k], channels[1][k], channels[2][k]) > 64]

    if not bright:
        return [1, 1, 1]

    color = [sum(channel[k] for k in bright) / len(bright) for channel in channels[:3]]
    return [round(c / max(color), 3) for c in color]


def stand_in(content, resources, data, name, skinned, mod_dir, folder):
    """Writes a game material standing in for a shader graph material, and its textures. Returns the .material's
    contents and report lines."""
    samplers = read_material(data)
    texture = {sampler: decode(resources[(name_hash('texture'), h)]) for sampler, h in samplers.items()}
    parent = EMISSIVE_PARENT if EMISSIVE in texture else SKINNED_PARENT if skinned else PARENT
    slots = parent_slots(content.content_dir, parent)
    width, height, color = texture[BASE_COLOR]
    _, _, normal = texture[NORMAL]
    _, _, packed = texture[METALLIC_ROUGHNESS]
    occlusion, roughness, metallic = packed[0], packed[1], packed[2]
    opaque = b'\xff' * (width * height)
    zero = bytes(width * height)
    material = {'parent_material': parent, 'textures': {}}
    report = ['Material %s stands in with %s' % (name, parent)]

    if parent == EMISSIVE_PARENT:
        _, _, emissive = texture[EMISSIVE]
        glow = bytes(map(max, emissive[0], emissive[1], emissive[2]))
        pictures = {'DF/x': [color[0], color[1], color[2], opaque],
                    'NM/EM/R': [normal[0], normal[1], glow, roughness],
                    'M/AO/SSS/x': [metallic, occlusion, zero, opaque]}
        material['variables'] = {
            'base_intensity': {'type': 'scalar', 'value': 1},
            'emissive_color': {'type': 'vector3', 'value': emissive_color(emissive)},
        }
    else:
        pictures = {'DF/A': [color[0], color[1], color[2], opaque],
                    'NM/x/R': [normal[0], normal[1], normal[2], roughness],
                    'M/AO/x/x': [metallic, occlusion, zero, opaque]}

    for display_name, channels in pictures.items():
        slot = slots[display_name]
        settings, kind = content.texture_settings(parent, slot)
        resource = '%s/textures/%s_%s' % (folder, name, kind)
        settings['common']['input']['filename'] = resource
        write_png(os.path.join(mod_dir, resource + '.png'), width, height, channels)
        port_unit.write(os.path.join(mod_dir, resource + '.texture'), sjson.dumps(settings))
        material['textures'][slot] = resource
        report.append('Texture %s is %s' % (display_name, resource))

    return material, report
