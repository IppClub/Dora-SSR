const fs = require('node:fs');
const path = require('node:path');
const {Clipper, ClipperOffset, ClipType, EndType, JoinType, PolyType, PolyFillType, PolyTree} = require('clipper-lib');
const svgpath = require('svgpath');
const lucide = require('lucide-static/package.json');
const iconNodes = require('lucide-static/icon-nodes.json');

const assets = path.resolve(__dirname, '../../Assets');
const resources = path.join(assets, 'Image/GoUI');
const manifest = JSON.parse(fs.readFileSync(path.join(resources, 'icons.json'), 'utf8'));
if (lucide.version !== manifest.version) throw new Error(`Icon manifest requires Lucide ${manifest.version}`);

// Clipper works on integers. Curves and round joins each contribute at most 0.01 SVG units of flattening error.
const grid = 10000;
const tolerance = 0.01;
const strokeRadius = manifest.strokeWidth / 2;
const round = value => Math.round(value * 1000) / 1000;
const integerPoint = ([x, y]) => ({X: Math.round(x * grid), Y: Math.round(y * grid)});

function distanceToChord([x, y], [ax, ay], [bx, by]) {
  const dx = bx - ax, dy = by - ay;
  const t = Math.max(0, Math.min(1, ((x - ax) * dx + (y - ay) * dy) / (dx * dx + dy * dy || 1)));
  return Math.hypot(x - ax - t * dx, y - ay - t * dy);
}

function flattenCubic(points, a, b, c, d) {
  if (Math.max(distanceToChord(b, a, d), distanceToChord(c, a, d)) <= tolerance) {
    points.push(d);
    return;
  }
  const midpoint = (p, q) => [(p[0] + q[0]) / 2, (p[1] + q[1]) / 2];
  const ab = midpoint(a, b), bc = midpoint(b, c), cd = midpoint(c, d);
  const abc = midpoint(ab, bc), bcd = midpoint(bc, cd);
  const mid = midpoint(abc, bcd);
  flattenCubic(points, a, ab, abc, mid);
  flattenCubic(points, mid, bcd, cd, d);
}

function strokePath(offset, d) {
  const parsed = svgpath(d);
  if (parsed.err) throw new Error(parsed.err);
  let points = [];
  const finish = closed => {
    if (points.length > 1) {
      offset.AddPath(points.map(integerPoint), JoinType.jtRound, closed ? EndType.etClosedLine : EndType.etOpenRound);
    }
    points = [];
  };
  parsed.abs().unshort().unarc().iterate(([command, ...v], index, x, y) => {
    switch (command) {
      case 'M': finish(false); points.push(v); break;
      case 'L': points.push(v); break;
      case 'H': points.push([v[0], y]); break;
      case 'V': points.push([x, v[0]]); break;
      case 'C': flattenCubic(points, [x, y], v.slice(0, 2), v.slice(2, 4), v.slice(4, 6)); break;
      case 'Z': {
        const start = points[0];
        finish(true);
        points.push(start);
        break;
      }
      default: throw new Error(`Unsupported SVG path command ${command} in ${d}`);
    }
  });
  finish(false);
}

// Circles and rounded rectangles have exact parallel outlines. Construct both sides directly, including holes.
function roundedContour(x, y, w, h, radius) {
  if (radius === 0) return [[x, y], [x + w, y], [x + w, y + h], [x, y + h]].map(integerPoint);
  const quarter = Math.PI / 2;
  const steps = Math.max(1, Math.ceil(quarter / (2 * Math.acos(Math.max(-1, 1 - tolerance / radius)))));
  const centers = [[x + w - radius, y + radius], [x + w - radius, y + h - radius],
    [x + radius, y + h - radius], [x + radius, y + radius]];
  const ring = [];
  centers.forEach(([cx, cy], corner) => {
    for (let i = 0; i <= steps; i++) {
      const angle = (corner - 1 + i / steps) * quarter;
      ring.push(integerPoint([cx + radius * Math.cos(angle), cy + radius * Math.sin(angle)]));
    }
  });
  return ring;
}

