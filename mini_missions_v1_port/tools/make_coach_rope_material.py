"""Makes the material the escape coach's ropes are drawn with, so that they bend with their bones.

Vermintide 2's coach draws its ropes with units/materials/r/rope_scrolling, whose shader (shaders/basic_no_detail_scroll)
is instanced. An instanced mesh is drawn without its skin, so the ropes keep the shape they were modeled in, the open
door's, whatever their bones do. The game's skinned version of that shader (basic_no_detail_scroll_skinned_snow) leaves
out the INSTANCED and DEFERRED_DECALS_GROUP_1 options. This writes:

- levels/mini_missions_v1_port/units/materials/basic_no_detail_scroll_skinned.material: shaders/basic_no_detail_scroll
  without those two options;
- levels/mini_missions_v1_port/units/materials/rope_scrolling_skinned.material: units/materials/r/rope_scrolling with
  that shader as its parent.

  make_coach_rope_material.py <Modding Tools Content folder> <Mini-Missions folder>
"""
import os, sys

SHADER_SOURCE = 'shaders/basic_no_detail_scroll.material'
MATERIAL_SOURCE = 'units/materials/r/rope_scrolling.material'
FOLDER = 'levels/mini_missions_v1_port/units/materials'
SHADER = FOLDER + '/basic_no_detail_scroll_skinned'
MATERIAL = FOLDER + '/rope_scrolling_skinned'

# The output node's options to leave out, by their ids in core/stingray_renderer/output_nodes/standard_base
LEFT_OUT_OPTIONS = {
    'd1a42a54-0794-4d57-9aa0-eb35acb6b35c': 'INSTANCED',
    '979cb7cf-c255-42d0-a389-78fc0fb0539f': 'DEFERRED_DECALS_GROUP_1',
}


def read(content_dir, path):
    with open(os.path.join(content_dir, path), encoding='utf-8', newline='') as f:
        return f.read()


def write(mod_dir, path, text):
    full = os.path.join(mod_dir, path)
    os.makedirs(os.path.dirname(full), exist_ok=True)

    with open(full, 'w', encoding='utf-8', newline='\n') as f:
        f.write(text.replace('\r\n', '\n'))


def main(content_dir, mod_dir):
    lines = read(content_dir, SHADER_SOURCE).splitlines(keepends=True)
    left_out = [line for line in lines if line.strip().strip('"') in LEFT_OUT_OPTIONS]
    assert len(left_out) == len(LEFT_OUT_OPTIONS), 'the shader no longer has both options'
    write(mod_dir, SHADER + '.material', ''.join(line for line in lines if line not in left_out))

    material = read(content_dir, MATERIAL_SOURCE)
    parent = 'parent_material = "shaders/basic_no_detail_scroll"'
    assert parent in material, 'the rope material has another parent'
    write(mod_dir, MATERIAL + '.material', material.replace(parent, 'parent_material = "%s"' % SHADER))
    print('wrote', SHADER, 'and', MATERIAL)


if __name__ == '__main__':
    main(*sys.argv[1:])
