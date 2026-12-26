// The open land around the old valley: hills, lakes, roads and every place worth walking to. x east, z south, 1 unit = 1 metre.
import { fbm, vnoise, ridge } from './engine.js';
const ss = (x, a, b) => { const t = Math.min(1, Math.max(0, (x - a) / (b - a))); return t * t * (3 - 2 * t); }, mix = (a, b, t) => a + (b - a) * t;
export const GX = -384, GZ = -512, GN = 768; // the height map
export const EDGE = { x: 336, s: 210, n: -466 };
// id, name, x, z, flat radius, height (null: whatever the hill is there)
export const SITES = [
  ['fold', 'Shepherd’s Fold', -128, 62, 17, null], ['keep', 'The Old Keep', -205, 150, 24, 13], ['wagons', 'The Nine Wagons', 70, 128, 16, null], ['pier', 'Oakmere', 152, 86, 9, .5], ['mill', 'Dunmore’s Mill', 128, -8, 13, 7],
  ['stones', 'The Listening Stones', -262, 40, 16, 15], ['redcap', 'Redcap Camp', -232, -48, 18, null], ['burnt', 'Ashfield Farm', 262, -12, 17, null], ['chapel', 'Chapel of the Empty Chair', 8, 164, 15, 5], ['orchard', 'The Backwards Orchard', -62, 118, 19, null], ['hill', 'Watchman’s Hill', 150, 186, 9, 27], ['marsh', 'Reedmarsh', -98, 184, 7, .5],
  ['bell', 'Orsa’s Bell Tower', -128, -142, 14, 9], ['crypt', 'Crypt of the Twelve', 112, -238, 17, null], ['aurel', 'Saint Aurel’s', -210, -250, 24, 10], ['bog', 'The Drowned Meadow', 190, -150, 26, .3], ['camp', 'Woodcutters’ Camp', -88, -222, 13, null], ['moon', 'The Moon Pool', 0, -330, 24, .6],
  ['ribs', 'The Giant’s Ribs', -250, -380, 22, null], ['beacon', 'The Fog Beacon', 240, -370, 11, 25], ['oak', 'The Hollow Oak', -190, -100, 13, null], ['den', 'The Raiders’ Den', 250, -235, 18, null], ['toys', 'The Toymaker’s House', 88, -400, 13, null], ['lanterns', 'Field of Lanterns', -95, -420, 18, null], ['walk', 'The Mourners’ Walk', 104, -108, 13, null]];
export const ROADS = [
  [[-44, 6], [-90, 30], [-122, 58], [-165, 100], [-196, 136]], [[-122, 58], [-170, 46], [-250, 42]], [[0, 38], [4, 90], [6, 130], [8, 160]], [[4, 90], [40, 112], [64, 122], [120, 154], [146, 178]], [[44, 4], [90, 20], [126, 58], [150, 84]], [[90, 20], [122, -2], [190, -16], [252, -12]], [[4, 90], [-30, 108], [-56, 116], [-92, 174]],
  [[-9, -46], [-80, -56], [-160, -50], [-222, -48]], [[-80, -56], [-140, -80], [-182, -98]], [[-9, -46], [50, -56], [90, -86], [100, -104], [150, -138], [176, -148], [232, -190], [246, -224]], [[-14, -112], [-60, -120], [-116, -138], [-110, -190], [-90, -214], [-150, -240], [-196, -248]],
  [[14, -114], [60, -160], [90, -200], [108, -230], [60, -290], [18, -316], [44, -356], [84, -392]], [[108, -230], [180, -300], [232, -362]], [[-200, -258], [-230, -310], [-246, -364]], [[-16, -332], [-60, -380], [-92, -408]], [[-116, -138], [-182, -98]]];
