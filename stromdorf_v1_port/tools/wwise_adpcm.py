"""Decodes Wwise's IMA ADPCM files, which some of Vermintide 1's banks have.

The data is blocks of 36 bytes for each channel, one channel after another: the first sample (16 bits), the step index (8
bits), an empty byte, and 63 samples of 4 bits, low half first. The last 4 bits are empty.
"""
import struct, wave

STEPS = [7, 8, 9, 10, 11, 12, 13, 14, 16, 17, 19, 21, 23, 25, 28, 31, 34, 37, 41, 45, 50, 55, 60, 66, 73, 80, 88, 97, 107,
         118, 130, 143, 157, 173, 190, 209, 230, 253, 279, 307, 337, 371, 408, 449, 494, 544, 598, 658, 724, 796, 876,
         963, 1060, 1166, 1282, 1411, 1552, 1707, 1878, 2066, 2272, 2499, 2749, 3024, 3327, 3660, 4026, 4428, 4871, 5358,
         5894, 6484, 7132, 7845, 8630, 9493, 10442, 11487, 12635, 13899, 15289, 16818, 18500, 20350, 22385, 24623, 27086,
         29794, 32767]
INDEX_CHANGES = [-1, -1, -1, -1, 2, 4, 6, 8]
BLOCK = 36
FORMAT = 2


def chunks(wem):
    out = {}
    pos = 12

    while pos + 8 <= len(wem):
        tag, size = wem[pos:pos + 4], struct.unpack_from('<I', wem, pos + 4)[0]
        out[tag] = wem[pos + 8:pos + 8 + size]
        pos += 8 + size + (size & 1)

    return out


def is_adpcm(wem):
    return struct.unpack_from('<H', chunks(wem)[b'fmt '], 0)[0] == FORMAT


def duration(wem):
    """The file's length in seconds"""
    parts = chunks(wem)
    channels, rate = struct.unpack_from('<HI', parts[b'fmt '], 2)
    return len(parts[b'data']) // (BLOCK * channels) * 64 / rate


def decode_block(data, pos):
    """A block's 64 samples and the step index after them, which is the next block's"""
    sample, index = struct.unpack_from('<hB', data, pos)
    out = [sample]

    for k in range(63):
        code = (data[pos + 4 + k // 2] >> (4 * (k & 1))) & 15
        step = STEPS[index]
        change = (step >> 3) + (step if code & 4 else 0) + (step >> 1 if code & 2 else 0) + (step >> 2 if code & 1 else 0)
        sample = max(-32768, min(32767, sample - change if code & 8 else sample + change))
        index = max(0, min(88, index + INDEX_CHANGES[code & 7]))
        out.append(sample)

    return out, index


def write_wav(path, wem):
    """Writes the file's sound as a 16 bit wav"""
    parts = chunks(wem)
    channels, rate = struct.unpack_from('<HI', parts[b'fmt '], 2)
    data = parts[b'data']
    out = bytearray()

    for pos in range(0, len(data) - BLOCK * channels + 1, BLOCK * channels):
        blocks = [decode_block(data, pos + BLOCK * c)[0] for c in range(channels)]
        out += struct.pack('<%dh' % (64 * channels), *(s for frame in zip(*blocks) for s in frame))

    with wave.open(path, 'wb') as w:
        w.setnchannels(channels)
        w.setsampwidth(2)
        w.setframerate(rate)
        w.writeframes(bytes(out))
