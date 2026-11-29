"use strict";
// ================= Demos de la serie "Enemigos con pathfinding" (SDL) =================
const TS = 32;   // píxeles por casilla
function mkMap(rows) { const g = rows.map((r) => r.split("")); return { g, W: g[0].length, H: g.length,
  at(x, y) { return x < 0 || x >= this.W ? "#" : y < 0 ? "." : y >= this.H ? "." : this.g[y][x]; },
  solid(x, y) { return this.at(x, y) === "#"; }, free(x, y) { return x >= 0 && y >= 0 && x < this.W && y < this.H && !this.solid(x, y); },
  standable(x, y) { return this.free(x, y) && y + 1 < this.H && this.solid(x, y + 1); } }; }

const NIVEL = [
  ".....................",
  ".....................",
  ".....................",
  ".....................",
  ".....................",
  ".....................",
  ".....................",
  "..................###",
  ".....................",
  "..............###....",
  ".....................",
  ".####.....###........",
  ".....................",
  "#######..########..##",
  "#######..########..##",
  "#######..########..##"];
const LABER = [
  ".....................",
  ".....................",
  "...#.........#.......",
  "...#.........#.......",
  "...#...#######.......",
  "...#.........#.......",
  "...#.........#.......",
  "...#####.....#.......",
  ".......#.....#.......",
  ".......#.....#####...",
  ".......#.............",
  ".......#.............",
  ".......#######.......",
  ".....................",
  ".....................",
  "....................."];

function drawMap(m, ox, oy, ts, opts = {}) {
  for (let y = 0; y < m.H; y++) for (let x = 0; x < m.W; x++) {
    const c = m.g[y][x], px = ox + x * ts, py = oy + y * ts;
    if (c === "#") { ctx.fillStyle = "#3a4560"; ctx.fillRect(px, py, ts, ts); if (!m.solid(x, y - 1)) { ctx.fillStyle = opts.grass || "#5bd17a"; ctx.fillRect(px, py, ts, 5); } ctx.strokeStyle = "rgba(0,0,0,.25)"; ctx.strokeRect(px + .5, py + .5, ts - 1, ts - 1); }
    else if (c === "~") { ctx.fillStyle = "#2b6cb0"; ctx.fillRect(px, py, ts, ts); ctx.strokeStyle = "rgba(255,255,255,.18)"; ctx.beginPath(); ctx.moveTo(px + 4, py + ts / 2); ctx.quadraticCurveTo(px + ts / 2, py + ts / 2 - 5, px + ts - 4, py + ts / 2); ctx.stroke(); }
    else if (opts.grid !== false) { ctx.strokeStyle = "rgba(255,255,255,.04)"; ctx.strokeRect(px + .5, py + .5, ts - 1, ts - 1); }
  }
}
const cen = (ox, oy, ts, x, y) => ({ x: ox + (x + 0.5) * ts, y: oy + (y + 0.5) * ts });

