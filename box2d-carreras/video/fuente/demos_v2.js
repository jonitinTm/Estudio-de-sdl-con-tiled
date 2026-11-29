"use strict";
// ---------------- Demos nuevas del curso extendido ----------------
function rnd(seed) { let s = seed; return () => { s = (s * 16807) % 2147483647; return (s - 1) / 2147483646; }; }
function bgStage(st, col) { ctx.fillStyle = col || "#0f1628"; ctx.fillRect(st.x, st.y, st.w, st.h); }
function grid(st, step, col) { ctx.strokeStyle = col || "rgba(255,255,255,.05)"; ctx.lineWidth = 1; for (let x = st.x; x < st.x + st.w; x += step) { ctx.beginPath(); ctx.moveTo(x + .5, st.y); ctx.lineTo(x + .5, st.y + st.h); ctx.stroke(); } for (let y = st.y; y < st.y + st.h; y += step) { ctx.beginPath(); ctx.moveTo(st.x, y + .5); ctx.lineTo(st.x + st.w, y + .5); ctx.stroke(); } }

// ACUMULADOR: frames reales irregulares vs pasos fijos
S.acumulador = {
  init() {
    const r = rnd(7), frames = []; let t = 0, acc = 0, step = 0;
    while (t < 400) { const d = 8 + r() * 26; t += d; acc += d; const steps = []; while (acc >= 16.667) { steps.push(step++); acc -= 16.667; } frames.push({ end: t, d, steps, acc }); }
    return { frames };
  },
  draw(s, lt, sc, st) {
    bgStage(st);
    const pxms = (st.w - 60) / 260, x0 = st.x + 30, msNow = (lt * 45) % 260;
    text("Frames reales (tiempo variable)", x0, st.y + 50, 18, C.blue, "left", "600");
    text("Pasos de física (siempre 1/60 s)", x0, st.y + 230, 18, C.green, "left", "600");
    let prevEnd = 0, cur = null;
    s.frames.forEach((f) => {
      if (f.end - f.d > 260) return;
      const x = x0 + (f.end - f.d) * pxms, w = f.d * pxms - 3, done = f.end <= msNow;
      ctx.fillStyle = done ? "rgba(90,169,255,.85)" : "#1d2842"; rr(x, st.y + 66, Math.max(2, w), 60, 6); ctx.fill();
      if (done) text(`${f.d.toFixed(0)} ms`, x + w / 2, st.y + 102, 13, "#0a0f1d", "center", "700");
      if (done) { text(`${f.steps.length} paso${f.steps.length === 1 ? "" : "s"}`, x + w / 2, st.y + 150, 13, f.steps.length ? C.green : C.ink3, "center", "600"); cur = f; }
      prevEnd = f.end;
    });
    for (let k = 0; k < 16; k++) {
      const x = x0 + k * 16.667 * pxms; const shown = s.frames.some((f) => f.end <= msNow && f.steps.includes(k));
      ctx.fillStyle = shown ? C.green : "#1d2842"; rr(x, st.y + 246, 16.667 * pxms - 4, 60, 6); ctx.fill();
    }
    ctx.strokeStyle = C.amber; ctx.lineWidth = 2; const cx = x0 + msNow * pxms; ctx.beginPath(); ctx.moveTo(cx, st.y + 60); ctx.lineTo(cx, st.y + 316); ctx.stroke();
    // barra del acumulador
    const acc = cur ? cur.acc : 0;
    text("accumulator", x0, st.y + 370, 18, C.amber, "left", "600");
    ctx.fillStyle = "#1d2842"; rr(x0, st.y + 384, st.w - 60, 26, 13); ctx.fill();
    ctx.fillStyle = C.amber; rr(x0, st.y + 384, (st.w - 60) * acc / 16.667, 26, 13); ctx.fill();
    text(`${acc.toFixed(1)} ms de 16,7 ms`, x0 + st.w - 60, st.y + 370, 16, C.ink2, "right", "600");
    text("Lo que sobra se guarda para el siguiente frame", x0, st.y + 450, 17, C.ink2, "left");
  }
};

