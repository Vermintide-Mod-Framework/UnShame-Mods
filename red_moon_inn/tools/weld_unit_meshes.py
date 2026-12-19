"""Closes the cracks where a ported unit's meshes meet. Vermintide 1 keeps each mesh's vertices relative to its own node,
so the borders of two meshes that should meet can miss each other by a fraction of a millimetre, and a mesh's corner can
sit partway along the other mesh's edge. Both leave a thin crack that shows what is behind. Waterfront's harbour water
has them.

The .bsi is changed in place. A border vertex near a border vertex of another mesh is moved onto it. An edge of a mesh
that has another mesh's border vertex partway along it is split there: its triangle becomes two, and the new vertex's
values are taken from the edge's ends.

  weld_unit_meshes.py <unit .bsi> [--tolerance <metres>]
"""
import argparse, collections, struct, zlib

import sjson


def read_bsi(path):
    data = open(path, 'rb').read()
    return sjson.loads(zlib.decompress(data[8:]).decode() if data[:4] == b'bsiz' else data.decode())


def write_bsi(path, bsi):
    text = sjson.dumps(bsi).encode()
    with open(path, 'wb') as f:
        f.write(b'bsiz' + struct.pack('<I', len(text)) + zlib.compress(text, 9))


def node_matrices(nodes, out=None):
    """{geometry: its node's local matrix}."""
    out = {} if out is None else out

    for node in nodes.values():
        for geometry in node.get('geometries') or []:
            out[geometry] = node['local']

        node_matrices(node.get('children', {}), out)

    return out


def to_world(m, p):
    return tuple(p[0] * m[i] + p[1] * m[4 + i] + p[2] * m[8 + i] + m[12 + i] for i in range(3))


def to_local(m, p):
    """The inverse of to_world: the matrix's rotation and scale, then its translation."""
    q = [p[i] - m[12 + i] for i in range(3)]
    a = [[m[0], m[4], m[8]], [m[1], m[5], m[9]], [m[2], m[6], m[10]]]
    det = (a[0][0] * (a[1][1] * a[2][2] - a[1][2] * a[2][1]) - a[0][1] * (a[1][0] * a[2][2] - a[1][2] * a[2][0])
           + a[0][2] * (a[1][0] * a[2][1] - a[1][1] * a[2][0]))
    inverse = [[(a[(j + 1) % 3][(i + 1) % 3] * a[(j + 2) % 3][(i + 2) % 3]
                 - a[(j + 1) % 3][(i + 2) % 3] * a[(j + 2) % 3][(i + 1) % 3]) / det for j in range(3)] for i in range(3)]
    return tuple(sum(inverse[i][j] * q[j] for j in range(3)) for i in range(3))