// ---------- búsqueda paso a paso (BFS / Dijkstra / A*) ----------
function Search(m, s, g, algo, opt = {}) {
  const key = (x, y) => y * m.W + x, cost = opt.cost || ((x, y) => (m.at(x, y) === "~" ? 5 : 1));
  const nb = opt.nbrs || ((x, y) => [[x + 1, y], [x - 1, y], [x, y + 1], [x, y - 1]].filter(([a, b]) => m.free(a, b)).map(([a, b]) => ({ x: a, y: b, c: cost(a, b) })));
  const H = (x, y) => (algo === "astar" ? Math.abs(x - g.x) + Math.abs(y - g.y) : 0);
  const st = { fr: [{ x: s.x, y: s.y, p: H(s.x, s.y), g: 0 }], vis: new Set([key(s.x, s.y)]), bc: new Map([[key(s.x, s.y), { x: s.x, y: s.y }]]), cost: new Map([[key(s.x, s.y), 0]]), path: null, done: false, steps: 0, cur: null, edge: new Map() };
  st.step = () => {
    if (st.done) return;
    if (!st.fr.length) { st.done = true; return; }
    let i = 0; if (algo !== "bfs") for (let j = 1; j < st.fr.length; j++) if (st.fr[j].p < st.fr[i].p) i = j;
    const c = st.fr.splice(i, 1)[0]; st.cur = c; st.steps++;
    if (algo !== "bfs" && c.g > st.cost.get(key(c.x, c.y))) return;
    if (c.x === g.x && c.y === g.y) { st.done = true; const p = []; let k = { x: g.x, y: g.y }, guard = 0; while (guard++ < 999) { p.push(k); const b = st.bc.get(key(k.x, k.y)); if (!b || (b.x === k.x && b.y === k.y)) break; k = b; } st.path = p.reverse(); return; }
    for (const n of nb(c.x, c.y)) {
      const kk = key(n.x, n.y), ng = (st.cost.get(key(c.x, c.y)) || 0) + n.c;
      if (algo === "bfs") { if (!st.vis.has(kk)) { st.vis.add(kk); st.bc.set(kk, { x: c.x, y: c.y }); st.edge.set(kk, n); st.fr.push({ x: n.x, y: n.y, p: 0, g: ng }); st.cost.set(kk, ng); } }
      else if (!st.vis.has(kk) || ng < st.cost.get(kk)) { st.vis.add(kk); st.cost.set(kk, ng); st.bc.set(kk, { x: c.x, y: c.y }); st.edge.set(kk, n); st.fr.push({ x: n.x, y: n.y, p: ng + H(n.x, n.y) * 1.001, g: ng }); }
    }
  };
  st.run = (max = 5000) => { let i = 0; while (!st.done && i++ < max) st.step(); return st; };
  st.pathEdges = () => (st.path || []).map((p, i) => (i ? Object.assign({ jump: false }, st.edge.get(key(p.x, p.y)) || {}, p) : p));
  return st;
}
function drawSearch(st, m, ox, oy, ts, o = {}) {
  st.vis.forEach((k) => { const x = k % m.W, y = Math.floor(k / m.W); ctx.fillStyle = "rgba(90,169,255,.28)"; ctx.fillRect(ox + x * ts + 1, oy + y * ts + 1, ts - 2, ts - 2); });
  st.fr.forEach((f) => { ctx.fillStyle = "rgba(255,138,61,.75)"; rr(ox + f.x * ts + 4, oy + f.y * ts + 4, ts - 8, ts - 8, 4); ctx.fill(); });
  if (o.bc) { ctx.strokeStyle = "rgba(230,235,245,.55)"; ctx.lineWidth = 1.5; st.bc.forEach((b, k) => { const x = k % m.W, y = Math.floor(k / m.W); if (b.x === x && b.y === y) return; const a = cen(ox, oy, ts, x, y), c = cen(ox, oy, ts, b.x, b.y); const ex = a.x + (c.x - a.x) * 0.45, ey = a.y + (c.y - a.y) * 0.45; ctx.beginPath(); ctx.moveTo(a.x, a.y); ctx.lineTo(ex, ey); ctx.stroke(); ctx.fillStyle = "rgba(230,235,245,.7)"; ctx.beginPath(); ctx.arc(ex, ey, 2, 0, 7); ctx.fill(); }); }
  if (st.path && o.path !== false) drawPath(st.path, ox, oy, ts, o.pathColor || C.green, o.pathFrac);
}
function drawPath(path, ox, oy, ts, col, frac = 1) {
  const n = Math.max(2, Math.ceil(path.length * frac));
  ctx.strokeStyle = col; ctx.lineWidth = 5; ctx.lineCap = "round"; ctx.lineJoin = "round"; ctx.beginPath();
  path.slice(0, n).forEach((p, i) => { const c = cen(ox, oy, ts, p.x, p.y); i ? ctx.lineTo(c.x, c.y) : ctx.moveTo(c.x, c.y); }); ctx.stroke();
}
function drawFoe(x, y, col, ts, kind) {   // x, y en píxeles (centro)
  ctx.save(); ctx.translate(x, y);
  if (kind === "vuela") { ctx.fillStyle = col; ctx.beginPath(); ctx.ellipse(0, 0, ts * 0.32, ts * 0.26, 0, 0, 7); ctx.fill(); const f = Math.sin(performanceT * 18) * 6; ctx.beginPath(); ctx.moveTo(-ts * 0.25, -2); ctx.lineTo(-ts * 0.75, -8 - f); ctx.lineTo(-ts * 0.45, 6); ctx.closePath(); ctx.fill(); ctx.beginPath(); ctx.moveTo(ts * 0.25, -2); ctx.lineTo(ts * 0.75, -8 - f); ctx.lineTo(ts * 0.45, 6); ctx.closePath(); ctx.fill(); }
  else { ctx.fillStyle = col; rr(-ts * 0.35, -ts * 0.42, ts * 0.7, ts * 0.84, 7); ctx.fill(); }
  ctx.fillStyle = "#fff"; ctx.beginPath(); ctx.arc(-5, -4, 4, 0, 7); ctx.arc(5, -4, 4, 0, 7); ctx.fill();
  ctx.fillStyle = "#111"; ctx.beginPath(); ctx.arc(-4, -4, 2, 0, 7); ctx.arc(6, -4, 2, 0, 7); ctx.fill();
  ctx.restore();
}
let performanceT = 0;
function drawPlayer(x, y, ts) { ctx.fillStyle = C.blue; rr(x - ts * 0.3, y - ts * 0.45, ts * 0.6, ts * 0.9, 6); ctx.fill(); ctx.fillStyle = "#dbeafe"; ctx.beginPath(); ctx.arc(x, y - ts * 0.18, 6, 0, 7); ctx.fill(); }