// VECOPS: suma, longitud, normalizar, escalar
S.vecops = {
  init() { return {}; },
  draw(s, lt, sc, st) {
    bgStage(st); const U = 44, ox = st.x + 150, oy = st.y + st.h - 70;
    ctx.strokeStyle = "rgba(255,255,255,.06)"; ctx.lineWidth = 1;
    for (let i = -3; i <= 12; i++) { ctx.beginPath(); ctx.moveTo(ox + i * U, st.y); ctx.lineTo(ox + i * U, st.y + st.h); ctx.stroke(); }
    for (let j = -2; j <= 10; j++) { ctx.beginPath(); ctx.moveTo(st.x, oy - j * U); ctx.lineTo(st.x + st.w, oy - j * U); ctx.stroke(); }
    ctx.strokeStyle = C.ink3; ctx.lineWidth = 2; ctx.beginPath(); ctx.moveTo(st.x, oy); ctx.lineTo(st.x + st.w, oy); ctx.moveTo(ox, st.y); ctx.lineTo(ox, st.y + st.h); ctx.stroke();
    const P = (x, y) => [ox + x * U, oy - y * U];
    const k = rawIdx(sc, lt + sc.start);
    const grow = (from) => ease((lt + sc.start - sc.frases[Math.min(from, sc.frases.length - 1)].start) / 0.8);
    const vec = (x0, y0, x1, y1, col, w, t = 1) => { const [a, b] = P(x0, y0), [c, d] = P(x0 + (x1 - x0) * t, y0 + (y1 - y0) * t); arrow(a, b, c, d, col, w, 14); };
    vec(0, 0, 3, 4, C.blue, 5, k >= 0 ? grow(0) : 0); { const [x, y] = P(3, 4); text("a = (3, 4)", x + 10, y - 6, 20, C.blue, "left", "700"); }
    if (k === 1 || k === 2) { vec(3, 4, 5, 3, C.orange, 5, grow(1)); vec(0, 0, 5, 3, C.green, 5, grow(1)); const [x, y] = P(5, 3); text("a + b = (5, 3)", x + 10, y + 6, 20, C.green, "left", "700"); const [x2, y2] = P(4, 3.5); text("b", x2 + 8, y2 - 8, 20, C.orange, "left", "700"); }
    if (k === 2) {
      ctx.setLineDash([6, 6]); ctx.strokeStyle = C.ink2; ctx.lineWidth = 2; const [a, b] = P(0, 0), [c, d] = P(3, 0), [e, f] = P(3, 4);
      ctx.beginPath(); ctx.moveTo(a, b); ctx.lineTo(c, d); ctx.lineTo(e, f); ctx.stroke(); ctx.setLineDash([]);
      text("3", (a + c) / 2, b + 24, 18, C.ink2, "center", "700"); text("4", c + 14, (d + f) / 2, 18, C.ink2, "left", "700");
      label("√(3² + 4²) = 5", st.x + st.w - 30, st.y + 50, C.amber, 22, "right");
    }
    if (k === 3) {
      const [a, b] = P(0, 0); ctx.strokeStyle = "rgba(255,182,39,.6)"; ctx.lineWidth = 2; ctx.setLineDash([5, 5]); ctx.beginPath(); ctx.arc(a, b, U, -Math.PI / 2, 0.05); ctx.stroke(); ctx.setLineDash([]);
      vec(0, 0, 0.6, 0.8, C.amber, 6, grow(3)); label("normalizado: (0,6 ; 0,8)  longitud 1", st.x + st.w - 30, st.y + 50, C.amber, 20, "right");
    }
    if (k >= 4) { vec(0, 0, 6, 8, C.purple, 4, grow(4)); const [x, y] = P(6, 8); text("2 · a = (6, 8)", x + 10, y + 20, 20, C.purple, "left", "700"); }
  }
};

// DOTPROD: proyección de v sobre u al girar
S.dotprod = {
  init() { return {}; },
  draw(s, lt, sc, st) {
    bgStage(st); grid(st, 40);
    const cx = st.x + st.w / 2, cy = st.y + st.h / 2 + 30, L = 180;
    ctx.strokeStyle = C.blue; ctx.lineWidth = 3; ctx.beginPath(); ctx.moveTo(st.x + 30, cy); ctx.lineTo(st.x + st.w - 30, cy); ctx.stroke();
    arrow(cx, cy, cx + 90, cy, C.blue, 6, 16); text("u (longitud 1)", cx + 96, cy + 30, 18, C.blue, "left", "700");
    const th = lt * 0.55;
    const vx = Math.cos(th) * L, vy = -Math.sin(th) * L;
    const s1 = Math.cos(th);
    ctx.setLineDash([6, 6]); ctx.strokeStyle = "rgba(255,255,255,.45)"; ctx.lineWidth = 2; ctx.beginPath(); ctx.moveTo(cx + vx, cy + vy); ctx.lineTo(cx + vx, cy); ctx.stroke(); ctx.setLineDash([]);
    const col = s1 > 0.05 ? C.green : s1 < -0.05 ? C.red : C.amber;
    ctx.strokeStyle = col; ctx.lineWidth = 10; ctx.lineCap = "round"; ctx.beginPath(); ctx.moveTo(cx, cy); ctx.lineTo(cx + vx, cy); ctx.stroke();
    arrow(cx, cy, cx + vx, cy + vy, "#fff", 4, 14); text("v", cx + vx * 1.08, cy + vy * 1.08, 24, "#fff", "center", "700");
    label(`b2Dot(u, v) = ${(s1 * 4).toFixed(2)}`, st.x + 30, st.y + 54, col, 24, "left");
    text(s1 > 0.05 ? "misma dirección → positivo" : s1 < -0.05 ? "en contra → negativo" : "perpendicular → cero", st.x + 30, st.y + 98, 18, C.ink2, "left", "600");
    text("|v| = 4", st.x + st.w - 30, st.y + 54, 18, C.ink3, "right", "600");
  }
};

