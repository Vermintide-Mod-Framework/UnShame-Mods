"""Makes the mod's Workshop picture, item_preview.png (512 by 512), from the levels' map pictures
(levels/mini_missions_v1_port/<level>/level_image.png).

The pictures go in a grid with no space between them or to the edges, on no background: the PNG is see-through around
the octagons. The missions that aren't available yet are faded. Vermintide's mark (tools/item_preview_icon.png) is
drawn over the middle.

Usage: make_item_preview.py
"""
import os, subprocess

HERE = os.path.dirname(os.path.abspath(__file__))
MOD = os.path.dirname(HERE)
LEVELS = os.path.join(MOD, 'levels', 'mini_missions_v1_port')

# The missions in the picture, row by row, and whether each is available
MISSIONS = [
    ('well_watch', True),
    ('waterfront', True),
    ('wheat_and_chaff', False),
    ('black_powder', False),
]
COLUMNS = 2
SIZE = 512

# A map picture is 180 by 180, and its octagon is the middle 168 by 168
OCTAGON_SIZE, OCTAGON_MARGIN = 168, 6

# A faded picture keeps this much of its brightness and of its colour. The rest of the brightness is DARK, a colour
# value from 0 to 255.
FADED_BRIGHTNESS = 0.4
FADED_COLOUR = 0.5
DARK = 14

# The icon in the middle of the picture, a see-through PNG, and the size its solid part is drawn at (its longer side)
ICON = os.path.join(HERE, 'item_preview_icon.png')
ICON_SIZE = 180
# How solid the icon is drawn, from 0 (not there) to 1
ICON_OPACITY = 0.65
# A pixel of the icon is solid from this alpha up. The icon has faint specks around it, which don't count.
SOLID_ALPHA = 128


def solid_box(path):
    """The box around an image's solid pixels, as (x0, y0, x1, y1), with x1 and y1 past the last pixel"""
    size = subprocess.run(['ffprobe', '-v', 'error', '-show_entries', 'stream=width,height', '-of', 'csv=p=0', path],
        check=True, capture_output=True, text=True).stdout.strip().split(',')
    width, height = int(size[0]), int(size[1])
    alpha = subprocess.run(['ffmpeg', '-v', 'error', '-i', path, '-vf', 'format=rgba,alphaextract', '-f', 'rawvideo',
        '-pix_fmt', 'gray', '-'], check=True, capture_output=True).stdout
    rows = [alpha[y * width:(y + 1) * width] for y in range(height)]
    ys = [y for y in range(height) if max(rows[y]) >= SOLID_ALPHA]
    xs = [x for x in range(width) if max(row[x] for row in rows) >= SOLID_ALPHA]

    return xs[0], ys[0], xs[-1] + 1, ys[-1] + 1


def main():
    tile = SIZE // COLUMNS
    out = os.path.join(MOD, 'item_preview.png')
    command = ['ffmpeg', '-y', '-loglevel', 'error', '-f', 'lavfi', '-i', 'color=c=black@0.0:s=%dx%d,format=rgba' % (SIZE, SIZE)]
    filters = []
    canvas = '0'

    for i, (level, available) in enumerate(MISSIONS):
        command += ['-i', os.path.join(LEVELS, level, 'level_image.png')]
        picture = 'format=rgba,crop=%d:%d:%d:%d,scale=%d:%d:flags=lanczos' % (
            OCTAGON_SIZE, OCTAGON_SIZE, OCTAGON_MARGIN, OCTAGON_MARGIN, tile, tile)

        if not available:
            # lutrgb leaves the alpha alone, so the octagon stays solid
            faded = 'val*%g+%g' % (FADED_BRIGHTNESS, DARK * (1 - FADED_BRIGHTNESS))
            picture += ",hue=s=%g,format=rgba,lutrgb=r='%s':g='%s':b='%s'" % (FADED_COLOUR, faded, faded, faded)

        filters.append('[%d]%s[p%d]' % (i + 1, picture, i))
        filters.append('[%s][p%d]overlay=%d:%d:format=auto[c%d]' % (canvas, i, i % COLUMNS * tile, i // COLUMNS * tile, i))
        canvas = 'c%d' % i

    # The icon is placed by the middle of its solid part
    x0, y0, x1, y1 = solid_box(ICON)
    scale = ICON_SIZE / max(x1 - x0, y1 - y0)
    command += ['-i', ICON]
    filters.append('[%d]format=rgba,scale=iw*%g:ih*%g:flags=lanczos,colorchannelmixer=aa=%g[icon]' % (
        len(MISSIONS) + 1, scale, scale, ICON_OPACITY))
    filters.append('[%s][icon]overlay=%d:%d:format=auto,format=rgba' % (
        canvas, round(SIZE / 2 - (x0 + x1) / 2 * scale), round(SIZE / 2 - (y0 + y1) / 2 * scale)))
    subprocess.run(command + ['-filter_complex', ';'.join(filters), '-frames:v', '1', out], check=True)
    print('wrote', out)


if __name__ == '__main__':
    main()