export const LAKES = [[206, 96, 46, 3.2], [-98, 200, 19, 1.5], [0, -334, 11, 1.7], [182, -160, 8, 1.2], [203, -146, 9, 1.2], [196, -166, 6, 1.1], [34, 20, 0, 0]];
export const STREAM = [[182, 132], [160, 150], [122, 157], [84, 172], [50, 192], [8, 198], [-34, 192], [-80, 198]];
const seg = (x, z, a, b) => { const dx = b[0] - a[0], dz = b[1] - a[1], t = Math.max(0, Math.min(1, ((x - a[0]) * dx + (z - a[1]) * dz) / (dx * dx + dz * dz))); return Math.hypot(x - a[0] - dx * t, z - a[1] - dz * t); };
const near = (x, z, L) => { let m = 1e9; for (let i = 0; i < L.length - 1; i++) { const a = L[i], b = L[i + 1]; if (Math.min(a[0], b[0]) - 45 > x || Math.max(a[0], b[0]) + 45 < x || Math.min(a[1], b[1]) - 45 > z || Math.max(a[1], b[1]) + 45 < z) continue; m = Math.min(m, seg(x, z, a, b)); } return m; };
const wob = (x, z) => [x + 9 * (vnoise(x * .035 + 3, z * .035) - .5), z + 9 * (vnoise(x * .035, z * .035 + 7) - .5)];
export const core = (x, z) => Math.hypot(Math.max(Math.abs(x) - 50, 0), Math.max(z - 42, 0) + Math.max(-z - 228, 0));
export const trail = (x, z) => { const [a, b] = wob(x, z); let m = 1e9; for (const r of ROADS) m = Math.min(m, near(a, b, r)); return m; };
export const stream = (x, z) => { const [a, b] = wob(x, z); return near(a, b, STREAM); };
const hills = (X, Z) => { const wx = 46 * (fbm(X * .011 + 50, Z * .011, 3) - .47), wz = 46 * (fbm(X * .011, Z * .011 + 90, 3) - .47), x = (X + wx) * .8 - (Z + wz) * .6 + 700, z = (X + wx) * .6 + (Z + wz) * .8 + 900; const n = fbm(x * .0072 + 31, z * .0072 + 17, 4) - .44, r = Math.max(0, ridge(x * .0085 + 4, z * .0085 + 11, 4) - .52); return Math.max(.35 + .9 * vnoise(x * .03, z * .03), 1.6 + n * 44 + r * r * 74); };
const S = SITES.map(s => ({ x: s[2], z: s[3], r: s[4], h: s[5] ?? Math.max(1.2, hills(s[2], s[3])) }));
export const siteH = i => S[i].h;
// h is the old valley floor; past its edge the wide land takes over
export function wide(x, z, h) {
  const e = core(x, z), m = ss(e, 0, 46); if (e <= 0) return h; const small = (fbm(x * .2, z * .2, 3) - .45) * .5; let g = hills(x, z) + small, near_ = 0;
  for (const s of S) { const d = Math.hypot(x - s.x, z - s.z); const o = s.r * 2.6 + 12 + Math.max(0, s.h - 10) * 1.9; if (d < o) { const k = 1 - ss(d, s.r, o); g = mix(g, s.h + small * .3, k); near_ = Math.max(near_, k); } }
  for (const [a, b, r, d] of LAKES) { if (!r) continue; const q = Math.hypot(x - a, z - b) + 5 * (vnoise(x * .06, z * .06) - .5); if (q < r + 46) { g = mix(g, .30 + small * .4, 1 - ss(q, r + 3, r + (r > 30 ? 46 : 34))); g = mix(g, -.55 - d, 1 - ss(q, r * .55, r + 3)); } }
  const w = stream(x, z); if (w < 34) { g = mix(g, .35 + small * .4, 1 - ss(w, 6, 34)); g = mix(g, -1.18, 1 - ss(w, 1.6, 5.2)); }
  const br = Math.hypot(x - 122, z - 156), t = trail(x, z); if (t < 9) g = mix(g, Math.max(g - small * .8, br < 13 ? .62 : -9), 1 - ss(t, 1.4, br < 13 ? 2.6 : 7)); // causeway where the road crosses the stream
  if (x > 140 && x < 186 && Math.abs(z - 88) < 3.4) g = Math.max(g, mix(.45, -3, ss(Math.abs(z - 88), 1.35, 2.2)) - (x > 178 ? 9 : 0)); // the jetty
  const o = Math.max(Math.abs(x) - EDGE.x, z - EDGE.s, EDGE.n - z) + 26 * (fbm(x * .02 + 5, z * .02 + 5, 3) - .47) + .18 * Math.max(0, Math.abs(x) + Math.abs(z + 128) - 520); if (o > -10) { const u = x * .8 - z * .6 + 700, v = x * .6 + z * .8 + 700, k = ss(o, -10, 50); g += k * (22 + 74 * ridge(u * .017 + 3, v * .017 + 9, 5) * k) + Math.max(0, o) * .2; }
  return mix(h, g, m);
}
