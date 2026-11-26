// Natural Earth (world-atlas land-50m) verisini sadeleştirip index.html içine gömer.
// Kullanım: node tools/build-land.js <land-50m.json yolu>
const fs = require('fs'), path = require('path');
const topo = JSON.parse(fs.readFileSync(process.argv[2], 'utf8'));
const [sx, sy] = topo.transform.scale, [tx, ty] = topo.transform.translate;
const arcs = topo.arcs.map(a => { let x = 0, y = 0; return a.map(([dx, dy]) => { x += dx; y += dy; return [x * sx + tx, y * sy + ty]; }); });
const arc = i => i >= 0 ? arcs[i] : arcs[~i].slice().reverse();
function ringOf(ids) { const r = []; ids.forEach((i, j) => { const a = arc(i); r.push(...(j ? a.slice(1) : a)); }); return r; }
function dp(pts, tol) { // Douglas-Peucker
  if (pts.length < 4) return pts;
  const keep = new Uint8Array(pts.length); keep[0] = keep[pts.length - 1] = 1;
  // Kapalı halkada ilk ve son nokta aynıdır: önce en uzak noktayı sabitle
  let far = 1, fd = 0;
  for (let i = 1; i < pts.length - 1; i++) { const d = Math.hypot(pts[i][0] - pts[0][0], pts[i][1] - pts[0][1]); if (d > fd) { fd = d; far = i; } }
  keep[far] = 1;
  const st = [[0, far], [far, pts.length - 1]];
  while (st.length) {
    const [a, b] = st.pop(); let md = 0, mi = -1;
    const [x1, y1] = pts[a], [x2, y2] = pts[b], dx = x2 - x1, dy = y2 - y1, L = Math.hypot(dx, dy) || 1e-9;
    for (let i = a + 1; i < b; i++) { const d = Math.abs(dy * pts[i][0] - dx * pts[i][1] + x2 * y1 - y2 * x1) / L; if (d > md) { md = d; mi = i; } }
    if (md > tol) { keep[mi] = 1; st.push([a, mi], [mi, b]); }
  }
  return pts.filter((_, i) => keep[i]);
}
const area = r => { let s = 0; for (let i = 0; i < r.length; i++) { const [a, b] = r[i], [c, d] = r[(i + 1) % r.length]; s += a * d - c * b; } return Math.abs(s / 2); };
const rings = [];
topo.objects.land.geometries.forEach(g => {
  const polys = g.type === 'Polygon' ? [g.arcs] : g.arcs;
  polys.forEach(p => p.forEach(ids => rings.push(ringOf(ids))));
});
let out = [], npts = 0;
for (const r of rings) {
  const a = area(r);
  if (a < 0.015) continue;                 // çok küçük adacıkları at (Guam ~0.05 kalır)
  const s = dp(r, a > 50 ? 0.09 : 0.04);
  if (s.length < 4) continue;
  let px = 0, py = 0;
  const enc = s.map(([x, y]) => { const X = Math.round(x * 10), Y = Math.round(y * 10), d = [X - px, Y - py]; px = X; py = Y; return d.join(','); });
  out.push(enc.join(',')); npts += s.length;
}
const data = out.join(';');
const file = path.join(__dirname, '..', 'index.html');
let html = fs.readFileSync(file, 'utf8');
const re = /(\/\/ <LAND>\n)[\s\S]*?(\n\/\/ <\/LAND>)/;
if (!re.test(html)) throw new Error('index.html içinde // <LAND> ... // </LAND> işaretleri yok');
html = html.replace(re, (_, a, b) => a + 'const LAND_DATA = "' + data + '";' + b);
fs.writeFileSync(file, html);
console.log('halkalar:', out.length, 'nokta:', npts, 'boyut:', (data.length / 1024).toFixed(0) + ' KB');
