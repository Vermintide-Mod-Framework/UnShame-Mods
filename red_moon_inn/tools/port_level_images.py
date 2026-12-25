"""Ports a Vermintide 1 level's pictures for a Custom Missions level: its map picture and its loading screen.

The map picture is cut out of Vermintide 1's console atlas of level pictures (gui_level_images_console_atlas, in
materials/ui/ui_1080p_level_images_console, whose pictures are the largest), made 180 by 180 to cover the map's picture, and given the octagon of a picture the
map already draws (a PNG whose alpha is the octagon), as the Test Level's is. It is written as a PNG with a .texture and
a material, which Custom Missions draws (level_image and level_image_material).

The loading screen is Vermintide 1's own 1920 by 1080 DXT1 texture, from the level's loading screen package
(resource_packages/loading_screens/loading_bg_<level>), as it is. It is written with a .texture and the material
Vermintide 2's loading view draws (materials/ui/loading_screens/<name>, with a loading_screen material). The mod's package
lists the material, and the mod passes its name to LoadingView.texture_resource_loaded, as the Red Moon Inn does.

The lobby browser's picture is cut from the same picture, made 97 by 58 with a black edge, as Vermintide 2's small level
pictures are (small_level_image and small_level_image_material). --small-only writes only that one. With --source, it is
cut from that image instead (any image ffmpeg reads, such as a screenshot of the level).

  port_level_images.py <Vermintide 1 dir> <mod dir> <name> --atlas-uv U0 V0 U1 V1 --mask <png> --loading-package <package>
  port_level_images.py <Vermintide 1 dir> <mod dir> <name> --atlas-uv U0 V0 U1 V1 --small-only
  port_level_images.py <Vermintide 1 dir> <mod dir> <name> --source <image> --small-only
"""
import argparse, os, struct, subprocess, zlib

import port_unit
import sjson
import vt1_bundles

LEVEL_IMAGES_MATERIAL = 'materials/ui/ui_1080p_level_images_console'
PICTURE_SIZE = 180
# The size of Vermintide 2's small level pictures, which the lobby browser shows (gui_level_images_atlas), and the
# width of their black edge
SMALL_PICTURE_SIZE = (97, 58)
SMALL_PICTURE_EDGE = 2