// ROTACIÓN: dibujar desde la esquina vs desde el centro
S.rotacion = {
  init() { return {}; },
  draw(s, lt, sc, st) {
    bgStage(st, C.asphalt);
    const k = rawIdx(sc, lt + sc.start);
    const ang = lt * 0.6, W2 = st.w / 2;
    [[st.x + W2 / 2, false], [st.x + W2 + W2 / 2, true]].forEach(([cx, ok], i) => {
      const cy = st.y + st.h / 2 + 10;
      // caja de debug (el cuerpo)
      ctx.save(); ctx.translate(cx, cy); ctx.rotate(ang); ctx.strokeStyle = C.green; ctx.lineWidth = 2; ctx.setLineDash([6, 4]); ctx.strokeRect(-29, -48, 58, 96); ctx.setLineDash([]); ctx.restore();
      ctx.fillStyle = C.green; ctx.beginPath(); ctx.arc(cx, cy, 4, 0, 7); ctx.fill();
      if (ok) drawCar(cx, cy, ang, C.blue, 2.2);
      else { ctx.save(); ctx.translate(cx, cy); ctx.rotate(ang * 0.0175); drawCar(29, 48, 0, C.red, 2.2); ctx.restore(); }
      label(ok ? "origen en el centro + RAD2DEG ✓" : "desde la esquina y sin RAD2DEG ✗", cx, st.y + 50, ok ? C.green : C.red, 17);
    });
    ctx.fillStyle = "rgba(8,12,22,.85)"; rr(st.x + 20, st.y + st.h - 74, st.w - 40, 54, 12); ctx.fill();
    const rad = ang % (Math.PI * 2);
    text(`ángulo = ${rad.toFixed(2)} rad  ×  RAD2DEG  =  ${(rad * 57.2958).toFixed(0)}°`, st.x + st.w / 2, st.y + st.h - 40, 20, k >= 4 ? C.amber : C.ink2, "center", "700", MONO);
  }
};

// CONTACTOS: BeginContact / EndContact en vivo
S.contactos = {
  init() {
    const w = mkWorld(0, -10), log = [];
    const g = box(w, "static", 14, 0.5, 14, 0.5); g.setUserData({ n: "suelo" });
    const r = box(w, "static", 20, 2.5, 0.4, 2); r.setUserData({ n: "muro" });
    const bl = w.createBody({ type: "dynamic", position: V(8, 9) }); bl.createFixture(planck.Circle(0.8), { density: 1, restitution: 0.75 }); bl.r = 0.8; bl.setUserData({ n: "pelota" }); bl.setLinearVelocity(V(5, 0));
    const bx = box(w, "dynamic", 4, 12, 0.7, 0.7, { restitution: 0.3 }); bx.setUserData({ n: "caja" });
    const s = { w, g, r, bl, bx, log, t: 0, flash: 0 };
    w.on("begin-contact", (c) => { const a = c.getFixtureA().getBody().getUserData(), b = c.getFixtureB().getBody().getUserData(); s.log.push({ t: s.t, s: `BeginContact(${a.n}, ${b.n})`, c: C.green }); s.flash = 1; });
    w.on("end-contact", (c) => { const a = c.getFixtureA().getBody().getUserData(), b = c.getFixtureB().getBody().getUserData(); s.log.push({ t: s.t, s: `EndContact(${a.n}, ${b.n})`, c: C.red }); });
    return s;
  },
  draw(s, lt, sc, st) {
    s.t = lt;
    if (lt % 6 < DT) { s.bl.setPosition(V(6, 9)); s.bl.setLinearVelocity(V(6, 0)); s.bl.setAngularVelocity(0); s.bx.setPosition(V(3 + (lt % 12 > 6 ? 6 : 0), 12)); s.bx.setLinearVelocity(V(0, 0)); s.bx.setAngle(0.3); s.bx.setAngularVelocity(0); }
    stepWorld(s.w);
    bgStage(st);
    const cm = cam({ x: st.x, y: st.y, w: 440, h: st.h }, 20, 0, st.h - 20, true);
    drawBody(cm, s.g, "#44506a", "#7a88a8"); drawBody(cm, s.r, "#44506a", "#7a88a8");
    drawBody(cm, s.bl, C.amber); drawBody(cm, s.bx, C.orange);
    // registro
    const lx = st.x + 430, ly = st.y + 20;
    ctx.fillStyle = "#070b16"; rr(lx, ly, st.w - 450, st.h - 40, 12); ctx.fill(); ctx.strokeStyle = C.line; ctx.stroke();
    text("Registro de contactos", lx + 14, ly + 30, 16, C.ink2, "left", "600");
    const last = s.log.slice(-12);
    last.forEach((e, i) => { ctx.globalAlpha = 0.45 + 0.55 * (i + 1) / last.length; text(e.s, lx + 14, ly + 64 + i * 32, 14, e.c, "left", "600", MONO); });
    ctx.globalAlpha = 1;
  }
};

