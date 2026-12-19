"""Decodes BC6H_UF16 blocks to half floats, as Direct3D's BC6H format describes them, for the shipped environment's
light probes: the texture compiler takes them as float DDS files, which no decoder at hand gives.

A block is 128 bits, read from the lowest. It starts with its mode, then the bits of its endpoints in the mode's order,
then for two regions the partition, and then each texel's index. Some modes store the second and later endpoints as
differences from the first.
"""
import struct

# Each mode, by the value of its first 5 bits (2 for the first two): regions, whether the endpoints after the first are
# differences, the bits of an endpoint, the bits of a difference (red, green, blue), and the order of the endpoint bits.
# A field is (endpoint, channel, highest bit, lowest bit), read lowest first, or reversed when the highest is given
# second, as the format stores the top bits of the last modes.
_MODES = {
    0x00: (2, True, 10, (5, 5, 5), 'g2.4 b2.4 b3.4 r0.9:0 g0.9:0 b0.9:0 r1.4:0 g3.4 g2.3:0 g1.4:0 b3.0 g3.3:0 b1.4:0 b3.1 '
                                   'b2.3:0 r2.4:0 b3.2 r3.4:0 b3.3'),
    0x01: (2, True, 7, (6, 6, 6), 'g2.5 g3.4 g3.5 r0.6:0 b3.0 b3.1 b2.4 g0.6:0 b2.5 b3.2 g2.4 b0.6:0 b3.3 b3.5 b3.4 '
                                  'r1.5:0 g2.3:0 g1.5:0 g3.3:0 b1.5:0 b2.3:0 r2.5:0 r3.5:0'),
    0x02: (2, True, 11, (5, 4, 4), 'r0.9:0 g0.9:0 b0.9:0 r1.4:0 r0.10 g2.3:0 g1.3:0 g0.10 b3.0 g3.3:0 b1.3:0 b0.10 b3.1 '
                                   'b2.3:0 r2.4:0 b3.2 r3.4:0 b3.3'),
    0x06: (2, True, 11, (4, 5, 4), 'r0.9:0 g0.9:0 b0.9:0 r1.3:0 r0.10 g3.4 g2.3:0 g1.4:0 g0.10 g3.3:0 b1.3:0 b0.10 b3.1 '
                                   'b2.3:0 r2.3:0 b3.0 b3.2 r3.3:0 g2.4 b3.3'),
    0x0a: (2, True, 11, (4, 4, 5), 'r0.9:0 g0.9:0 b0.9:0 r1.3:0 r0.10 b2.4 g2.3:0 g1.3:0 g0.10 b3.0 g3.3:0 b1.4:0 b0.10 '
                                   'b2.3:0 r2.3:0 b3.1 b3.2 r3.3:0 b3.4 b3.3'),
    0x0e: (2, True, 9, (5, 5, 5), 'r0.8:0 b2.4 g0.8:0 g2.4 b0.8:0 b3.4 r1.4:0 g3.4 g2.3:0 g1.4:0 b3.0 g3.3:0 b1.4:0 b3.1 '
                                  'b2.3:0 r2.4:0 b3.2 r3.4:0 b3.3'),
    0x12: (2, True, 8, (6, 5, 5), 'r0.7:0 g3.4 b2.4 g0.7:0 b3.2 g2.4 b0.7:0 b3.3 b3.4 r1.5:0 g2.3:0 g1.4:0 b3.0 g3.3:0 '
                                  'b1.4:0 b3.1 b2.3:0 r2.5:0 r3.5:0'),
    0x16: (2, True, 8, (5, 6, 5), 'r0.7:0 b3.0 b2.4 g0.7:0 g2.5 g2.4 b0.7:0 g3.5 b3.4 r1.4:0 g3.4 g2.3:0 g1.5:0 g3.3:0 '
                                  'b1.4:0 b3.1 b2.3:0 r2.4:0 b3.2 r3.4:0 b3.3'),
    0x1a: (2, True, 8, (5, 5, 6), 'r0.7:0 b3.1 b2.4 g0.7:0 b2.5 g2.4 b0.7:0 b3.5 b3.4 r1.4:0 g3.4 g2.3:0 g1.4:0 b3.0 '
                                  'g3.3:0 b1.5:0 b2.3:0 r2.4:0 b3.2 r3.4:0 b3.3'),
    0x1e: (2, False, 6, (6, 6, 6), 'r0.5:0 g3.4 b3.0 b3.1 b2.4 g0.5:0 g2.5 b2.5 b3.2 g2.4 b0.5:0 g3.5 b3.3 b3.5 b3.4 '
                                   'r1.5:0 g2.3:0 g1.5:0 g3.3:0 b1.5:0 b2.3:0 r2.5:0 r3.5:0'),
    0x03: (1, False, 10, (10, 10, 10), 'r0.9:0 g0.9:0 b0.9:0 r1.9:0 g1.9:0 b1.9:0'),
    0x07: (1, True, 11, (9, 9, 9), 'r0.9:0 g0.9:0 b0.9:0 r1.8:0 r0.10 g1.8:0 g0.10 b1.8:0 b0.10'),
    0x0b: (1, True, 12, (8, 8, 8), 'r0.9:0 g0.9:0 b0.9:0 r1.7:0 r0.10:11 g1.7:0 g0.10:11 b1.7:0 b0.10:11'),
    0x0f: (1, True, 16, (4, 4, 4), 'r0.9:0 g0.9:0 b0.9:0 r1.3:0 r0.10:15 g1.3:0 g0.10:15 b1.3:0 b0.10:15'),
}