// ---------- física del caminante (unidades: casillas) ----------
const G = 40, V0 = 14, WALK = 4;
function mkWalker(x, feet) { return { x, y: feet, vx: 0, vy: 0, w: 0.7, h: 0.85, onGround: false, dir: 1, path: [], repath: 99 }; }
function boxHits(m, e, x, y) { const l = x - e.w / 2, r = x + e.w / 2 - 1e-4, t = y - e.h, b = y - 1e-4; for (let ty = Math.floor(t); ty <= Math.floor(b); ty++) for (let tx = Math.floor(l); tx <= Math.floor(r); tx++) if (m.solid(tx, ty)) return { tx, ty }; return null; }
function physWalker(m, e, dt) {
  e.vy += G * dt;
  e.x += e.vx * dt; let h = boxHits(m, e, e.x, e.y);
  if (h) { if (e.vx > 0) e.x = h.tx - e.w / 2; else if (e.vx < 0) e.x = h.tx + 1 + e.w / 2; e.vx = 0; }
  e.y += e.vy * dt; e.onGround = false; h = boxHits(m, e, e.x, e.y);
  if (h) { if (e.vy > 0) { e.y = h.ty; e.onGround = true; } else { e.y = h.ty + 1 + e.h; } e.vy = 0; }
}
const tileOf = (e) => ({ x: Math.floor(e.x), y: Math.floor(e.y - 0.5) });
function jumpVel(e, tx, ty) {   // tx, ty: casilla de destino (de pie)
  const dx = tx + 0.5 - e.x, dy = (ty + 1) - e.y, disc = V0 * V0 + 2 * G * dy;
  if (disc < 0) return null; const t = (V0 + Math.sqrt(disc)) / G; return { vx: dx / t, vy: -V0, t };
}
function arcClear(m, x0, y0, x1, y1) {   // de casilla de pie a casilla de pie
  const e = { x: x0 + 0.5, y: y0 + 1, w: 0.66, h: 0.8 }, j = jumpVel(e, x1, y1); if (!j) return false;
  for (let t = 0.02; t < j.t - 0.03; t += 0.02) { const x = e.x + j.vx * t, y = e.y - V0 * t + 0.5 * G * t * t; if (boxHits(m, e, x, y)) return false; }
  return true;
}
function walkerNbrs(m) {
  const cache = new Map();
  return (x, y) => {
    const k = y * 100 + x; if (cache.has(k)) return cache.get(k);
    const out = [];
    [-1, 1].forEach((d) => { if (m.standable(x + d, y)) out.push({ x: x + d, y, c: 1, jump: false }); });
    for (let dx = -3; dx <= 3; dx++) for (let dy = -2; dy <= 3; dy++) {
      if (dx === 0 || (Math.abs(dx) === 1 && dy === 0)) continue;
      if (m.standable(x + dx, y + dy) && arcClear(m, x, y, x + dx, y + dy)) out.push({ x: x + dx, y: y + dy, c: 2 + Math.abs(dx), jump: true });
    }
    cache.set(k, out); return out;
  };
}
function drawArc(m, ox, oy, ts, a, b, col, w = 2) {
  const e = { x: a.x + 0.5, y: a.y + 1 }, j = jumpVel(e, b.x, b.y); if (!j) return;
  ctx.strokeStyle = col; ctx.lineWidth = w; ctx.beginPath();
  for (let t = 0; t <= j.t + 1e-3; t += j.t / 16) { const x = e.x + j.vx * t, y = e.y - V0 * t + 0.5 * G * t * t - 0.42; const px = ox + x * ts, py = oy + y * ts; t ? ctx.lineTo(px, py) : ctx.moveTo(px, py); }
  ctx.stroke();
}
function drawWalkerPath(path, ox, oy, ts, m) {
  for (let i = 1; i < path.length; i++) {
    const a = path[i - 1], b = path[i];
    if (b.jump) { ctx.setLineDash([]); drawArc(m, ox, oy, ts, a, b, C.amber, 4); }
    else { const p = cen(ox, oy, ts, a.x, a.y), q = cen(ox, oy, ts, b.x, b.y); ctx.strokeStyle = C.green; ctx.lineWidth = 4; ctx.beginPath(); ctx.moveTo(p.x, p.y + 6); ctx.lineTo(q.x, q.y + 6); ctx.stroke(); }
  }
}
// jugador con guion: lista de puntos (x centro, y pies) y si se llega saltando
function mkScript(pts, speed = 3) {
  const seg = []; let T = 0;
  for (let i = 1; i < pts.length; i++) { const a = pts[i - 1], b = pts[i], d = Math.hypot(b[0] - a[0], b[1] - a[1]), dur = Math.max(0.4, d / speed) + (b[3] || 0); seg.push({ a, b, t0: T, dur }); T += dur; }
  return { total: T, at(t) { t = t % T; const s = seg.find((q) => t >= q.t0 && t < q.t0 + q.dur) || seg[seg.length - 1]; const u = Math.min(1, (t - s.t0) / Math.max(0.01, s.dur - (s.b[3] || 0)));
    const x = lerp(s.a[0], s.b[0], u), y = lerp(s.a[1], s.b[1], u) - (s.b[2] ? Math.sin(Math.PI * u) * 1.4 : 0); return { x, y }; } };
}