// FILTRADO: coche fantasma atraviesa coches pero no muros
S.filtrado = {
  init() {
    const w = mkWorld(0, 0); const WALL = 1, CAR = 2, GHOST = 8;
    const wall = (x, y, hw, hh) => { const b = box(w, "static", x, y, hw, hh, { restitution: 1, friction: 0, cat: WALL }); return b; };
    const walls = [wall(13.6, 0.3, 13.6, 0.3), wall(13.6, 21.4, 13.6, 0.3), wall(0.3, 10.85, 0.3, 10.85), wall(26.9, 10.85, 0.3, 10.85)];
    const mk = (x, y, vx, vy, cat, mask) => { const b = w.createBody({ type: "dynamic", position: V(x, y), angle: Math.atan2(vx, -vy), fixedRotation: true }); b.createFixture(planck.Box(0.6, 1.0), { density: 1, restitution: 1, friction: 0, filterCategoryBits: cat, filterMaskBits: mask }); b.setLinearVelocity(V(vx, vy)); b.hw = 0.6; b.hh = 1.0; return b; };
    const rivals = [mk(6, 6, 6, 3, CAR, WALL | CAR), mk(18, 14, -5, 4, CAR, WALL | CAR), mk(10, 16, 4, -6, CAR, WALL | CAR)];
    const ghost = mk(4, 12, 9, -2, GHOST, WALL);
    return { w, walls, rivals, ghost };
  },
  draw(s, lt, sc, st) {
    stepWorld(s.w);
    [...s.rivals, s.ghost].forEach((b) => { const v = b.getLinearVelocity(); const sp = v.length(); if (sp > 0.1) { b.setLinearVelocity(V(v.x / sp * 7, v.y / sp * 7)); b.setAngle(Math.atan2(v.x, -v.y)); } });
    bgStage(st, C.asphalt);
    const cm = cam({ x: st.x, y: st.y, w: 420, h: st.h }, 15.5, 4, 3, false);
    s.walls.forEach((b) => drawBody(cm, b, "#5a6178", "#8b93ab"));
    s.rivals.forEach((b) => { const p = cm.w2s(b.getPosition()); drawCar(p.x, p.y, b.getAngle(), C.red, 0.95); });
    { const p = cm.w2s(s.ghost.getPosition()); ctx.globalAlpha = 0.55; drawCar(p.x, p.y, s.ghost.getAngle(), C.purple, 0.95, true); ctx.globalAlpha = 1; }
    const k = rawIdx(sc, lt + sc.start);
    const px = st.x + 440, py = st.y + 30;
    ctx.fillStyle = "#070b16"; rr(px, py, st.w - 460, st.h - 60, 12); ctx.fill();
    const row = (y, name, col, cat, mask) => {
      text(name, px + 16, y, 17, col, "left", "700");
      text(`categoría ${cat.toString(2).padStart(4, "0")}`, px + 16, y + 26, 15, C.ink2, "left", "400", MONO);
      if (k >= 2 || mask === null) text(mask === null ? "" : `máscara   ${mask.toString(2).padStart(4, "0")}`, px + 16, y + 50, 15, C.ink2, "left", "400", MONO);
    };
    text("bit: 8 fantasma · 2 coche · 1 muro", px + 16, py + 28, 12, C.ink3, "left", "400", MONO);
    row(py + 70, "Muro", "#aab4cc", 1, 0xF);
    row(py + 160, "Coche rival", C.red, 2, 1 | 2);
    row(py + 250, "Coche fantasma", C.purple, 8, 1);
    if (k >= 3) text("fantasma ↔ rival: no chocan", px + 16, py + 350, 15, C.amber, "left", "700");
    if (k >= 3) text("fantasma ↔ muro: sí chocan", px + 16, py + 376, 15, C.green, "left", "700");
  }
};

