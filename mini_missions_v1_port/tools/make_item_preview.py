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

# The icon in the middle of the picture, a see-through PNG, and the size it is drawn at
ICON = os.path.join(HERE, 'item_preview_icon.png')
ICON_SIZE = 200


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

    command += ['-i', ICON]
    filters.append('[%d]format=rgba,scale=%d:%d:flags=lanczos[icon]' % (len(MISSIONS) + 1, ICON_SIZE, ICON_SIZE))
    filters.append('[%s][icon]overlay=(W-w)/2:(H-h)/2:format=auto,format=rgba' % canvas)
    subprocess.run(command + ['-filter_complex', ';'.join(filters), '-frames:v', '1', out], check=True)
    print('wrote', out)


if __name__ == '__main__':
    main()