def dds_rgba(dds, box=None):
    """The top mip of a DXT1, DXT5 or 32-bit BGRA DDS as rows of (r, g, b, a). For a BGRA DDS, box (x0, y0, x1, y1) reads
    only that part."""
    height, width = struct.unpack_from('<II', dds, 12)
    kind = dds[84:88]

    if kind == b'\0\0\0\0':
        x0, y0, x1, y1 = box or (0, 0, width, height)
        rows = []

        for y in range(y0, y1):
            line = dds[128 + 4 * (y * width + x0):128 + 4 * (y * width + x1)]
            rows.append([(line[i + 2], line[i + 1], line[i], line[i + 3]) for i in range(0, len(line), 4)])

        return rows

    block_size = 8 if kind == b'DXT1' else 16
    pixels = [[(0, 0, 0, 255)] * width for _ in range(height)]
    pos = 128

    for by in range(0, height, 4):
        for bx in range(0, width, 4):
            block = dds[pos:pos + block_size]
            pos += block_size
            alphas = None

            if kind == b'DXT5':
                a0, a1 = block[0], block[1]
                bits = int.from_bytes(block[2:8], 'little')
                table = [a0, a1] + ([((6 - i) * a0 + (1 + i) * a1) // 7 for i in range(6)] if a0 > a1 else
                                    [((4 - i) * a0 + (1 + i) * a1) // 5 for i in range(4)] + [0, 255])
                alphas = [table[(bits >> (3 * i)) & 7] for i in range(16)]
                block = block[8:]

            c0, c1, bits = struct.unpack_from('<HHI', block, 0)
            colours = [_rgb565(c0), _rgb565(c1)]

            if c0 > c1 or kind == b'DXT5':
                colours += [tuple((2 * a + b) // 3 for a, b in zip(colours[0], colours[1])),
                            tuple((a + 2 * b) // 3 for a, b in zip(colours[0], colours[1]))]
            else:
                colours += [tuple((a + b) // 2 for a, b in zip(colours[0], colours[1])), (0, 0, 0)]

            for i in range(16):
                x, y = bx + i % 4, by + i // 4

                if x < width and y < height:
                    r, g, b = colours[(bits >> (2 * i)) & 3]
                    pixels[y][x] = (r, g, b, alphas[i] if alphas else 255)

    return pixels


def _rgb565(c):
    r, g, b = (c >> 11) & 31, (c >> 5) & 63, c & 31
    return (r * 255 // 31, g * 255 // 63, b * 255 // 31)


def read_png(path):
    """An 8 bit RGBA PNG's rows of (r, g, b, a)."""
    data = open(path, 'rb').read()
    pos, chunks = 8, {}
    idat = b''

    while pos < len(data):
        length, kind = struct.unpack_from('>I4s', data, pos)
        body = data[pos + 8:pos + 8 + length]

        if kind == b'IDAT':
            idat += body
        else:
            chunks[kind] = body

        pos += 12 + length

    width, height, depth, colour_type = struct.unpack_from('>IIBB', chunks[b'IHDR'], 0)
    assert depth == 8 and colour_type == 6, 'not an 8 bit RGBA PNG'
    raw = zlib.decompress(idat)
    stride = width * 4
    rows, previous = [], bytearray(stride)

    for y in range(height):
        kind = raw[y * (stride + 1)]
        line = bytearray(raw[y * (stride + 1) + 1:(y + 1) * (stride + 1)])

        for i in range(stride):
            left = line[i - 4] if i >= 4 else 0
            up = previous[i]
            corner = previous[i - 4] if i >= 4 else 0

            if kind == 1:
                line[i] = (line[i] + left) & 255
            elif kind == 2:
                line[i] = (line[i] + up) & 255
            elif kind == 3:
                line[i] = (line[i] + (left + up) // 2) & 255
            elif kind == 4:
                p = left + up - corner
                pa, pb, pc = abs(p - left), abs(p - up), abs(p - corner)
                line[i] = (line[i] + (left if pa <= pb and pa <= pc else up if pb <= pc else corner)) & 255

        rows.append([tuple(line[x * 4:x * 4 + 4]) for x in range(width)])
        previous = line

    return rows


def write_png(path, rows):
    height, width = len(rows), len(rows[0])
    raw = b''.join(b'\0' + bytes(c for pixel in row for c in pixel) for row in rows)

    def chunk(kind, body):
        return struct.pack('>I', len(body)) + kind + body + struct.pack('>I', zlib.crc32(kind + body) & 0xffffffff)

    with open(path, 'wb') as f:
        f.write(b'\x89PNG\r\n\x1a\n' + chunk(b'IHDR', struct.pack('>IIBBBBB', width, height, 8, 6, 0, 0, 0)) +
                chunk(b'IDAT', zlib.compress(raw, 9)) + chunk(b'IEND', b''))


def cover(pixels, out_width, out_height):
    """pixels scaled to cover an out_width by out_height rectangle, centred and cut to it, averaging the pixels each
    covers."""
    height, width = len(pixels), len(pixels[0])
    scale = min(width / out_width, height / out_height)
    x0, y0 = (width - out_width * scale) / 2, (height - out_height * scale) / 2
    out = []

    for y in range(out_height):
        row = []

        for x in range(out_width):
            xs = range(int(x0 + x * scale), max(int(x0 + x * scale) + 1, int(x0 + (x + 1) * scale)))
            ys = range(int(y0 + y * scale), max(int(y0 + y * scale) + 1, int(y0 + (y + 1) * scale)))
            covered = [pixels[min(sy, height - 1)][min(sx, width - 1)] for sy in ys for sx in xs]
            row.append(tuple(sum(p[c] for p in covered) // len(covered) for c in range(4)))

        out.append(row)

    return out


def write(path, text):
    os.makedirs(os.path.dirname(path), exist_ok=True)

    with open(path, 'w', encoding='utf8', newline='\n') as f:
        f.write(text)


def gui_texture(resource, processed, image_format=None):
    """A GUI texture's settings, as the Test Level's picture and the game's loading screens have them."""
    output = {'apply_processing': processed, 'category': 'texture_categories/gui', 'cut_alpha_threshold': 0.5,
              'enable_cut_alpha_threshold': False, 'mipmap_filter': 'kaiser', 'mipmap_filter_wrap_mode': 'mirror',
              'mipmap_num_largest_steps_to_discard': 0, 'mipmap_num_smallest_steps_to_discard': 0, 'srgb': True,
              'streamable': False, 'streamable_mips': 0}
    settings = {'common': {'input': {'filename': resource}, 'output': output}}

    for platform in ('android', 'ios', 'ps4', 'win32', 'xb1', 'xb12'):
        settings[platform] = {'output': {'format': image_format or ('A8R8G8B8' if platform in ('android', 'ios') else 'BC7'),
                                         'mipmap_keep_original': platform not in ('android', 'ios')}}

    if image_format:
        output['format'] = image_format

    return settings


def gui_material(texture):
    return {'material_contexts': {'surface_material': ''}, 'shader': 'gui:DIFFUSE_MAP',
            'textures': {'diffuse_map': texture}, 'variables': {}}


def atlas_picture(vt1_dir, uv):
    """The picture at uv in Vermintide 1's console atlas of level pictures, as rows of (r, g, b, a)."""
    material_type, texture_type = vt1_bundles.name_hash('material'), vt1_bundles.name_hash('texture')
    key = (material_type, vt1_bundles.name_hash(LEVEL_IMAGES_MATERIAL))
    material = port_unit.resources_anywhere(vt1_dir, {key})[key]
    candidates = {struct.unpack_from('<Q', material, p)[0] for p in range(0, len(material) - 8, 4)}
    textures = port_unit.resources_anywhere(vt1_dir, {(texture_type, h) for h in candidates})
    atlas = next(iter(textures.values()))
    height, width = struct.unpack_from('<II', atlas, 12)
    u0, v0, u1, v1 = uv
    return dds_rgba(atlas, (round(u0 * width), round(v0 * height), round(u1 * width), round(v1 * height)))


def cut(picture, uv):
    """The part of a picture at uv"""
    height, width = len(picture), len(picture[0])
    u0, v0, u1, v1 = uv
    return [row[round(u0 * width):round(u1 * width)] for row in picture[round(v0 * height):round(v1 * height)]]


def write_picture(mod_dir, image, material_name, picture):
    """Writes a picture as gui/1080p/single_textures/level_images/<image>.png with its .texture, and
    materials/ui/level_images/<material_name>.material, which draws it by the name image. Returns the material."""
    texture = 'gui/1080p/single_textures/level_images/%s' % image
    os.makedirs(os.path.dirname(os.path.join(mod_dir, texture)), exist_ok=True)
    write_png(os.path.join(mod_dir, texture + '.png'), picture)
    write(os.path.join(mod_dir, texture + '.texture'), sjson.dumps(gui_texture(texture, True)))
    material_resource = 'materials/ui/level_images/%s' % material_name
    write(os.path.join(mod_dir, material_resource + '.material'), sjson.dumps({image: gui_material(texture)}))
    return material_resource


def level_picture(mod_dir, name, source, mask_path):
    """Writes the map picture from source (rows of pixels): gui/1080p/single_textures/level_images/level_image_<name>.png and its .texture, and
    materials/ui/level_images/<name>.material. Returns the level_image and level_image_material to declare."""
    mask = read_png(mask_path)
    picture = cover(source, PICTURE_SIZE, PICTURE_SIZE)
    picture = [[(r, g, b, mask[y][x][3]) for x, (r, g, b, _) in enumerate(row)] for y, row in enumerate(picture)]

    image = 'level_image_%s' % name
    return image, write_picture(mod_dir, image, name, picture)


def image_picture(path):
    """An image file, read with ffmpeg, as rows of (r, g, b, a)."""
    size = subprocess.run(['ffprobe', '-v', 'error', '-select_streams', 'v:0', '-show_entries', 'stream=width,height',
                           '-of', 'csv=p=0', path], capture_output=True, text=True, check=True).stdout
    width, height = (int(n) for n in size.strip().split(','))
    data = subprocess.run(['ffmpeg', '-v', 'error', '-i', path, '-f', 'rawvideo', '-pix_fmt', 'rgba', '-'],
                          capture_output=True, check=True).stdout
    return [[tuple(data[4 * (y * width + x):4 * (y * width + x) + 4]) for x in range(width)] for y in range(height)]


def small_level_picture(mod_dir, name, source):
    """Writes the lobby browser's picture from source (rows of pixels), as Vermintide 2's small level pictures are: 97
    by 58, with a black edge 2 pixels wide. Its files are level_image_<name>_small and
    materials/ui/level_images/<name>_small.material. Returns the small_level_image and small_level_image_material to
    declare."""
    picture = cover(source, SMALL_PICTURE_SIZE[0] - 2 * SMALL_PICTURE_EDGE,
                    SMALL_PICTURE_SIZE[1] - 2 * SMALL_PICTURE_EDGE)
    black_row = [(0, 0, 0, 255)] * SMALL_PICTURE_SIZE[0]
    edge = [(0, 0, 0, 255)] * SMALL_PICTURE_EDGE
    picture = ([black_row] * SMALL_PICTURE_EDGE + [edge + row + edge for row in picture] +
               [black_row] * SMALL_PICTURE_EDGE)

    image = 'level_image_%s_small' % name
    return image, write_picture(mod_dir, image, name + '_small', picture)


def loading_screen(vt1_dir, mod_dir, name, package):
    """Writes the loading screen: its DDS, .texture and material. Returns the name to pass to the loading view."""
    texture_type = vt1_bundles.name_hash('texture')
    bundle_dir = os.path.join(vt1_dir, 'bundle')
    found = None

    for path in vt1_bundles.bundle_files(bundle_dir, '%016x' % vt1_bundles.name_hash(package)):
        for t, _, variants in vt1_bundles.resources(path):
            if t == texture_type and variants and variants[0]:
                found = variants[0]

    loading_name = 'loading_screen_%s' % name
    texture = 'gui/1080p/single_textures/loading_screens/%s' % loading_name
    os.makedirs(os.path.dirname(os.path.join(mod_dir, texture)), exist_ok=True)

    with open(os.path.join(mod_dir, texture + '.dds'), 'wb') as f:
        f.write(found)

    write(os.path.join(mod_dir, texture + '.texture'), sjson.dumps(gui_texture(texture, False, found[84:88].decode())))
    material = gui_material(texture)
    point_sample = dict(material, shader='gui:DIFFUSE_MAP:POINT_SAMPLE')
    write(os.path.join(mod_dir, 'materials/ui/loading_screens/%s.material' % loading_name),
          sjson.dumps({'loading_screen': material, 'loading_screen_point_sample': point_sample}))
    return loading_name


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('vt1_dir')
    parser.add_argument('mod_dir')
    parser.add_argument('name', help='the level\'s name, as well_watch')
    parser.add_argument('--atlas-uv', nargs=4, type=float,
                        help='the picture\'s uv00 and uv11 in gui_level_images_console_atlas, as the game\'s compiled script has them (the '
                             'released source code\'s are for another layout)')
    parser.add_argument('--atlas', help='a PNG of the atlas to cut the pictures from. The atlas\'s newest version is BC7, '
                                        'which this doesn\'t read. Blender does.')
    parser.add_argument('--mask', help='a 180 by 180 RGBA PNG whose alpha is the map\'s octagon')
    parser.add_argument('--loading-package',
                        help='the level\'s loading screen package, as resource_packages/loading_screens/loading_bg_courtyard')
    parser.add_argument('--small-only', action='store_true',
                        help='write only the lobby browser\'s picture, for a level whose other pictures are done')
    parser.add_argument('--source', help='an image to cut the lobby browser\'s picture from, instead of the atlas')
    args = parser.parse_args()

    if not args.atlas_uv and not (args.source and args.small_only):
        parser.error('--atlas-uv is needed, unless --source and --small-only are given')

    if args.source:
        source = image_picture(args.source)
    elif args.atlas:
        source = cut(image_picture(args.atlas), args.atlas_uv)
    else:
        source = atlas_picture(args.vt1_dir, args.atlas_uv)

    small_image, small_material = small_level_picture(args.mod_dir, args.name, source)
    print('small_level_image = "%s"\nsmall_level_image_material = "%s"' % (small_image, small_material))

    if args.small_only:
        return

    if not args.mask or not args.loading_package:
        parser.error('--mask and --loading-package are needed without --small-only')

    image, material = level_picture(args.mod_dir, args.name, source, args.mask)
    loading = loading_screen(args.vt1_dir, args.mod_dir, args.name, args.loading_package)
    print('level_image = "%s"\nlevel_image_material = "%s"\nloading screen: materials/ui/loading_screens/%s'
          % (image, material, loading))


if __name__ == '__main__':
    main()