function outline(upstream) {
  const nodes = iconNodes[upstream];
  if (!nodes) throw new Error(`Unknown Lucide icon: ${upstream}`);
  const offset = new ClipperOffset(2, tolerance * grid);
  const regions = [];
  for (const [type, a] of nodes) {
    if (type === 'path') {
      strokePath(offset, a.d);
      continue;
    }
    let x, y, w, h, r;
    if (type === 'circle') {
      r = Number(a.r);
      x = Number(a.cx) - r; y = Number(a.cy) - r; w = h = 2 * r;
    } else if (type === 'rect') {
      x = Number(a.x ?? 0); y = Number(a.y ?? 0); w = Number(a.width); h = Number(a.height);
      r = Number(a.rx ?? a.ry ?? 0);
      if (Number(a.ry ?? r) !== r) throw new Error(`Unequal corner radii in ${upstream}`);
      r = Math.min(r, w / 2, h / 2);
    } else throw new Error(`Unsupported SVG shape ${type} in ${upstream}`);
    const s = strokeRadius;
    regions.push(roundedContour(x - s, y - s, w + 2 * s, h + 2 * s, r + s));
    if (w > 2 * s && h > 2 * s) {
      regions.push(roundedContour(x + s, y + s, w - 2 * s, h - 2 * s, Math.max(0, r - s)).reverse());
    }
  }
  const paths = [];
  offset.Execute(paths, strokeRadius * grid);
  const clipper = new Clipper();
  clipper.StrictlySimple = true;
  clipper.AddPaths(regions.concat(paths), PolyType.ptSubject, true);
  const tree = new PolyTree();
  clipper.Execute(ClipType.ctUnion, tree, PolyFillType.pftNonZero, PolyFillType.pftNonZero);
  return tree;
}

// Fit a sparse closed outline without moving sharp corners or rounding off narrow notches.
function simplifyBoundary(contour) {
  const tol = 0.04;
  const raw = Clipper.CleanPolygon(contour, grid * 0.005);
  const points = raw.map(p => [p.X / grid, p.Y / grid]);
  const count = points.length;
  const at = index => points[index % count];
  const turns = points.map(([x, y], i) => {
    const [px, py] = at(i + count - 1), [qx, qy] = at(i + 1);
    return Math.atan2((x - px) * (qy - y) - (y - py) * (qx - x), (x - px) * (qx - x) + (y - py) * (qy - y));
  });
  const anchors = turns.flatMap((turn, i) => Math.abs(turn) >= Math.PI / 6 ? [i] : []);
  if (!anchors.length) anchors.push(0);
  anchors.push(anchors[0] + count);
  const selected = [];
  for (let i = 1; i < anchors.length; i++) {
    let first = anchors[i - 1];
    const last = anchors[i];
    while (first < last) {
      let next = first + 1;
      while (next < last) {
        const end = at(next + 1);
        let k = first + 1;
        while (k <= next && distanceToChord(at(k), at(first), end) <= tol) k++;
        if (k <= next) break;
        next++;
      }
      selected.push(first);
      first = next;
    }
  }
  if (selected.length < 3) return raw.map((p, i) => ({...p, turn: turns[i]}));

  // The signed area between an arc and its chord gives the mean perpendicular displacement.
  // Share that area across the adjacent chords to avoid shrinking circles and curved strokes.
  const sides = selected.map((start, i) => {
    const stop = selected[i + 1] ?? selected[0] + count;
    const [ax, ay] = at(start), [bx, by] = at(stop);
    let twiceArea = 0;
    for (let j = start; j < stop; j++) {
      const [x, y] = at(j), [u, v] = at(j + 1);
      twiceArea += (x - ax) * (v - ay) - (y - ay) * (u - ax);
    }
    const length = Math.hypot(bx - ax, by - ay);
    return {length, twiceArea, nx: (by - ay) / length, ny: (ax - bx) / length};
  });
  return selected.map((index, i) => {
    const turn = turns[index % count];
    const [x, y] = at(index);
    if (Math.abs(turn) >= Math.PI / 6) return {...raw[index % count], turn};
    const a = sides[(i + sides.length - 1) % sides.length], b = sides[i];
    const distance = (a.twiceArea + b.twiceArea) / (2 * (a.length + b.length));
    const divisor = 1 + a.nx * b.nx + a.ny * b.ny;
    const dx = distance * (a.nx + b.nx) / divisor, dy = distance * (a.ny + b.ny) / divisor;
    const limit = Math.min(1, tol / (Math.hypot(dx, dy) || 1));
    return {...integerPoint([x + limit * dx, y + limit * dy]), turn};
  });
}