class Mesh:
    def __init__(self, name, geometry, matrix):
        self.name, self.geometry, self.matrix = name, geometry, matrix
        self.position_stream = next(k for k, s in enumerate(geometry['streams'])
                                    if s['channels'][0]['name'] == 'POSITION')

    def stream_values(self, k, vertex):
        s = self.geometry['streams'][k]
        width = s['stride'] // 4
        return s['data'][vertex * width:(vertex + 1) * width]

    def world(self, vertex):
        return to_world(self.matrix, self.stream_values(self.position_stream, vertex))

    def set_world(self, vertex, p):
        s = self.geometry['streams'][self.position_stream]
        s['data'][vertex * 3:vertex * 3 + 3] = list(to_local(self.matrix, p))

    def triangles(self):
        indices = self.geometry['indices']['streams'][0]
        return [indices[i:i + 3] for i in range(0, len(indices), 3)]

    def border(self, tolerance):
        """The edges used by one triangle only, as (vertex, vertex). Vertices in the same place count as one."""
        def key(v):
            return tuple(round(x / tolerance) for x in self.world(v))

        uses = collections.Counter()
        edges = {}

        for triangle in self.triangles():
            for a, b in zip(triangle, triangle[1:] + triangle[:1]):
                edge = frozenset((key(a), key(b)))
                uses[edge] += 1
                edges[edge] = (a, b)

        return [edges[e] for e, n in uses.items() if n == 1]

    def split(self, a, b, t, p):
        """Splits the triangle with edge a-b at t along it, with the new vertex at world position p."""
        indices = self.geometry['indices']['streams'][0]

        for k in range(0, len(indices), 3):
            triangle = indices[k:k + 3]

            for n in range(3):
                if (triangle[n], triangle[(n + 1) % 3]) in ((a, b), (b, a)):
                    first, second, other = triangle[n], triangle[(n + 1) % 3], triangle[(n + 2) % 3]
                    break
            else:
                continue

            new = self.add_vertex(first, second, t if first == a else 1 - t, p)
            indices[k:k + 3] = [first, new, other]
            self.add_triangle(k // 3, [new, second, other])
            return

        raise ValueError('%s: no triangle has the edge %d-%d' % (self.name, a, b))

    def add_vertex(self, a, b, t, p):
        """A vertex whose values lie t from vertex a to vertex b, at world position p."""
        for k, s in enumerate(self.geometry['streams']):
            va, vb = self.stream_values(k, a), self.stream_values(k, b)
            s['data'] += [x + (y - x) * t for x, y in zip(va, vb)]
            s['size'] += 1

        new = self.geometry['streams'][0]['size'] - 1
        self.set_world(new, p)
        return new

    def add_triangle(self, beside, triangle):
        """Adds a triangle with the material and smoothing of triangle number beside."""
        indices = self.geometry['indices']
        number = len(indices['streams'][0]) // 3
        # The streams' index lists are one list here (see weld), so this adds the triangle to all of them
        indices['streams'][0] += triangle
        indices['size'] += 3
        self.geometry['smoothing'].append(self.geometry['smoothing'][beside])

        for material in self.geometry['materials']:
            if beside in material['primitives']:
                material['primitives'].append(number)


def distance(p, q):
    return sum((x - y) ** 2 for x, y in zip(p, q)) ** 0.5


def weld(bsi, tolerance):
    """Welds the meshes' borders. Returns how many vertices were moved and how many edges were split."""
    matrices = node_matrices(bsi['nodes'])
    meshes = [Mesh(n, g, matrices[n]) for n, g in sorted(bsi['geometries'].items())]

    # Streams that share one index list in the file are written as one list here, so an added triangle is added to all
    for mesh in meshes:
        streams = mesh.geometry['indices']['streams']
        mesh.geometry['indices']['streams'] = [streams[0]] * len(streams)

    moved = 0
    placed = []

    for mesh in meshes:
        border_vertices = {v for edge in mesh.border(tolerance) for v in edge}
        own = []

        for v in range(mesh.geometry['streams'][mesh.position_stream]['size']):
            if v not in border_vertices:
                continue

            p = mesh.world(v)
            target = next((q for q in placed if 0 < distance(p, q) <= tolerance), None)

            if target is not None:
                mesh.set_world(v, target)
                moved += 1
            else:
                own.append(p)

        placed += own

    split = 0
    changed = True

    while changed:
        changed = False

        for mesh in meshes:
            points = {other.world(v) for other in meshes if other is not mesh
                      for edge in other.border(tolerance) for v in edge}

            for a, b in mesh.border(tolerance):
                pa, pb = mesh.world(a), mesh.world(b)
                length = distance(pa, pb)

                for p in points:
                    t = sum((p[i] - pa[i]) * (pb[i] - pa[i]) for i in range(3)) / (length * length)

                    if not tolerance < t * length < length - tolerance:
                        continue

                    on_edge = tuple(pa[i] + (pb[i] - pa[i]) * t for i in range(3))

                    if distance(p, on_edge) <= tolerance:
                        mesh.split(a, b, t, p)
                        split += 1
                        changed = True
                        break

                if changed:
                    break

            if changed:
                break

    for mesh in meshes:
        streams = mesh.geometry['indices']['streams']
        mesh.geometry['indices']['streams'] = [list(streams[0]) for _ in streams]

    return moved, split


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('bsi', help='the unit\'s .bsi, changed in place')
    parser.add_argument('--tolerance', type=float, default=0.002, help='how far apart borders that should meet can be')
    args = parser.parse_args()

    bsi = read_bsi(args.bsi)
    moved, split = weld(bsi, args.tolerance)
    write_bsi(args.bsi, bsi)
    print('%d border vertices moved onto another mesh\'s, %d edges split.' % (moved, split))


if __name__ == '__main__':
    main()