// ================= Escenas =================
S.sdl_recta = {
  init() { const m = mkMap([".....................", ".....................", ".....................", ".........#...........", ".........#...........", ".........#...........", ".........#...........", ".........#...........", ".........#...........", ".........#...........", ".........#...........", ".........#...........", ".....................", ".....................", ".....................", "....................."]);
    return { m, e: { x: 3.5, y: 7.5 }, p: { x: 16, y: 7 }, path: Search(m, { x: 3, y: 7 }, { x: 16, y: 7 }, "bfs").run().path, i: 0 }; },
  draw(s, lt, sc, st) {
    bgStage(st); const ox = st.x + 4, oy = st.y; drawMap(s.m, ox, oy, TS);
    const k = rawIdx(sc, lt + sc.start);
    const P = cen(ox, oy, TS, s.p.x, s.p.y); drawPlayer(P.x, P.y, TS);
    if (k < 2) {
      const tgt = s.p.x + 0.5, nx = Math.min(8.6 + Math.sin(lt * 14) * 0.05, s.e.x + 3 * DT); s.e.x = (s.e.x >= 8.5) ? nx : s.e.x + 3 * DT;
      const E = { x: ox + s.e.x * TS, y: oy + s.e.y * TS };
      ctx.setLineDash([8, 8]); ctx.strokeStyle = C.red; ctx.lineWidth = 3; ctx.beginPath(); ctx.moveTo(E.x, E.y); ctx.lineTo(P.x, P.y); ctx.stroke(); ctx.setLineDash([]);
      drawFoe(E.x, E.y, C.purple, TS, "vuela");
      if (s.e.x >= 8.4) label("¡atascado contra la pared!", ox + 9.5 * TS, oy + 13.5 * TS, C.red, 18);
    } else {
      drawPath(s.path, ox, oy, TS, C.green, ease((lt + sc.start - sc.frases[2].start) / 1.5));
      s.i = Math.min(s.path.length - 1, s.i + DT * 5 * (k >= 3 ? 1 : 0)); const a = s.path[Math.floor(s.i)], b = s.path[Math.min(s.path.length - 1, Math.floor(s.i) + 1)], u = s.i % 1;
      const E = { x: ox + (lerp(a.x, b.x, u) + 0.5) * TS, y: oy + (lerp(a.y, b.y, u) + 0.5) * TS }; drawFoe(E.x, E.y, C.purple, TS, "vuela");
      label("camino: lista de casillas", ox + 15 * TS, oy + 1.4 * TS, C.green, 18);
    }
  }
};

S.sdl_vecinos = {
  init() { return { m: mkMap(LABER) }; },
  draw(s, lt, sc, st) {
    bgStage(st); const ox = st.x + 4, oy = st.y, m = s.m; drawMap(m, ox, oy, TS);
    const k = rawIdx(sc, lt + sc.start);
    if (k >= 2) { ctx.strokeStyle = "rgba(255,255,255,.14)"; ctx.lineWidth = 2; for (let y = 0; y < m.H; y++) for (let x = 0; x < m.W; x++) { if (!m.free(x, y)) continue; const a = cen(ox, oy, TS, x, y); [[1, 0], [0, 1]].forEach(([dx, dy]) => { if (m.free(x + dx, y + dy)) { const b = cen(ox, oy, TS, x + dx, y + dy); ctx.beginPath(); ctx.moveTo(a.x, a.y); ctx.lineTo(b.x, b.y); ctx.stroke(); } }); } }
    if (k >= 1) for (let y = 0; y < m.H; y++) for (let x = 0; x < m.W; x++) if (m.free(x, y)) { const a = cen(ox, oy, TS, x, y); ctx.fillStyle = "rgba(91,209,122,.7)"; ctx.beginPath(); ctx.arc(a.x, a.y, 3, 0, 7); ctx.fill(); }
    const pts = [[5, 6], [8, 3], [2, 4], [10, 10]], q = pts[Math.floor(lt / 2.2) % pts.length];
    const c = cen(ox, oy, TS, q[0], q[1]);
    ctx.fillStyle = C.amber; rr(ox + q[0] * TS + 2, oy + q[1] * TS + 2, TS - 4, TS - 4, 6); ctx.fill();
    [[1, 0], [-1, 0], [0, 1], [0, -1]].forEach(([dx, dy]) => { const x = q[0] + dx, y = q[1] + dy, d = cen(ox, oy, TS, x, y);
      if (m.free(x, y)) arrow(c.x, c.y, d.x - dx * 6, d.y - dy * 6, C.green, 4, 10);
      else if (k >= 3) { ctx.strokeStyle = C.red; ctx.lineWidth = 4; ctx.beginPath(); ctx.moveTo(d.x - 8, d.y - 8); ctx.lineTo(d.x + 8, d.y + 8); ctx.moveTo(d.x + 8, d.y - 8); ctx.lineTo(d.x - 8, d.y + 8); ctx.stroke(); } });
    label(k >= 1 ? "nodo = casilla libre · arista = vecina" : "casilla y sus 4 vecinas", ox + 14 * TS, oy + 14.6 * TS, C.amber, 17);
  }
};

