"""Makes the still animation the escape coach's state machine plays, so that the coach has an animation blender, which
skins its ropes: levels/mini_missions_v1_port/units/prop_armoured_coach_01_enterable_idle.bsi. It is Vermintide 2's coach
animation (in units/props/armoured_coach/prop_armoured_coach_01.bsi of the Content) at its first frame, the open door,
held for two frames, for every node, with the coach's node tree, as the Termite windlass's still animation is
(units/architecture/termite/anims/termite_windlass_01.bsi).

  make_coach_rope_animation.py <Modding Tools Content folder> <Mini-Missions folder>
"""
import os, re, struct, sys, zlib

SOURCE = 'units/props/armoured_coach/prop_armoured_coach_01.bsi'
TARGET = 'levels/mini_missions_v1_port/units/prop_armoured_coach_01_enterable_idle.bsi'
# A two frame animation at the coach animation's frame rate
TIMES = 'times = [ 0 0.0333333 ]'


def read_bsi(path):
    data = open(path, 'rb').read()

    if data[:4] == b'bsiz':
        data = zlib.decompress(data[8:])

    return data.decode('utf-8')


def write_bsi(path, text):
    data = text.encode('utf-8')

    with open(path, 'wb') as f:
        f.write(b'bsiz' + struct.pack('<I', len(data)) + zlib.compress(data, 9))


def first_frame(animation):
    """An animation entry of the bsi, cut to its first frame, held for two frames."""
    stride = int(re.search(r'stride = (\d+)', animation).group(1))
    values_per_frame = stride // 4
    data = re.search(r'data = \[ ([^\]]*) \]', animation)
    first = ' '.join(data.group(1).split()[:values_per_frame])
    animation = animation[:data.start()] + 'data = [ %s %s ]' % (first, first) + animation[data.end():]
    animation = re.sub(r'size = \d+', 'size = 2', animation)

    return re.sub(r'times = \[[^\]]*\]', TIMES, animation)


def main(content_dir, mod_dir):
    text = read_bsi(os.path.join(content_dir, SOURCE))
    animations_start = text.index('animations = [ {')
    animations_end = text.index('\ngeometries = {')
    animations = text[animations_start + len('animations = [ {'):animations_end].rstrip()

    # The entries are separated by "} {" at the list's level, and the list ends with "} ]".
    assert animations.endswith('} ]')
    entries = re.split(r'\n\t\} \{\n', animations[:-len('} ]')])
    entries = [first_frame(entry) for entry in entries]

    nodes_start = text.index('\nnodes = {')
    nodes_end = text.index('\nskins = {')
    source_path = re.search(r'\nsource_path = "[^"]*"', text).group(0)

    result = 'animations = [ {' + '\n\t} {\n'.join(entries) + '} ]' + text[nodes_start:nodes_end] + source_path + '\n'
    write_bsi(os.path.join(mod_dir, TARGET), result)
    print('wrote', TARGET, len(entries), 'nodes')


if __name__ == '__main__':
    main(*sys.argv[1:])