function tessellate(tree, {default: earcut, deviation, refine}) {
  const mesh = {vertices: [], rings: [], indices: [], corners: []};
  const normal = (a, b) => {
    const dx = b.X - a.X, dy = b.Y - a.Y;
    const length = Math.hypot(dx, dy);
    return [dy / length, -dx / length];
  };
  function polygon(node) {
    const base = mesh.vertices.length / 4;
    const xy = [], holes = [];
    for (const boundary of [node, ...node.Childs()]) {
      // Clipper returns positive outer rings and negative holes; the right normal always points out of the ink.
      const ring = simplifyBoundary(boundary.Contour());
      if (ring.length < 3 || (Clipper.Area(ring) > 0) === boundary.IsHole()) throw new Error('Invalid icon contour');
      if (boundary.IsHole()) holes.push(xy.length / 2);
      mesh.rings.push(ring.length);
      for (let i = 0; i < ring.length; i++) {
        const p = ring[i];
        const a = normal(ring[(i + ring.length - 1) % ring.length], p);
        const b = normal(p, ring[(i + 1) % ring.length]);
        const turn = p.turn;
        if (turn <= -Math.PI / 6) {
          mesh.corners.push(mesh.vertices.length / 4, Math.round(255 * (0.5 - turn / (2 * Math.PI))));
        }
        const divisor = 1 + a[0] * b[0] + a[1] * b[1];
        const nx = round((a[0] + b[0]) / divisor), ny = round((a[1] + b[1]) / divisor);
        if (!Number.isFinite(nx) || !Number.isFinite(ny)) throw new Error('Degenerate icon join');
        const x = round(p.X / grid), y = round(p.Y / grid);
        xy.push(x, y);
        mesh.vertices.push(x, y, nx, ny);
      }
    }
    const indices = earcut(xy, holes);
    refine(indices, xy); // Avoid thin ears that would flip when moving the antialiasing boundary.
    if (deviation(xy, holes, 2, indices) > 1e-9) throw new Error('Icon triangulation lost coverage');
    for (const i of indices) mesh.indices.push(i + base);
    for (const hole of node.Childs()) for (const island of hole.Childs()) polygon(island);
  }
  for (const node of tree.Childs()) polygon(node);
  return mesh;
}

async function generate() {
  const earcut = await import('earcut');
  const meshes = {};
  for (const [name, upstream] of Object.entries(manifest.icons)) meshes[name] = tessellate(outline(upstream), earcut);
  const types = [
    '// Generated by Tools/design/export-go-icons.cjs from Lucide ' + lucide.version + '.',
    '// Source names and licenses are in Assets/Image/GoUI.',
    `export const goIconSize = ${manifest.size};`,
    '',
    'export interface GoIconMesh {',
    '\tvertices: number[]; // x, y, outward miter nx, ny in SVG coordinates',
    '\trings: number[]; // vertex counts of consecutive closed boundaries',
    '\tindices: number[]; // zero-based triangles indexing vertices',
    '\tcorners: number[]; // index and midline alpha byte pairs for sharp concave corners',
    '}',
    '',
    'export type GoIconName =',
    Object.keys(meshes).map(name => '\t| ' + JSON.stringify(name)).join('\n') + ';',
    '',
    'export const goIconMeshes: Record<GoIconName, GoIconMesh> = {',
    ...Object.entries(meshes).flatMap(([name, mesh]) => [
      '\t' + JSON.stringify(name) + ': {',
      ...Object.entries(mesh).map(([field, values]) => '\t\t' + field + ': ' + JSON.stringify(values) + ','),
      '\t},',
    ]),
    '};',
    '',
  ];
  fs.writeFileSync(path.join(assets, 'Script/Dev/Mobile/GoIconPaths.ts'), types.join('\n'));
  fs.copyFileSync(path.join(path.dirname(require.resolve('lucide-static/package.json')), 'LICENSE'),
    path.join(resources, 'Lucide-LICENSE.txt'));
  console.log(`Generated meshes for ${Object.keys(meshes).length} Go icons from Lucide ${lucide.version}.`);
}

generate().catch(error => { console.error(error); process.exitCode = 1; });