function searchLoop(s, lt, mk, speed, pause = 2.2) {
  if (!s.st || (s.st.done && lt - s.doneAt > pause)) { s.st = mk(); s.doneAt = 1e9; }
  for (let i = 0; i < speed; i++) s.st.step();
  if (s.st.done && s.doneAt > 1e8) s.doneAt = lt;
}
S.sdl_bfs = {
  init() { return { m: mkMap(LABER) }; },
  draw(s, lt, sc, st) {
    bgStage(st); const ox = st.x + 4, oy = st.y, m = s.m; drawMap(m, ox, oy, TS);
    searchLoop(s, lt, () => Search(m, { x: 1, y: 1 }, { x: 18, y: 13 }, "bfs"), 2);
    drawSearch(s.st, m, ox, oy, TS);
    const E = cen(ox, oy, TS, 1, 1), P = cen(ox, oy, TS, 18, 13); drawFoe(E.x, E.y, C.purple, TS, "vuela"); drawPlayer(P.x, P.y, TS);
    ctx.fillStyle = "rgba(8,12,22,.86)"; rr(ox + 13.5 * TS, oy + 0.3 * TS, 7.2 * TS, 2.4 * TS, 10); ctx.fill();
    text(`frontera: ${s.st.fr.length}`, ox + 14 * TS, oy + 1.25 * TS, 17, C.orange, "left", "700", MONO);
    text(`visitadas: ${s.st.vis.size}`, ox + 14 * TS, oy + 2.15 * TS, 17, C.blue, "left", "700", MONO);
    if (s.st.path) label(`¡encontrado! ${s.st.path.length - 1} pasos`, ox + 10.5 * TS, oy + 15.3 * TS, C.green, 18);
  }
};
S.sdl_migas = {
  init() { const m = mkMap(LABER); return { m, st: Search(m, { x: 1, y: 1 }, { x: 18, y: 13 }, "bfs").run() }; },
  draw(s, lt, sc, st) {
    bgStage(st); const ox = st.x + 4, oy = st.y, m = s.m; drawMap(m, ox, oy, TS);
    const k = rawIdx(sc, lt + sc.start), path = s.st.path;
    drawSearch(s.st, m, ox, oy, TS, { bc: k >= 1, path: false });
    if (k >= 2) { const f = ease((lt + sc.start - sc.frases[2].start) / 4); const rev = path.slice().reverse(); const n = Math.max(2, Math.ceil(rev.length * f));
      ctx.strokeStyle = C.amber; ctx.lineWidth = 5; ctx.beginPath(); rev.slice(0, n).forEach((p, i) => { const c = cen(ox, oy, TS, p.x, p.y); i ? ctx.lineTo(c.x, c.y) : ctx.moveTo(c.x, c.y); }); ctx.stroke();
      if (k >= 4) drawPath(path, ox, oy, TS, C.green); }
    const E = cen(ox, oy, TS, 1, 1), P = cen(ox, oy, TS, 18, 13); drawFoe(E.x, E.y, C.purple, TS, "vuela"); drawPlayer(P.x, P.y, TS);
    if (k >= 3) label("inicio: apunta a sí mismo", E.x + 120, E.y + 4, C.amber, 16);
  }
};

const AGUA = [
  "..........",
  "..........",
  "..........",
  "..........",
  "~~~~~~~...",
  "~~~~~~~...",
  "..........",
  "..........",
  "....~~~~~~",
  "....~~~~~~",
  "....~~~~~~",
  "..........",
  ".........."];
S.sdl_dij = {
  init() { const m = mkMap(AGUA); const a = Search(m, { x: 1, y: 0 }, { x: 8, y: 12 }, "bfs").run(), b = Search(m, { x: 1, y: 0 }, { x: 8, y: 12 }, "dij").run();
    const c = (p) => p.slice(1).reduce((n, q) => n + (m.at(q.x, q.y) === "~" ? 5 : 1), 0); return { m, a, b, ca: c(a.path), cb: c(b.path) }; },
  draw(s, lt, sc, st) {
    bgStage(st); const m = s.m, oy = st.y + 60;
    [[s.a, "BFS (solo cuenta pasos)", s.ca, st.x + 12, C.red], [s.b, "Dijkstra (suma costes)", s.cb, st.x + 348, C.green]].forEach(([se, nm, cost, ox, col], i) => {
      drawMap(m, ox, oy, TS); const f = ease((lt - 0.6 - i * 0.4) / 2.5); drawPath(se.path, ox, oy, TS, col, f);
      const E = cen(ox, oy, TS, 1, 0), P = cen(ox, oy, TS, 8, 12); drawFoe(E.x, E.y, C.purple, TS, "vuela"); drawPlayer(P.x, P.y, TS);
      text(nm, ox + 160, st.y + 26, 17, col, "center", "700"); text(`${se.path.length - 1} pasos · coste ${cost}`, ox + 160, st.y + 50, 16, C.ink2, "center", "600", MONO);
    });
    text("agua = coste 5 · suelo = coste 1", st.x + st.w / 2, st.y + st.h - 8, 15, C.ink3, "center", "600");
  }
};
S.sdl_astar = {
  init() { return { m: mkMap(["..........", "..........", "..........", "..........", "..........", "..........", "..........", "..######..", "..........", "..........", "..........", "..........", "..........", "..........", "..........", ".........."]) }; },
  draw(s, lt, sc, st) {
    bgStage(st); const m = s.m, oy = st.y + 0;
    if (!s.a || (s.a.done && s.b.done && lt - s.t > 2.5)) { s.a = Search(m, { x: 0, y: 0 }, { x: 9, y: 15 }, "dij"); s.b = Search(m, { x: 0, y: 0 }, { x: 9, y: 15 }, "astar"); s.t = 1e9; }
    s.a.step(); s.b.step(); if (s.a.done && s.b.done && s.t > 1e8) s.t = lt;
    [[s.a, "Dijkstra", st.x + 6, C.ink2], [s.b, "A* (Manhattan)", st.x + 346, C.amber]].forEach(([se, nm, ox, col]) => {
      drawMap(m, ox, oy, TS); drawSearch(se, m, ox, oy, TS);
      const E = cen(ox, oy, TS, 0, 0), P = cen(ox, oy, TS, 9, 15); drawFoe(E.x, E.y, C.purple, TS, "vuela"); drawPlayer(P.x, P.y, TS);
      ctx.fillStyle = "rgba(8,12,22,.88)"; rr(ox + 120, oy + 8, 196, 52, 10); ctx.fill();
      text(nm, ox + 218, oy + 30, 16, col, "center", "700"); text(`visitadas: ${se.vis.size}`, ox + 218, oy + 52, 15, C.blue, "center", "700", MONO);
    });
  }
};

