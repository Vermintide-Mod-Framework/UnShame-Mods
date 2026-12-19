"""Ports the shipped mod's pictures from its scripts bundle into the level's pictures, which vmb made as placeholders:
the loading screen, and the mission's picture on the map, from the shipped mod's picture atlas.

The atlas and the loading screen are BC7 textures. The mission's picture is the atlas's lotr_helms_deep_level_image
(picture_atlas.lua), an octagon of 168 by 168 like the game's mission pictures. The shipped mod had no small picture
for the lobby browser, so the level keeps its placeholder.

Usage:
  port_pictures.py <source dir>
"""
import argparse, os, sys

sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', '..', 'red_moon_inn', 'tools'))

import graph_materials
import vt1_bundles
from import_sdk_project import MOD_DIR
from vt1_bundles import name_hash

SCRIPTS_BUNDLE = 'mod/ef7b8c137c205a53.mod_bundle'
LEVEL_FOLDER = 'levels/the_last_stronghold/the_last_stronghold'

# The loading screen's and the atlas's textures, by their hashes: their names aren't in the shipped files
LOADING_SCREEN = 0x5f7c427ae0622639
ATLAS = 0xa0eadc1ff3320965
# The mission's picture in the atlas: its first texel and its size
LEVEL_IMAGE = (188, 2, 168, 168)


def crop(width, channels, x, y, w, h):
    return [b''.join(bytes(channel[(y + row) * width + x:(y + row) * width + x + w]) for row in range(h))
            for channel in channels]


def port(source):
    textures = {name: variants[0] for type_hash, name, variants in
                vt1_bundles.resources(os.path.join(source, SCRIPTS_BUNDLE)) if type_hash == name_hash('texture')}
    folder = os.path.join(MOD_DIR, LEVEL_FOLDER)

    width, height, channels = graph_materials.decode(textures[LOADING_SCREEN])
    graph_materials.write_png(os.path.join(folder, 'loading_screen.png'), width, height, channels)

    width, height, channels = graph_materials.decode(textures[ATLAS])
    x, y, w, h = LEVEL_IMAGE
    graph_materials.write_png(os.path.join(folder, 'level_image.png'), w, h, crop(width, channels, x, y, w, h))
    return ['loading_screen.png and level_image.png are the shipped mod\'s']


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('source', help='the folder with the SDK project and the shipped mod')
    args = parser.parse_args()

    for line in port(args.source):
        print(line)


if __name__ == '__main__':
    main()
