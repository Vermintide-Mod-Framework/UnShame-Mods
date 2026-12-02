"""Makes a level's loading screen picture, gui/1080p/single_textures/loading_screens/loading_screen_<level>.png, from a
screenshot of the level (tools/loading_screen_<level>_source.webp, 1920 by 1080).

The game's loading screen pictures are dark at the top and the bottom, where the loading view writes its text: black bands
with ragged edges, baked into the picture. These are the keep's (loading_screen_15): in each column, the band ends where
the keep's picture stops being black, and the picture then fades in over FADE rows, as the keep's does. Red Moon Inn's
tools/make_loading_screen.py makes the inn's the same way.

Usage: make_loading_screen.py <Modding Tools Content's content folder> <level>
"""
import array, os, subprocess, sys

HERE = os.path.dirname(os.path.abspath(__file__))
LOADING_SCREENS = os.path.join(os.path.dirname(HERE), 'gui', '1080p', 'single_textures', 'loading_screens')
KEEP = os.path.join('gui', '1080p', 'single_textures', 'loading_screens', 'loading_screen_15.png')

W, H = 1920, 1080
# How bright a pixel of the keep's picture is where its band stops being black (0 to 255)
BLACK = 4
# Where to look for the bands' edges: above this row for the top one, below the other for the bottom one
TOP_LIMIT, BOTTOM_LIMIT = 300, 700
# Over how many rows the picture fades in from a band's edge
FADE = 36
# Each column's edge is the median of this many columns around it, so the picture under the band doesn't move it
EDGE_COLUMNS = 9


def run(*command, **kwargs):
    return subprocess.run(command, check=True, **kwargs)


def gray(path):
    return run('ffmpeg', '-v', 'error', '-i', path, '-vf', 'format=gray', '-f', 'rawvideo', '-', capture_output=True).stdout


def edges(keep):
    top, bottom = [], []

    for x in range(W):
        top.append(next((y for y in range(TOP_LIMIT) if keep[y * W + x] > BLACK), TOP_LIMIT))
        bottom.append(next((y for y in range(H - 1, BOTTOM_LIMIT, -1) if keep[y * W + x] > BLACK), BOTTOM_LIMIT))

    def median(values, x):
        around = sorted(values[max(0, x - EDGE_COLUMNS // 2):x + EDGE_COLUMNS // 2 + 1])
        return around[len(around) // 2]

    return [median(top, x) for x in range(W)], [median(bottom, x) for x in range(W)]


def smoothstep(t):
    t = min(max(t, 0.0), 1.0)
    return t * t * (3 - 2 * t)


def main():
    content, level = sys.argv[1], sys.argv[2]
    source = os.path.join(HERE, 'loading_screen_%s_source.webp' % level)
    out = os.path.join(LOADING_SCREENS, 'loading_screen_%s.png' % level)
    keep = gray(os.path.join(content, KEEP))
    top, bottom = edges(keep)
    band = array.array('B', bytes(W * H))

    for x in range(W):
        for y in range(H):
            band[y * W + x] = round(255 * smoothstep((y - top[x]) / FADE) * smoothstep((bottom[x] - y) / FADE))

    mask = os.path.join(HERE, '.band.png')

    try:
        run('ffmpeg', '-y', '-loglevel', 'error', '-f', 'rawvideo', '-pix_fmt', 'gray', '-s', '%dx%d' % (W, H), '-i', '-', mask,
            input=band.tobytes())
        run('ffmpeg', '-y', '-loglevel', 'error', '-i', source, '-i', mask, '-filter_complex',
            '[1:v]format=gbrp[band];[0:v]format=gbrp[picture];[picture][band]blend=all_mode=multiply,format=rgba', out)
    finally:
        if os.path.exists(mask):
            os.remove(mask)

    print('wrote', out, '; the bands end at rows %d to %d and %d to %d' % (min(top), max(top), min(bottom), max(bottom)))


if __name__ == '__main__':
    main()