// ---------- volador ----------
function playerScript() { return mkScript([[2.5, 13], [5.5, 13], [9.5, 13, 1], [10.5, 11, 1, 0.3], [15.5, 9, 1, 0.3], [19.5, 7, 1, 0.5], [19.5, 7], [15.5, 9, 1], [11.5, 11, 1], [9.5, 13, 1], [5.5, 13, 1], [2.5, 11, 1, 0.5], [2.5, 13, 1]], 3.2); }
function flyerUpdate(m, e, target, speed) {
  const tx = Math.floor(e.x), ty = Math.floor(e.y);
  if (e.repath > 0.4) { e.repath = 0; const se = Search(m, { x: tx, y: ty }, target, "astar").run(); e.path = se.path || []; } e.repath += DT;
  let vx = 0, vy = 0;
  if (e.path.length > 1) { let nx = e.path[1]; const cx = nx.x + 0.5, cy = nx.y + 0.5, dx = cx - e.x, dy = cy - e.y, len = Math.hypot(dx, dy); if (len < 0.12) e.path.shift(); else { vx = dx / len * speed; vy = dy / len * speed; } }
  e.x += vx * DT; e.y += vy * DT;
}
S.sdl_volador = {
  init() { return { m: mkMap(NIVEL), e: { x: 1.5, y: 2.5, path: [], repath: 99 }, pl: playerScript() }; },
  draw(s, lt, sc, st) {
    performanceT = lt; bgStage(st, "#101a33"); const ox = st.x + 4, oy = st.y, m = s.m; drawMap(m, ox, oy, TS);
    const p = s.pl.at(lt), pt = { x: Math.floor(p.x), y: Math.floor(p.y - 0.5) };
    flyerUpdate(m, s.e, pt, 4.2);
    if (s.e.path.length) drawPath([{ x: Math.floor(s.e.x), y: Math.floor(s.e.y) }, ...s.e.path.slice(1)], ox, oy, TS, "rgba(91,209,122,.85)");
    drawPlayer(ox + p.x * TS, oy + (p.y - 0.45) * TS, TS); drawFoe(ox + s.e.x * TS, oy + s.e.y * TS, C.purple, TS, "vuela");
    label("volador: sin gravedad, cualquier casilla libre", st.x + st.w / 2, st.y + 30, C.purple, 16);
  }
};
S.sdl_estados = {
  init() { return { m: mkMap(NIVEL), e: { x: 10.5, y: 5.5, path: [], repath: 99 }, home: { x: 10, y: 5 }, state: "PATROL", pl: playerScript(), pd: 1 }; },
  draw(s, lt, sc, st) {
    performanceT = lt; bgStage(st, "#101a33"); const ox = st.x + 4, oy = st.y, m = s.m; drawMap(m, ox, oy, TS);
    const p = s.pl.at(lt * 0.8), pt = { x: Math.floor(p.x), y: Math.floor(p.y - 0.5) };
    const d = Math.hypot(p.x - s.e.x, p.y - 0.5 - s.e.y), SIGHT = 4;
    if (s.state === "PATROL") { s.e.x += s.pd * 1.5 * DT; if (s.e.x > s.home.x + 3.5) s.pd = -1; if (s.e.x < s.home.x - 2.5) s.pd = 1; if (d <= SIGHT) { s.state = "CHASE"; s.e.repath = 99; } }
    else if (s.state === "CHASE") { flyerUpdate(m, s.e, pt, 4.0); if (d > SIGHT * 1.5) { s.state = "RETURN"; s.e.repath = 99; } }
    else { flyerUpdate(m, s.e, s.home, 3.5); if (Math.floor(s.e.x) === s.home.x && Math.floor(s.e.y) === s.home.y) s.state = "PATROL"; else if (d <= SIGHT) { s.state = "CHASE"; s.e.repath = 99; } }
    const col = s.state === "CHASE" ? C.red : s.state === "RETURN" ? C.amber : C.purple;
    ctx.strokeStyle = col; ctx.globalAlpha = 0.5; ctx.setLineDash([6, 6]); ctx.lineWidth = 2; ctx.beginPath(); ctx.arc(ox + s.e.x * TS, oy + s.e.y * TS, SIGHT * TS, 0, 7); ctx.stroke(); ctx.setLineDash([]); ctx.globalAlpha = 1;
    const hc = cen(ox, oy, TS, s.home.x, s.home.y); ctx.strokeStyle = C.ink3; ctx.lineWidth = 2; ctx.strokeRect(hc.x - 14, hc.y - 14, 28, 28); text("casa", hc.x, hc.y - 20, 13, C.ink3, "center", "600");
    if (s.state !== "PATROL" && s.e.path.length) drawPath([{ x: Math.floor(s.e.x), y: Math.floor(s.e.y) }, ...s.e.path.slice(1)], ox, oy, TS, s.state === "CHASE" ? "rgba(255,107,107,.8)" : "rgba(255,182,39,.8)");
    drawPlayer(ox + p.x * TS, oy + (p.y - 0.45) * TS, TS); drawFoe(ox + s.e.x * TS, oy + s.e.y * TS, col, TS, "vuela");
    label({ PATROL: "PATRULLA", CHASE: "PERSECUCIÓN", RETURN: "VUELTA A CASA" }[s.state], st.x + 20, st.y + 40, col, 20, "left");
  }
};

