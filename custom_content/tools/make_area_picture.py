"""Makes the Custom Missions area's picture on the map: the vmb template's Workshop preview (tools/area_picture_source.png,
the mod's preview until it became a picture of the area's tile) in the map's 180 pixels, given the octagon of the Test
Level's picture (its alpha). It is written as
gui/1080p/single_textures/level_images/level_image_custom_content_area.png with a .texture and the material
materials/ui/level_images/custom_content_area.material, as the Test Level's picture is.

  make_area_picture.py <Test Level's picture PNG> <Custom Missions dir>

It needs ffmpeg.
"""
import os, subprocess, sys

SOURCE = 'tools/area_picture_source.png'
SIZE = 180

# The area screen draws the picture at 168/180 of its tile, and the tile's frame (map_frame_04) over the whole tile.
# The frame's wood is 18 of its 180 pixels deep, so it covers about 13 of the picture's 180 pixels on each side. The
# preview is scaled to INNER pixels so that all its text shows inside the frame. Around it, its own edge is mirrored
# out to the picture's edge.
INNER = 150
NAME = 'custom_content_area'
IMAGE = 'level_image_' + NAME
TEXTURE = 'gui/1080p/single_textures/level_images/' + IMAGE
MATERIAL = 'materials/ui/level_images/' + NAME

TEXTURE_SETTINGS = """android = {
	output = {
		format = "A8R8G8B8"
		mipmap_keep_original = false
	}
}
common = {
	input = {
		filename = "%s"
	}
	output = {
		apply_processing = true
		category = "texture_categories/gui"
		cut_alpha_threshold = 0.5
		enable_cut_alpha_threshold = false
		mipmap_filter = "kaiser"
		mipmap_filter_wrap_mode = "mirror"
		mipmap_num_largest_steps_to_discard = 0
		mipmap_num_smallest_steps_to_discard = 0
		srgb = true
		streamable = false
		streamable_mips = 0
	}
}
ios = {
	output = {
		format = "A8R8G8B8"
		mipmap_keep_original = false
	}
}
ps4 = {
	output = {
		format = "BC7"
		mipmap_keep_original = true
	}
}
win32 = {
	output = {
		format = "BC7"
		mipmap_keep_original = true
	}
}
xb1 = {
	output = {
		format = "BC7"
		mipmap_keep_original = true
	}
}
xb12 = {
	output = {
		format = "BC7"
		mipmap_keep_original = true
	}
}
"""

MATERIAL_SETTINGS = """%s = {
	material_contexts = {
		surface_material = ""
	}
	shader = "gui:DIFFUSE_MAP"
	textures = {
		diffuse_map = "%s"
	}
	variables = {
	}
}
"""


def rgba(path, filters):
    """An image read with ffmpeg through filters, as SIZE by SIZE RGBA bytes."""
    return subprocess.run(['ffmpeg', '-v', 'error', '-i', path, '-vf', filters, '-f', 'rawvideo', '-pix_fmt', 'rgba', '-'],
                          capture_output=True, check=True).stdout


def write(path, text):
    os.makedirs(os.path.dirname(path), exist_ok=True)

    with open(path, 'w', encoding='utf8', newline='\n') as f:
        f.write(text)


def main(mask_path, mod_dir):
    border = (SIZE - INNER) // 2
    picture = bytearray(rgba(os.path.join(mod_dir, SOURCE),
                             'scale=%d:%d:flags=area,pad=%d:%d:%d:%d,fillborders=left=%d:right=%d:top=%d:bottom=%d:mode=mirror' %
                             (INNER, INNER, SIZE, SIZE, border, border, border, border, border, border)))
    mask = rgba(mask_path, 'scale=%d:%d' % (SIZE, SIZE))

    # The octagon is the mask's alpha.
    picture[3::4] = mask[3::4]

    png = os.path.join(mod_dir, TEXTURE + '.png')
    os.makedirs(os.path.dirname(png), exist_ok=True)
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'rawvideo', '-pix_fmt', 'rgba', '-s', '%dx%d' % (SIZE, SIZE),
                    '-i', '-', png], input=bytes(picture), check=True)
    write(os.path.join(mod_dir, TEXTURE + '.texture'), TEXTURE_SETTINGS % TEXTURE)
    write(os.path.join(mod_dir, MATERIAL + '.material'), MATERIAL_SETTINGS % (IMAGE, TEXTURE))
    print('wrote', png)


if __name__ == '__main__':
    main(*sys.argv[1:])