# The two-region partitions: bit k is the region of texel k. The first texel of the second region is its anchor.
_PARTITIONS = [0xcccc, 0x8888, 0xeeee, 0xecc8, 0xc880, 0xfeec, 0xfec8, 0xec80, 0xc800, 0xffec, 0xfe80, 0xe800, 0xffe8,
               0xff00, 0xfff0, 0xf000, 0xf710, 0x008e, 0x7100, 0x08ce, 0x008c, 0x7310, 0x3100, 0x8cce, 0x088c, 0x3110,
               0x6666, 0x366c, 0x17e8, 0x0ff0, 0x718e, 0x399c]
_ANCHORS = [15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15,
            15, 2, 8, 2, 2, 8, 8, 15, 2, 8, 2, 2, 8, 8, 2, 2]
_WEIGHTS = {3: [0, 9, 18, 27, 37, 46, 55, 64], 4: [0, 4, 9, 13, 17, 21, 26, 30, 34, 38, 43, 47, 51, 55, 60, 64]}


def _fields(layout):
    out = []

    for token in layout.split():
        name, bits = token.split('.')
        endpoint, channel = int(name[1]), 'rgb'.index(name[0])

        if ':' in bits:
            first, second = (int(b) for b in bits.split(':'))
            order = list(range(second, first + 1)) if first > second else list(range(second, first - 1, -1))
        else:
            order = [int(bits)]

        out.append((endpoint, channel, order))

    return out


_LAYOUTS = {mode: _fields(spec[4]) for mode, spec in _MODES.items()}


def _unquantize(x, bits):
    if bits >= 15:
        return x
    if x == 0:
        return 0
    if x == (1 << bits) - 1:
        return 0xffff
    return ((x << 15) + 0x4000) >> (bits - 1)


def _signed(x, bits):
    return x - (1 << bits) if x & (1 << (bits - 1)) else x


def decode_block(block):
    """The 16 texels of a block, as [(red, green, blue)] of half float bits."""
    value = int.from_bytes(block, 'little')
    pos = 0

    def take(n):
        nonlocal pos
        out = (value >> pos) & ((1 << n) - 1)
        pos += n
        return out

    mode = take(2)

    if mode > 1:
        mode |= take(3) << 2

    if mode not in _MODES:
        return [(0, 0, 0)] * 16

    regions, transformed, bits, delta_bits, _ = _MODES[mode]
    endpoints = [[0, 0, 0] for _ in range(regions * 2)]

    for endpoint, channel, order in _LAYOUTS[mode]:
        for bit in order:
            endpoints[endpoint][channel] |= take(1) << bit

    partition = take(5) if regions == 2 else 0
    mask = (1 << bits) - 1

    if transformed:
        for e in range(1, regions * 2):
            for c in range(3):
                endpoints[e][c] = (endpoints[0][c] + _signed(endpoints[e][c], delta_bits[c])) & mask

    endpoints = [[_unquantize(x, bits) for x in e] for e in endpoints]
    index_bits = 3 if regions == 2 else 4
    anchors = {0, _ANCHORS[partition]} if regions == 2 else {0}
    texels = []

    for k in range(16):
        index = take(index_bits - 1 if k in anchors else index_bits)
        region = (_PARTITIONS[partition] >> k) & 1 if regions == 2 else 0
        w = _WEIGHTS[index_bits][index]
        a, b = endpoints[2 * region], endpoints[2 * region + 1]
        texels.append(tuple((((64 - w) * a[c] + w * b[c] + 32) >> 6) * 31 >> 6 for c in range(3)))

    return texels


def decode(data, width, height):
    """A BC6H_UF16 picture as rows of (red, green, blue) half float bits."""
    rows = [[None] * width for _ in range(height)]
    blocks_wide = max(1, (width + 3) // 4)

    for k in range(max(1, (width + 3) // 4) * max(1, (height + 3) // 4)):
        bx, by = k % blocks_wide, k // blocks_wide

        for t, texel in enumerate(decode_block(data[16 * k:16 * k + 16])):
            x, y = bx * 4 + t % 4, by * 4 + t // 4

            if x < width and y < height:
                rows[y][x] = texel

    return rows


def half(bits):
    return struct.unpack('<e', struct.pack('<H', bits))[0]