// ---------- caminante ----------
S.sdl_cae = {
  init() { const m = mkMap(NIVEL); return { m, e: mkWalker(4.5, 13), path: Search(m, { x: 4, y: 12 }, { x: 12, y: 12 }, "astar").run().path, t: 0 }; },
  draw(s, lt, sc, st) {
    bgStage(st, "#101a33"); const ox = st.x + 4, oy = st.y, m = s.m; drawMap(m, ox, oy, TS);
    s.t += DT; if (s.t > 4.5) { s.e = mkWalker(4.5, 13); s.t = 0; }
    ctx.setLineDash([6, 8]); drawPath(s.path, ox, oy, TS, "rgba(196,155,255,.8)"); ctx.setLineDash([]);
    const tgt = 12.5; s.e.vx = s.e.x < tgt ? WALK : 0;
    for (let i = 0; i < 2; i++) physWalker(m, s.e, 1 / 60);
    drawFoe(ox + s.e.x * TS, oy + (s.e.y - 0.42) * TS, C.orange, TS, "camina");
    const P = cen(ox, oy, TS, 12, 12); drawPlayer(P.x, P.y + 2, TS);
    label("camino del volador (por el aire)", st.x + st.w / 2, st.y + 30, C.purple, 16);
    if (s.e.y > 13.5) label("¡se cae!", ox + 8 * TS, oy + 11 * TS, C.red, 22);
  }
};
S.sdl_grafo = {
  init() { const m = mkMap(NIVEL), nb = walkerNbrs(m), nodes = []; for (let y = 0; y < m.H; y++) for (let x = 0; x < m.W; x++) if (m.standable(x, y)) nodes.push({ x, y }); return { m, nb, nodes }; },
  draw(s, lt, sc, st) {
    bgStage(st, "#101a33"); const ox = st.x + 4, oy = st.y, m = s.m; drawMap(m, ox, oy, TS);
    const k = rawIdx(sc, lt + sc.start);
    if (k >= 2) s.nodes.forEach((a) => s.nb(a.x, a.y).forEach((b) => { if (b.jump && k >= 2 && (b.x > a.x)) { ctx.globalAlpha = k >= 2 ? 0.55 : 0; drawArc(m, ox, oy, TS, a, b, C.amber, 2); ctx.globalAlpha = 1; } }));
    if (k >= 1) s.nodes.forEach((a) => s.nb(a.x, a.y).forEach((b) => { if (!b.jump && b.x > a.x) { const p = cen(ox, oy, TS, a.x, a.y), q = cen(ox, oy, TS, b.x, b.y); ctx.strokeStyle = "rgba(255,255,255,.8)"; ctx.lineWidth = 3; ctx.beginPath(); ctx.moveTo(p.x, p.y + 6); ctx.lineTo(q.x, q.y + 6); ctx.stroke(); } }));
    s.nodes.forEach((a) => { const c = cen(ox, oy, TS, a.x, a.y); ctx.fillStyle = C.green; ctx.beginPath(); ctx.arc(c.x, c.y + 6, 6, 0, 7); ctx.fill(); });
    if (k >= 4) { [[7, 14], [16, 14]].forEach(([x, y]) => { const c = cen(ox, oy, TS, x, y); ctx.strokeStyle = C.red; ctx.lineWidth = 4; ctx.beginPath(); ctx.moveTo(c.x - 10, c.y - 10); ctx.lineTo(c.x + 10, c.y + 10); ctx.moveTo(c.x + 10, c.y - 10); ctx.lineTo(c.x - 10, c.y + 10); ctx.stroke(); }); label("al vacío: sin conexión", ox + 10.5 * TS, oy + 15.4 * TS, C.red, 16); }
    label(k >= 2 ? "● de pie   — andar   ⌒ saltar" : "● casillas de pie", st.x + st.w / 2, st.y + 30, C.green, 16);
  }
};
const BORDE = [
  ".....................", ".....................", ".....................", ".....................", ".....................", ".....................", ".....................", ".....................", ".....................", ".....................", ".....................",
  ".....................",
  ".....................",
  "#######..#######.....",
  "#######..#######.....",
  "#######..#######....."];