// RAYOS: bigotes que evitan muros
S.rayos = {
  init(st) {
    const w = mkWorld(0, 0), PPM = 22;
    const toM = (p) => V((p.x - st.x) / PPM, (p.y - st.y) / PPM);
    const outer = [], inner = [], wps = [];
    for (let i = 0; i < 48; i++) { const a = (i / 48) * Math.PI * 2; outer.push(toM(ovalPoint(a, st, 245 + 46, 170 + 46))); inner.push(toM(ovalPoint(a, st, 245 - 46, 170 - 46))); }
    w.createBody().createFixture(planck.Chain(outer, true)); w.createBody().createFixture(planck.Chain(inner, true));
    for (let i = 0; i < 12; i++) { const a = (i / 12) * Math.PI * 2; wps.push(toM(ovalPoint(a, st, 245 + 22, 170 + 22))); }
    const car = mkCar(w, wps[0].x, wps[0].y, Math.PI); car.maxLat = 0.7; car.max_speed = 7.5;
    return { w, car, wps, target: 1, PPM, rays: [] };
  },
  draw(s, lt, sc, st) {
    for (let n = 0; n < 2; n++) {
      const b = s.car.body;
      if (planck.Vec2.distance(s.wps[s.target], b.getPosition()) < 2.4) s.target = (s.target + 1) % s.wps.length;
      const local = b.getLocalPoint(s.wps[s.target]);
      let steer = clamp(Math.atan2(local.x, -local.y) * 1.6, -1, 1);
      s.rays = [];
      [-0.6, 0.6].forEach((sx) => {
        const d = b.getWorldVector(V(sx, -1)); const L = Math.hypot(d.x, d.y); const p1 = b.getPosition(); const len = 3.2;
        const p2 = V(p1.x + d.x / L * len, p1.y + d.y / L * len);
        let hit = null; s.w.rayCast(p1, p2, (f, pt, nrm, frac) => { if (f.getBody() === b) return -1; hit = { pt: V(pt.x, pt.y), frac }; return frac; });
        if (hit) steer += (sx < 0 ? 1 : -1) * 1.5 * (1 - hit.frac);
        s.rays.push({ p1: V(p1.x, p1.y), p2, hit });
      });
      s.car.friction(); s.car.drive(1); s.car.steer(clamp(steer, -1, 1)); s.w.step(1 / 60, 8, 3);
    }
    drawOval(st, 245, 170, 92);
    ctx.strokeStyle = "#cfd6e6"; ctx.lineWidth = 3;
    ctx.beginPath(); ctx.ellipse(st.x + st.w / 2, st.y + st.h / 2, 245 + 46, 170 + 46, 0, 0, 7); ctx.stroke();
    ctx.beginPath(); ctx.ellipse(st.x + st.w / 2, st.y + st.h / 2, 245 - 46, 170 - 46, 0, 0, 7); ctx.stroke();
    const cm = cam(st, s.PPM, 0, 0, false);
    s.rays.forEach((r) => { const a = cm.w2s(r.p1), b = cm.w2s(r.hit ? r.hit.pt : r.p2); ctx.strokeStyle = r.hit ? C.red : "rgba(255,255,255,.75)"; ctx.lineWidth = 3; ctx.beginPath(); ctx.moveTo(a.x, a.y); ctx.lineTo(b.x, b.y); ctx.stroke(); if (r.hit) { ctx.fillStyle = C.red; ctx.beginPath(); ctx.arc(b.x, b.y, 6, 0, 7); ctx.fill(); } });
    const p = cm.w2s(s.car.body.getPosition()); drawCar(p.x, p.y, s.car.body.getAngle(), C.purple, 1);
    const any = s.rays.some((r) => r.hit);
    label(any ? "¡muro cerca! → corrige el volante" : "bigotes libres", st.x + st.w / 2, st.y + st.h / 2 + 8, any ? C.red : C.ink2, 18);
  }
};