function patrolWalker(m, e) {
  const t = tileOf(e);
  if (e.onGround) {
    const ax = t.x + e.dir;
    if (m.solid(ax, t.y)) e.dir = -e.dir;
    else if (!m.solid(ax, t.y + 1) && (e.x - (t.x + 0.5)) * e.dir > 0.1) {
      let land = null; for (let d = 2; d <= 3 && !land; d++) for (let dy = 0; dy <= 2 && !land; dy++) if (m.standable(t.x + e.dir * d, t.y + dy) && arcClear(m, t.x, t.y, t.x + e.dir * d, t.y + dy)) land = { x: t.x + e.dir * d, y: t.y + dy };
      if (land) { const j = jumpVel(e, land.x, land.y); e.vx = j.vx; e.vy = j.vy; e.onGround = false; e.flash = 1; e.lastLand = land; return; }
      e.dir = -e.dir; e.turn = 1;
    }
    e.vx = e.dir * WALK * 0.75;
  }
}
S.sdl_borde = {
  init() { const m = mkMap(BORDE); const e = mkWalker(2.5, 13); return { m, e }; },
  draw(s, lt, sc, st) {
    bgStage(st, "#101a33"); const ox = st.x + 4, oy = st.y - 2 * TS, m = s.m; drawMap(m, ox, oy, TS);
    for (let i = 0; i < 2; i++) { patrolWalker(m, s.e); physWalker(m, s.e, 1 / 60); }
    const t = tileOf(s.e), ax = t.x + s.e.dir, a = cen(ox, oy, TS, ax, t.y + 1);
    ctx.strokeStyle = m.solid(ax, t.y + 1) ? C.green : C.red; ctx.lineWidth = 3; ctx.strokeRect(a.x - TS / 2 + 2, a.y - TS / 2 + 2, TS - 4, TS - 4);
    if (s.e.lastLand && s.e.flash > 0.02) { const c = cen(ox, oy, TS, s.e.lastLand.x, s.e.lastLand.y); ctx.globalAlpha = s.e.flash; ctx.fillStyle = C.amber; ctx.beginPath(); ctx.arc(c.x, c.y + 6, 10, 0, 7); ctx.fill(); ctx.globalAlpha = 1; s.e.flash *= 0.97; }
    drawFoe(ox + s.e.x * TS, oy + (s.e.y - 0.42) * TS, C.orange, TS, "camina");
    if (s.e.turn > 0.05) { label("no hay dónde caer → da la vuelta", ox + 15 * TS, oy + 10.6 * TS, C.red, 16); s.e.turn *= 0.985; }
    else if (!s.e.onGround) label("¡salta el hueco!", ox + 8 * TS, oy + 10.6 * TS, C.amber, 18);
    text("casilla de delante-abajo: verde = hay suelo, roja = borde", st.x + 20, st.y + 30, 15, C.ink2, "left", "600");
  }
};
S.sdl_caminante = {
  init() { const m = mkMap(NIVEL); return { m, nb: walkerNbrs(m), e: mkWalker(19.5, 13), pl: playerScript(), tgt: { x: 2, y: 12 } }; },
  draw(s, lt, sc, st) {
    bgStage(st, "#101a33"); const ox = st.x + 4, oy = st.y, m = s.m, e = s.e; drawMap(m, ox, oy, TS);
    const p = s.pl.at(lt * 0.75), pt = { x: Math.floor(p.x), y: Math.floor(p.y - 0.5) }; if (m.standable(pt.x, pt.y)) s.tgt = pt;
    for (let i = 0; i < 2; i++) {
      const t = tileOf(e);
      e.repath += 1 / 60;
      if (e.onGround && e.repath > 0.4 && m.standable(t.x, t.y)) { e.repath = 0; const se = Search(m, t, s.tgt, "astar", { nbrs: s.nb }).run(3000); e.path = se.path ? se.pathEdges() : []; }
      if (e.onGround) {
        if (e.path.length > 1 && t.x === e.path[1].x && t.y === e.path[1].y) e.path.shift();
        const nx = e.path[1];
        if (!nx) e.vx = 0;
        else if (!nx.jump) { const tx = nx.x + 0.5; e.vx = tx > e.x + 0.06 ? WALK : tx < e.x - 0.06 ? -WALK : 0; }
        else { const cx = t.x + 0.5; if (Math.abs(e.x - cx) > 0.08) e.vx = cx > e.x ? 2.5 : -2.5; else { const j = jumpVel(e, nx.x, nx.y); if (j) { e.vx = j.vx; e.vy = j.vy; e.onGround = false; } } }
      }
      physWalker(m, e, 1 / 60);
      if (e.y > 18) { s.e = mkWalker(19.5, 13); }
    }
    const nodes = []; for (let y = 0; y < m.H; y++) for (let x = 0; x < m.W; x++) if (m.standable(x, y)) { const c = cen(ox, oy, TS, x, y); ctx.fillStyle = "rgba(91,209,122,.45)"; ctx.beginPath(); ctx.arc(c.x, c.y + 6, 4, 0, 7); ctx.fill(); }
    if (e.path.length > 1) drawWalkerPath(e.path, ox, oy, TS, m);
    drawPlayer(ox + p.x * TS, oy + (p.y - 0.45) * TS, TS);
    drawFoe(ox + e.x * TS, oy + (e.y - 0.42) * TS, C.orange, TS, "camina");
    label(e.onGround ? "caminante: anda" : "caminante: ¡salta!", st.x + 20, st.y + 40, e.onGround ? C.green : C.amber, 18, "left");
  }
};
