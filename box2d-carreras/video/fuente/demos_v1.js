// METROS
S.metros = {
  init() { return {}; },
  draw(s, lt, sc, st) {
    const k = frasesIdx(sc, lt + sc.start);
    ctx.fillStyle = "#12192a"; ctx.fillRect(st.x, st.y, st.w, st.h);
    const ground = st.y + st.h - 60;
    ctx.fillStyle = "#2b3a28"; ctx.fillRect(st.x, ground, st.w, 60);
    // dos mitades
    const L = st.x + st.w * 0.27, R = st.x + st.w * 0.73;
    ctx.strokeStyle = C.line; ctx.setLineDash([8, 8]); ctx.beginPath(); ctx.moveTo(st.x + st.w / 2, st.y + 20); ctx.lineTo(st.x + st.w / 2, ground); ctx.stroke(); ctx.setLineDash([]);
    label("Píxeles directos", L, st.y + 46, C.red, 22);
    label("Con escala: 50 px = 1 m", R, st.y + 46, C.green, 22);
    // caída: periodo 3.2 s
    const T = (lt % 3.4);
    const g1 = 9.8, g2 = 9.8 * 50;
    const top = st.y + 110, maxd = ground - 26 - top;
    let d1 = Math.min(maxd, 0.5 * g1 * T * T), d2 = Math.min(maxd, 0.5 * g2 * T * T);
    ctx.fillStyle = C.orange; ctx.beginPath(); ctx.arc(L, top + d1, 24, 0, 7); ctx.fill();
    ctx.fillStyle = C.green; ctx.beginPath(); ctx.arc(R, top + d2, 24, 0, 7); ctx.fill();
    text(`cae ${d1.toFixed(0)} px`, L, ground + 38, 20, C.ink2, "center", "bold");
    text(d2 >= maxd ? "¡en el suelo!" : `cae ${d2.toFixed(0)} px`, R, ground + 38, 20, C.ink2, "center", "bold");
    text("a cámara lenta: 9,8 px/s²", L, top - 22, 18, C.red, "center");
    text("9,8 m/s² × 50 = 490 px/s²", R, top - 22, 18, C.green, "center");
    // coche gigante vs normal
    if (k >= 2) {
      const a = ease((lt + sc.start - sc.frases[2].start) / 0.8);
      ctx.globalAlpha = a;
      ctx.fillStyle = "rgba(10,14,24,.86)"; rr(st.x + 60, st.y + 170, st.w - 120, 210, 16); ctx.fill();
      drawCar(st.x + 170, st.y + 280, 0, C.red, 1.6);
      text("coche de 40 px", st.x + 250, st.y + 250, 22, C.ink, "left", "bold");
      text(k >= 3 ? "40 ÷ 50 = 0,8 m  ✓" : "en Box2D: 40 metros  ✗", st.x + 250, st.y + 290, 26, k >= 3 ? C.green : C.red, "left", "bold");
      if (k >= 4) {
        text("entra en Box2D:  px ÷ 50 → m", st.x + 250, st.y + 330, 20, C.blue, "left", "bold");
        text("sale para dibujar:  m × 50 → px", st.x + 250, st.y + 360, 20, C.amber, "left", "bold");
      }
      ctx.globalAlpha = 1;
    }
    // regla
    ctx.strokeStyle = C.ink2; ctx.lineWidth = 2; const rx = st.x + 20, ry = st.y + st.h - 80;
    ctx.beginPath(); ctx.moveTo(rx, ry); ctx.lineTo(rx + 50, ry); ctx.moveTo(rx, ry - 6); ctx.lineTo(rx, ry + 6); ctx.moveTo(rx + 50, ry - 6); ctx.lineTo(rx + 50, ry + 6); ctx.stroke();
    text("1 m", rx + 25, ry - 10, 14, C.ink2, "center");
  }
};

// CUERPOS
S.cuerpos = {
  init() {
    const w = mkWorld(0, -10);
    const g = box(w, "static", 14.8, 0.5, 14.8, 0.5);
    const wl = box(w, "static", 0.2, 6, 0.2, 6), wr = box(w, "static", 29.4, 6, 0.2, 6);
    const plat = box(w, "kinematic", 10, 5, 3, 0.3);
    return { w, g, wl, wr, plat, boxes: [], next: 0.3, n: 0 };
  },
  draw(s, lt, sc, st) {
    const k = frasesIdx(sc, lt + sc.start);
    const cm = cam(st, 22.8, 4, st.h - 30, true);
    s.plat.setLinearVelocity(V(Math.sin(lt * 0.9) * 3, 0));
    if (lt > s.next && s.boxes.length < 22) { const x = 4 + ((s.n * 7.3) % 20); s.boxes.push(box(s.w, "dynamic", x, 18, 0.5 + (s.n % 3) * 0.15, 0.5, { angle: s.n * 0.4, restitution: 0.15 })); s.n++; s.next += 0.7; }
    stepWorld(s.w);
    ctx.fillStyle = "#12192a"; ctx.fillRect(st.x, st.y, st.w, st.h);
    const hi = (i) => k === i ? 1 : 0.55;
    ctx.globalAlpha = k <= 0 || k === 1 || k >= 4 ? 1 : 0.5; [s.g, s.wl, s.wr].forEach((b) => drawBody(cm, b, "#44506a", "#7a88a8")); ctx.globalAlpha = 1;
    ctx.globalAlpha = k <= 0 || k === 2 || k >= 4 ? 1 : 0.45; s.boxes.forEach((b) => drawBody(cm, b, C.orange, "#ffd2b0")); ctx.globalAlpha = 1;
    ctx.globalAlpha = k <= 0 || k === 3 || k >= 4 ? 1 : 0.45; drawBody(cm, s.plat, C.blue, "#cfe5ff"); ctx.globalAlpha = 1;
    const pp = cm.w2s(s.plat.getPosition());
    if (k >= 1) label("estático", st.x + 120, st.y + st.h - 50, "#9fb0d0", k === 1 ? 24 : 18);
    if (k >= 2) label("dinámico", st.x + st.w - 130, st.y + 60, C.orange, k === 2 ? 24 : 18);
    if (k >= 3) { label("cinemático", pp.x, pp.y - 26, C.blue, k === 3 ? 24 : 18); arrow(pp.x, pp.y + 22, pp.x + Math.sin(lt * 0.9) * 60, pp.y + 22, C.blue, 3, 10); }
  }
};

// FIXTURES
S.fixtures = {
  init() {
    const w = mkWorld(0, -10);
    box(w, "static", 6, 0.5, 8, 0.5);
    return { w, balls: [], t0: -10 };
  },
  draw(s, lt, sc, st) {
    const k = frasesIdx(sc, lt + sc.start);
    ctx.fillStyle = "#12192a"; ctx.fillRect(st.x, st.y, st.w, st.h);
    // izquierda: SetAsBox
    const cx = st.x + 170, cy = st.y + 230, hw = 62, hh = 40;
    const a1 = k >= 1 ? 1 : 0.85;
    ctx.globalAlpha = a1;
    ctx.fillStyle = C.orange; rr(cx - hw, cy - hh, hw * 2, hh * 2, 6); ctx.fill();
    arrow(cx, cy, cx + hw, cy, "#fff", 3, 10); arrow(cx, cy, cx, cy - hh, "#fff", 3, 10);
    text("w/2", cx + hw / 2, cy + 22, 18, "#fff", "center", "bold"); text("h/2", cx + 10, cy - hh / 2, 18, "#fff", "left", "bold");
    if (k >= 1) {
      ctx.setLineDash([8, 6]); ctx.strokeStyle = C.red; ctx.lineWidth = 3; ctx.strokeRect(cx - hw * 2, cy - hh * 2, hw * 4, hh * 4); ctx.setLineDash([]);
      text("SetAsBox(w, h)  ✗ el doble", cx, cy + hh * 2 + 30, 18, C.red, "center", "bold");
      text("SetAsBox(w/2, h/2)  ✓", cx, cy + hh * 2 + 56, 18, C.green, "center", "bold");
    } else text("b2PolygonShape", cx, cy + 90, 20, C.ink2, "center", "bold");
    ctx.globalAlpha = 1;
    if (k >= 2) {
      const yy = st.y + 470; text("densidad → masa · fricción → roce · restitución → rebote", st.x + 20, yy, 17, C.ink2, "left", "bold");
    }
    // derecha: pelotas con restitución
    const cm = cam({ x: st.x + 330, y: st.y, w: 350, h: st.h }, 24, 0, st.h - 30, true);
    const tl = lt + sc.start;
    if (k >= 2 && (s.balls.length === 0 || lt - s.t0 > 4.5)) {
      s.balls.forEach((b) => s.w.destroyBody(b)); s.balls = [];
      [0, 0.5, 0.9].forEach((r, i) => s.balls.push(ball(s.w, 2.6 + i * 4.6, 16, 0.8, { restitution: r })));
      s.t0 = lt;
    }
    stepWorld(s.w);
    ctx.fillStyle = "#2b3a28"; ctx.fillRect(st.x + 330, st.y + st.h - 55, 350, 55);
    const cols = [C.blue, C.amber, C.green];
    s.balls.forEach((b, i) => { drawBody(cm, b, cols[i]); const p = cm.w2s(V(b.getPosition().x, 0)); text(["0", "0,5", "0,9"][i], p.x, st.y + st.h - 20, 20, "#fff", "center", "bold"); });
    if (k >= 2) text("restitution", st.x + 505, st.y + 40, 20, C.ink2, "center", "bold");
  }
};

// STEP
S.step = {
  init() { return { a: 0, b: 0, accA: 0, accB: 0 }; },
  draw(s, lt, sc, st) {
    const k = frasesIdx(sc, lt + sc.start);
    ctx.fillStyle = "#12192a"; ctx.fillRect(st.x, st.y, st.w, st.h);
    // línea de tiempo con steps
    const y0 = st.y + 70;
    text("tiempo →", st.x + 20, y0 - 22, 18, C.ink3);
    const per = 0.35; // separacion visual de cada step
    const n = Math.floor(lt / 0.25);
    for (let i = 0; i < 22; i++) {
      const x = st.x + 40 + i * 31; const on = i <= n % 22;
      ctx.fillStyle = on ? C.blue : "#26314a"; rr(x, y0, 24, 34, 5); ctx.fill();
    }
    text("cada bloque = Step(1/60)", st.x + 40, y0 + 64, 18, C.blue, "left", "bold");
    // pelota que avanza a saltos
    const bx = st.x + 60 + ((n % 22) * 31), by = y0 + 120;
    for (let i = Math.max(0, (n % 22) - 4); i < n % 22; i++) { ctx.fillStyle = `rgba(90,169,255,${0.1 + 0.08 * (i - (n % 22) + 4)})`; ctx.beginPath(); ctx.arc(st.x + 60 + i * 31, by, 12, 0, 7); ctx.fill(); }
    ctx.fillStyle = C.blue; ctx.beginPath(); ctx.arc(bx, by, 12, 0, 7); ctx.fill();
    text("mover · detectar choques · resolver", st.x + 40, by + 50, 18, C.ink2);
    if (k >= 2) {
      text("iteraciones:", st.x + 40, st.y + 290, 20, C.ink, "left", "bold");
      text("velocidad 8", st.x + 200, st.y + 290, 20, C.amber, "left", "bold");
      text("posición 3", st.x + 350, st.y + 290, 20, C.amber, "left", "bold");
      text("más = más preciso, pero más caro", st.x + 470, st.y + 290, 16, C.ink3);
    }
    if (k >= 3) {
      const ty = st.y + 360;
      // dos carriles
      s.accA += DT * 60; s.accB += DT * 144;
      const track = st.w - 140;
      s.a = (s.accA / 60 * 120) % track; s.b = (s.accB / 60 * 120) % track;
      ctx.fillStyle = C.asphalt; rr(st.x + 30, ty, st.w - 60, 50, 10); ctx.fill(); rr(st.x + 30, ty + 70, st.w - 60, 50, 10); ctx.fill();
      drawCar(st.x + 60 + s.a, ty + 25, Math.PI / 2, C.green, 0.85);
      drawCar(st.x + 60 + s.b, ty + 95, Math.PI / 2, C.red, 0.85);
      label("60 fps → 60 pasos/s ✓", st.x + st.w - 40, ty + 34, C.green, 17, "right");
      label("144 fps → 2,4× más rápido ✗", st.x + st.w - 40, ty + 104, C.red, 17, "right");
    }
  }
};

// IMPULSO
S.impulso = {
  init() { return { lanes: [0, 0, 0].map(() => ({ x: 0, v: 0, hist: [] })), t: 0 }; },
  draw(s, lt, sc, st) {
    const k = frasesIdx(sc, lt + sc.start);
    const P = 8.5;
    const tt = lt % P;
    if (tt < DT) s.lanes.forEach((l) => { l.x = 0; l.v = 0; l.hist = []; });
    const m = 1;
    // fuerza constante
    const F = 3; if (tt > 0.5) s.lanes[0].v += F / m * DT;
    if (tt > 0.5 && tt - DT <= 0.5) s.lanes[1].v += 8 / m;           // impulso
    if (tt > 0.5) s.lanes[2].v = 6;                                   // set velocity
    s.lanes.forEach((l) => { l.v = Math.min(l.v, 12); l.x += l.v * DT; l.hist.push(l.v); });
    ctx.fillStyle = "#12192a"; ctx.fillRect(st.x, st.y, st.w, st.h);
    const names = ["ApplyForceToCenter", "ApplyLinearImpulse", "SetLinearVelocity"], cols = [C.orange, C.blue, C.purple];
    s.lanes.forEach((l, i) => {
      const y = st.y + 50 + i * 82, on = k <= 0 || k === i + 1 || k >= 4;
      ctx.globalAlpha = on ? 1 : 0.35;
      ctx.fillStyle = "#1c2438"; rr(st.x + 20, y, st.w - 40, 62, 12); ctx.fill();
      text(names[i], st.x + 34, y + 22, 17, cols[i], "left", "bold");
      const px = st.x + 60 + (l.x * 22) % (st.w - 120);
      ctx.fillStyle = cols[i]; ctx.beginPath(); ctx.arc(px, y + 42, 13, 0, 7); ctx.fill();
      if (i === 0 && tt > 0.5) arrow(px - 50, y + 42, px - 16, y + 42, cols[i], 3, 9);
      if (i === 1 && tt > 0.5 && tt < 0.9) { ctx.fillStyle = "#fff"; text("¡pum!", px, y + 22, 18, "#fff", "center", "bold"); }
      ctx.globalAlpha = 1;
    });
    // gráfica velocidad
    const gx = st.x + 60, gy = st.y + 300, gw = st.w - 100, gh = 180;
    ctx.strokeStyle = C.line; ctx.lineWidth = 2; ctx.beginPath(); ctx.moveTo(gx, gy); ctx.lineTo(gx, gy + gh); ctx.lineTo(gx + gw, gy + gh); ctx.stroke();
    text("velocidad", gx - 4, gy - 10, 16, C.ink3); text("tiempo", gx + gw, gy + gh + 22, 16, C.ink3, "right");
    s.lanes.forEach((l, i) => {
      ctx.globalAlpha = k <= 0 || k === i + 1 || k >= 4 ? 1 : 0.3;
      ctx.strokeStyle = cols[i]; ctx.lineWidth = 3; ctx.beginPath();
      l.hist.forEach((v, j) => { const x = gx + j * gw / (P * FPS), y = gy + gh - v / 12 * gh; j ? ctx.lineTo(x, y) : ctx.moveTo(x, y); }); ctx.stroke();
      ctx.globalAlpha = 1;
    });
    if (k >= 4 && tt > 2) { label("rampa", gx + gw * 0.6, gy + gh * 0.55, C.orange, 18); label("escalón", gx + gw * 0.16, gy + gh * 0.2, C.blue, 18); }
  }
};

// CENITAL
S.cenital = {
  init(st) {
    const w = mkWorld(0, 0);
    const mk = (y) => { const b = w.createBody({ type: "dynamic", position: V(3, y) }); b.createFixture(planck.Circle(0.7), { density: 1, restitution: 0.9 }); b.r = 0.7; return b; };
    // paredes
    const wall = (x, y, hw, hh) => box(w, "static", x, y, hw, hh, { restitution: 1 });
    wall(14.8, -0.2, 14.8, 0.2); wall(14.8, 20.6, 14.8, 0.2); wall(-0.2, 10.2, 0.2, 10.4); wall(29.8, 10.2, 0.2, 10.4); wall(14.8, 10.2, 14.8, 0.15);
    const a = mk(5), b = mk(15.5);
    return { w, a, b, kicked: false, hist: [[], []] };
  },
  draw(s, lt, sc, st) {
    const k = frasesIdx(sc, lt + sc.start);
    const cm = cam(st, 22.6, 2, 18, false);
    const tt = lt % 9;
    if (tt < DT) { [s.a, s.b].forEach((b, i) => { b.setPosition(V(3, i ? 15.5 : 5)); b.setLinearVelocity(V(0, 0)); b.setAngularVelocity(0); }); s.hist = [[], []]; }
    if (tt > 0.6 && tt - DT <= 0.6) [s.a, s.b].forEach((b) => b.applyLinearImpulse(V(b.getMass() * 14, b.getMass() * 3), b.getWorldCenter(), true));
    const showDrag = k >= 3;
    for (let i = 0; i < 2; i++) { if (showDrag) { const v = s.b.getLinearVelocity(), m = s.b.getMass(); s.b.applyForceToCenter(V(-v.x * 0.9 * m, -v.y * 0.9 * m), true); } s.w.step(1 / 60, 8, 3); }
    ctx.fillStyle = C.asphalt; ctx.fillRect(st.x, st.y, st.w, st.h);
    ctx.fillStyle = "#2d313b"; ctx.fillRect(st.x, st.y + st.h / 2 - 3, st.w, 6);
    [s.a, s.b].forEach((b, i) => { const p = cm.w2s(b.getPosition()); s.hist[i].push(p); if (s.hist[i].length > 50) s.hist[i].shift(); ctx.strokeStyle = i ? "rgba(91,209,122,.5)" : "rgba(255,138,61,.5)"; ctx.lineWidth = 3; ctx.beginPath(); s.hist[i].forEach((q, j) => j ? ctx.lineTo(q.x, q.y) : ctx.moveTo(q.x, q.y)); ctx.stroke(); drawBody(cm, b, i ? C.green : C.orange); });
    const sp = (b) => b.getLinearVelocity().length().toFixed(1);
    label(`sin rozamiento · ${sp(s.a)} m/s`, st.x + 20, st.y + 40, C.orange, 18, "left");
    label(showDrag ? `con arrastre F = -k·v · ${sp(s.b)} m/s` : `sin rozamiento · ${sp(s.b)} m/s`, st.x + 20, st.y + st.h / 2 + 44, showDrag ? C.green : C.orange, 18, "left");
    text("gravedad (0, 0) · vista desde arriba", st.x + st.w - 20, st.y + st.h - 16, 16, C.ink3, "right");
    if (k === 1) label("friction solo entre fixtures que se tocan", st.x + st.w / 2, st.y + st.h / 2 + 10, C.red, 20);
  }
};

// VECTORES
S.vectores = {
  init() { return {}; },
  draw(s, lt, sc, st) {
    const k = frasesIdx(sc, lt + sc.start);
    ctx.fillStyle = C.asphalt; ctx.fillRect(st.x, st.y, st.w, st.h);
    const cx = st.x + st.w / 2 - 70, cy = st.y + st.h / 2 + 20;
    const ang = 0.6 * Math.sin(lt * 0.5) + 0.3;
    drawCar(cx, cy, ang, C.red, 2.2);
    const f = { x: Math.sin(ang), y: -Math.cos(ang) }, r = { x: Math.cos(ang), y: Math.sin(ang) };
    const v = { x: 0.75, y: -0.66 }; // velocidad (dirección fija)
    const Lv = 170;
    if (k >= 1) { arrow(cx, cy, cx + f.x * 140, cy + f.y * 140, C.blue, 5); label("forward (0, -1)", cx + f.x * 160, cy + f.y * 160 - 4, C.blue, 18); }
    if (k >= 2) { arrow(cx, cy, cx + r.x * 110, cy + r.y * 110, C.amber, 5); label("right (1, 0)", cx + r.x * 150, cy + r.y * 150 + 10, C.amber, 18); }
    if (k >= 3) {
      arrow(cx, cy, cx + v.x * Lv, cy + v.y * Lv, "#fff", 4);
      text("v", cx + v.x * Lv + 12, cy + v.y * Lv, 24, "#fff", "left", "bold");
      const sf = dot(f, v), sl = dot(r, v);
      const fx = cx + f.x * sf * Lv, fy = cy + f.y * sf * Lv;
      if (k >= 4) {
        arrow(cx, cy, fx, fy, C.green, 6);
        arrow(fx, fy, fx + r.x * sl * Lv, fy + r.y * sl * Lv, C.red, 6);
        ctx.setLineDash([5, 5]); ctx.strokeStyle = "rgba(255,255,255,.4)"; ctx.lineWidth = 2; ctx.beginPath(); ctx.moveTo(cx + v.x * Lv, cy + v.y * Lv); ctx.lineTo(fx, fy); ctx.stroke(); ctx.setLineDash([]);
      }
      ctx.fillStyle = "rgba(10,14,24,.85)"; rr(st.x + 20, st.y + st.h - 120, 330, 100, 12); ctx.fill();
      text(`speed = b2Dot(forward, v) = ${(sf * 10).toFixed(1)}`, st.x + 34, st.y + st.h - 84, 17, C.green, "left", "bold");
      text(`lateral = b2Dot(right, v) = ${(sl * 10).toFixed(1)}`, st.x + 34, st.y + st.h - 50, 17, C.red, "left", "bold");
    }
  }
};

// AGARRE (dos coches)
S.agarre = {
  init() {
    const mkLane = (grip) => { const w = mkWorld(0, 0); const car = mkCar(w, 2, 0, Math.PI / 2); car.grip = grip; car.maxLat = 99; car.drag = 0.15; return { w, car, trail: [] }; };
    return { lanes: [mkLane(false), mkLane(true)] };
  },
  draw(s, lt, sc, st) {
    const P = 5.5, tt = lt % P;
    ctx.fillStyle = C.grass; ctx.fillRect(st.x, st.y, st.w, st.h);
    s.lanes.forEach((L, i) => {
      const oy = i * st.h / 2;
      const cm = cam({ x: st.x, y: st.y + oy, w: st.w, h: st.h / 2 }, 22, 20, 175, false);
      if (tt < DT) { L.car.body.setPosition(V(2, 0)); L.car.body.setAngle(Math.PI / 2); L.car.body.setLinearVelocity(V(0, 0)); L.car.body.setAngularVelocity(0); L.trail = []; }
      for (let n = 0; n < 2; n++) {
        L.car.friction();
        const turning = tt > 1.6 && tt < 2.35;
        L.car.drive(tt < 4 ? 1 : 0);
        if (turning) L.car.body.setAngularVelocity(-2.1); else L.car.body.setAngularVelocity(0);
        L.w.step(1 / 60, 8, 3);
      }
      // carretera: recta y luego hacia arriba
      ctx.fillStyle = C.asphalt; ctx.fillRect(st.x, st.y + oy + 150, 470, 52); ctx.fillRect(st.x + 418, st.y + oy + 10, 52, 192);
      const p = cm.w2s(L.car.body.getPosition());
      L.trail.push(p); if (L.trail.length > 200) L.trail.shift();
      ctx.strokeStyle = i ? "rgba(91,209,122,.7)" : "rgba(255,107,107,.7)"; ctx.lineWidth = 3; ctx.beginPath(); L.trail.forEach((q, j) => j ? ctx.lineTo(q.x, q.y) : ctx.moveTo(q.x, q.y)); ctx.stroke();
      ctx.save(); ctx.beginPath(); ctx.rect(st.x, st.y + oy, st.w, st.h / 2); ctx.clip();
      drawCar(p.x, p.y, L.car.body.getAngle(), i ? C.green : C.red, 0.9);
      if (i === 1 || true) { const lat = L.car.lat(); const lp = cm.w2s(V(L.car.body.getPosition().x + lat.x * 0.25, L.car.body.getPosition().y + lat.y * 0.25)); if (Math.hypot(lat.x, lat.y) > 0.4) arrow(p.x, p.y, lp.x, lp.y, C.red, 4, 10); }
      ctx.restore();
      label(i ? "con agarre: impulso = -m · v_lateral" : "sin agarre: patina como en hielo", st.x + st.w - 20, st.y + oy + 44, i ? C.green : C.red, 18, "right");
      if (i === 0) { ctx.fillStyle = C.line; ctx.fillRect(st.x, st.y + st.h / 2 - 1, st.w, 2); }
    });
  }
};

// DERRAPE
S.derrape = {
  init() { const w = mkWorld(0, 0); const car = mkCar(w, 0, 3, -Math.PI / 2); car.maxLat = 0.5; car.turn = 2.2; car.max_speed = 10; return { w, car, marks: [] }; },
  draw(s, lt, sc, st) {
    const k = frasesIdx(sc, lt + sc.start);
    const cm = cam(st, 26, st.w / 2, st.h / 2, false);
    const hbOn = k >= 2 && (lt % 4) > 2.6;
    for (let n = 0; n < 2; n++) { s.car.handbrake = hbOn; s.car.friction(); s.car.drive(1); s.car.steer(0.85); s.w.step(1 / 60, 8, 3); }
    // mantener en pantalla
    const pos = s.car.body.getPosition(); if (Math.hypot(pos.x, pos.y) > 11) s.car.body.setPosition(V(pos.x * 0.9, pos.y * 0.9));
    ctx.fillStyle = C.asphalt; ctx.fillRect(st.x, st.y, st.w, st.h);
    if (s.car.drifting) { const r = s.car.right(), f = s.car.forward(), b = s.car.body.getPosition(); [-1, 1].forEach((q) => s.marks.push(cm.w2s(V(b.x + r.x * 0.45 * q + f.x * 0.6, b.y + r.y * 0.45 * q + f.y * 0.6)))); }
    if (s.marks.length > 2400) s.marks.splice(0, 200);
    ctx.fillStyle = "rgba(10,10,10,.6)"; s.marks.forEach((m) => { ctx.beginPath(); ctx.arc(m.x, m.y, 3.2, 0, 7); ctx.fill(); });
    const p = cm.w2s(s.car.body.getPosition());
    drawCar(p.x, p.y, s.car.body.getAngle(), C.red, 1.3, s.car.drifting);
    const lat = s.car.lat(); if (Math.hypot(lat.x, lat.y) > 0.3) arrow(p.x, p.y, p.x + lat.x * 25, p.y + lat.y * 25, C.red, 4, 10);
    // panel
    ctx.fillStyle = "rgba(10,14,24,.88)"; rr(st.x + 16, st.y + 16, 300, 112, 12); ctx.fill();
    text("límite de impulso lateral", st.x + 30, st.y + 44, 16, C.ink2, "left", "bold");
    const lim = hbOn ? 0.22 : 1; ctx.fillStyle = "#26314a"; rr(st.x + 30, st.y + 56, 260, 16, 8); ctx.fill(); ctx.fillStyle = hbOn ? C.red : C.green; rr(st.x + 30, st.y + 56, 260 * lim, 16, 8); ctx.fill();
    text(`drifting = ${s.car.drifting}`, st.x + 30, st.y + 100, 20, s.car.drifting ? C.amber : C.ink2, "left", "bold");
    if (hbOn) label("FRENO DE MANO (× 0,25)", st.x + st.w - 20, st.y + 50, C.red, 20, "right");
  }
};

// MOTOR
S.motor = {
  init() { return { v: 0, hist: [], x: 0 }; },
  draw(s, lt, sc, st) {
    const k = frasesIdx(sc, lt + sc.start);
    const P = 7, tt = lt % P; if (tt < DT) { s.v = 0; s.hist = []; }
    const maxs = 9, eng = 6, drag = 0.25;
    if (s.v < maxs && tt < 5.5) s.v += eng * DT; s.v -= s.v * drag * DT * (tt >= 5.5 ? 4 : 1); s.v = Math.max(0, s.v); s.hist.push(s.v); s.x += s.v * DT * 26;
    ctx.fillStyle = "#12192a"; ctx.fillRect(st.x, st.y, st.w, st.h);
    // carretera con coche
    ctx.fillStyle = C.asphalt; rr(st.x + 20, st.y + 20, st.w - 40, 80, 12); ctx.fill();
    ctx.strokeStyle = "rgba(255,255,255,.5)"; ctx.setLineDash([20, 18]); ctx.lineDashOffset = -s.x; ctx.lineWidth = 3; ctx.beginPath(); ctx.moveTo(st.x + 30, st.y + 60); ctx.lineTo(st.x + st.w - 30, st.y + 60); ctx.stroke(); ctx.setLineDash([]);
    drawCar(st.x + st.w / 2, st.y + 60, Math.PI / 2, C.red, 1.1);
    if (tt < 5.5) arrow(st.x + st.w / 2 + 30, st.y + 60, st.x + st.w / 2 + 90, st.y + 60, C.orange, 4);
    // gráfica velocidad
    const gx = st.x + 50, gy = st.y + 140, gw = 280, gh = 170;
    ctx.strokeStyle = C.line; ctx.lineWidth = 2; ctx.beginPath(); ctx.moveTo(gx, gy); ctx.lineTo(gx, gy + gh); ctx.lineTo(gx + gw, gy + gh); ctx.stroke();
    ctx.setLineDash([6, 6]); ctx.strokeStyle = C.red; ctx.beginPath(); ctx.moveTo(gx, gy + gh - maxs / 11 * gh); ctx.lineTo(gx + gw, gy + gh - maxs / 11 * gh); ctx.stroke(); ctx.setLineDash([]);
    text("max_speed", gx + gw, gy + gh - maxs / 11 * gh - 8, 15, C.red, "right", "bold");
    ctx.strokeStyle = C.orange; ctx.lineWidth = 3; ctx.beginPath(); s.hist.forEach((v, j) => { const x = gx + j * gw / (P * FPS), y = gy + gh - v / 11 * gh; j ? ctx.lineTo(x, y) : ctx.moveTo(x, y); }); ctx.stroke();
    text("velocidad", gx, gy - 10, 16, C.ink2, "left", "bold");
    // gráfica factor de giro
    if (k >= 2) {
      const hx = st.x + 385, hy = st.y + 140, hw = 260, hh = 170;
      ctx.strokeStyle = C.line; ctx.lineWidth = 2; ctx.beginPath(); ctx.moveTo(hx + hw / 2, hy); ctx.lineTo(hx + hw / 2, hy + hh); ctx.moveTo(hx, hy + hh / 2); ctx.lineTo(hx + hw, hy + hh / 2); ctx.stroke();
      const fx = (sp) => clamp(Math.abs(sp) / 2.5, 0, 1) * (sp >= 0 ? 1 : -1);
      ctx.strokeStyle = C.blue; ctx.lineWidth = 3; ctx.beginPath();
      for (let i = 0; i <= 100; i++) { const sp = -6 + 12 * i / 100; const x = hx + i / 100 * hw, y = hy + hh / 2 - fx(sp) * hh * 0.42; i ? ctx.lineTo(x, y) : ctx.moveTo(x, y); }
      ctx.stroke();
      if (k >= 3) { label("marcha atrás: al revés", hx + 70, hy + hh - 12, C.purple, 15); }
      const cur = Math.min(s.v, 6); ctx.fillStyle = C.amber; ctx.beginPath(); ctx.arc(hx + (cur + 6) / 12 * hw, hy + hh / 2 - fx(cur) * hh * 0.42, 8, 0, 7); ctx.fill();
      text("factor de giro", hx, hy - 10, 16, C.ink2, "left", "bold"); text("velocidad →", hx + hw, hy + hh / 2 + 22, 14, C.ink3, "right");
    }
    if (k >= 4) {
      const items = ["1 Control", "2 Quitar lateral", "3 Motor", "4 Girar"];
      items.forEach((it, i) => { const x = st.x + 24 + i * 160; ctx.fillStyle = [C.blue, C.red, C.orange, C.green][i]; rr(x, st.y + 380, 148, 50, 12); ctx.fill(); text(it, x + 74, st.y + 412, 17, "#fff", "center", "bold"); if (i < 3) arrow(x + 149, st.y + 405, x + 160, st.y + 405, C.ink2, 3, 8); });
    }
  }
};

// pista ovalada compartida (sensores, IA)
function ovalPoint(t, st, rx = 245, ry = 170) { return { x: st.x + st.w / 2 + Math.cos(t) * rx, y: st.y + st.h / 2 + Math.sin(t) * ry }; }
function drawOval(st, rx = 245, ry = 170, wd = 62) {
  ctx.fillStyle = C.grass; ctx.fillRect(st.x, st.y, st.w, st.h);
  ctx.strokeStyle = C.asphalt; ctx.lineWidth = wd; ctx.beginPath(); ctx.ellipse(st.x + st.w / 2, st.y + st.h / 2, rx, ry, 0, 0, 7); ctx.stroke();
  ctx.strokeStyle = "rgba(255,255,255,.3)"; ctx.lineWidth = 2; ctx.setLineDash([12, 12]); ctx.beginPath(); ctx.ellipse(st.x + st.w / 2, st.y + st.h / 2, rx, ry, 0, 0, 7); ctx.stroke(); ctx.setLineDash([]);
}

// SENSORES
S.sensores = {
  init() { return { t: -Math.PI / 2 + 0.3, next: 1, lap: 0, flash: [0, 0, 0, 0], flashLap: 0, prev: null }; },
  draw(s, lt, sc, st) {
    const k = frasesIdx(sc, lt + sc.start);
    drawOval(st);
    const N = 4, cpAng = [-Math.PI / 2, 0, Math.PI / 2, Math.PI];
    // coche avanza por el óvalo
    const prevT = s.t; s.t += DT * 0.95;
    const norm = (a) => ((a % (2 * Math.PI)) + 2 * Math.PI) % (2 * Math.PI);
    cpAng.forEach((a, i) => {
      const crossed = (() => { const p0 = norm(prevT - a), p1 = norm(s.t - a); return p0 > p1; })();
      if (crossed) {
        s.flash[i] = 1;
        if (i === s.next) { s.next = (i + 1) % N; if (i === 0) { s.lap++; s.flashLap = 1; } }
      }
    });
    cpAng.forEach((a, i) => {
      const pi = ovalPoint(a, st, 245 - 40, 170 - 40), po = ovalPoint(a, st, 245 + 40, 170 + 40);
      const isNext = i === s.next;
      ctx.strokeStyle = i === 0 ? "#fff" : isNext ? C.amber : "rgba(90,169,255,.8)"; ctx.lineWidth = 6 + s.flash[i] * 6; ctx.setLineDash(i === 0 ? [] : [8, 6]);
      ctx.beginPath(); ctx.moveTo(pi.x, pi.y); ctx.lineTo(po.x, po.y); ctx.stroke(); ctx.setLineDash([]);
      const lp = ovalPoint(a, st, 245 + 58, 170 + 56);
      label(i === 0 ? "0 · meta" : String(i), lp.x, lp.y + 8, isNext ? C.amber : C.blue, 18);
      s.flash[i] *= 0.9;
    });
    const p = ovalPoint(s.t, st), p2 = ovalPoint(s.t + 0.01, st);
    drawCar(p.x, p.y, Math.atan2(p2.y - p.y, p2.x - p.x) + Math.PI / 2, C.red, 1);
    // HUD
    ctx.fillStyle = "rgba(10,14,24,.88)"; rr(st.x + st.w / 2 - 150, st.y + st.h / 2 - 70, 300, 140, 14); ctx.fill();
    text(`next_checkpoint = ${s.next}`, st.x + st.w / 2, st.y + st.h / 2 - 30, 22, C.amber, "center", "bold");
    text(`vueltas = ${s.lap}`, st.x + st.w / 2, st.y + st.h / 2 + 6, 26, s.flashLap > 0.1 ? C.green : C.ink, "center", "bold");
    text("(i + 1) % 4", st.x + st.w / 2, st.y + st.h / 2 + 44, 18, C.ink2, "center");
    s.flashLap *= 0.95;
    if (k === 2) label("sensor: detecta, no frena", st.x + st.w / 2, st.y + st.h - 24, C.blue, 20);
    if (k >= 4) label("¡No DestroyBody dentro de BeginContact!", st.x + st.w / 2, st.y + st.h - 24, C.red, 20);
    if (k <= 1) label("BeginContact → userData de A y de B", st.x + st.w / 2, st.y + st.h - 24, C.purple, 19);
  }
};

// IA
S.ia = {
  init(st) {
    const w = mkWorld(0, 0); const PPM = 22;
    const wps = []; const N = 12;
    for (let i = 0; i < N; i++) { const a = (i / N) * Math.PI * 2; const p = ovalPoint(a, st); wps.push(V((p.x - st.x) / PPM, (p.y - st.y) / PPM)); }
    const car = mkCar(w, wps[0].x, wps[0].y, Math.PI); car.maxLat = 0.55; car.max_speed = 8;
    return { w, car, wps, target: 1, PPM, info: { ang: 0, steer: 0 }, marks: [] };
  },
  draw(s, lt, sc, st) {
    const k = frasesIdx(sc, lt + sc.start);
    drawOval(st);
    const cm = cam(st, s.PPM, 0, 0, false);
    for (let n = 0; n < 2; n++) {
      const b = s.car.body, goal = s.wps[s.target];
      if (planck.Vec2.distance(goal, b.getPosition()) < 2.2) s.target = (s.target + 1) % s.wps.length;
      const local = b.getLocalPoint(s.wps[s.target]);
      const ang = Math.atan2(local.x, -local.y);
      const steer = clamp(ang * 2, -1, 1);
      s.info = { ang, steer, local };
      s.car.friction(); s.car.drive(Math.abs(ang) > 0.6 ? 0.4 : 1); s.car.steer(steer);
      s.w.step(1 / 60, 8, 3);
    }
    if (s.car.drifting) { const r = s.car.right(), f = s.car.forward(), b = s.car.body.getPosition(); [-1, 1].forEach((q) => s.marks.push(cm.w2s(V(b.x + r.x * 0.45 * q + f.x * 0.6, b.y + r.y * 0.45 * q + f.y * 0.6)))); }
    if (s.marks.length > 1500) s.marks.splice(0, 200);
    ctx.fillStyle = "rgba(10,10,10,.5)"; s.marks.forEach((m) => { ctx.beginPath(); ctx.arc(m.x, m.y, 2.6, 0, 7); ctx.fill(); });
    s.wps.forEach((w, i) => { const p = cm.w2s(w); ctx.fillStyle = i === s.target ? C.amber : "rgba(255,255,255,.55)"; ctx.beginPath(); ctx.arc(p.x, p.y, i === s.target ? 9 : 5, 0, 7); ctx.fill(); });
    const p = cm.w2s(s.car.body.getPosition()), g = cm.w2s(s.wps[s.target]);
    ctx.setLineDash([6, 6]); ctx.strokeStyle = C.amber; ctx.lineWidth = 2; ctx.beginPath(); ctx.moveTo(p.x, p.y); ctx.lineTo(g.x, g.y); ctx.stroke(); ctx.setLineDash([]);
    const f = s.car.forward(); if (k >= 1) arrow(p.x, p.y, p.x + f.x * 60, p.y + f.y * 60, C.blue, 3, 9);
    drawCar(p.x, p.y, s.car.body.getAngle(), C.purple, 1);
    ctx.fillStyle = "rgba(10,14,24,.88)"; rr(st.x + st.w / 2 - 165, st.y + st.h / 2 - 75, 330, 150, 14); ctx.fill();
    if (k >= 1) text(`local = (${s.info.local.x.toFixed(1)}, ${s.info.local.y.toFixed(1)})`, st.x + st.w / 2, st.y + st.h / 2 - 38, 19, C.ink, "center", "bold");
    if (k >= 2) { text(`ángulo = ${(s.info.ang * 57.3).toFixed(0)}°`, st.x + st.w / 2, st.y + st.h / 2 - 2, 20, C.amber, "center", "bold"); text(`steer = ${s.info.steer.toFixed(2)}`, st.x + st.w / 2, st.y + st.h / 2 + 32, 20, C.green, "center", "bold"); }
    if (k < 1) text(`waypoint objetivo: ${s.target}`, st.x + st.w / 2, st.y + st.h / 2 + 6, 22, C.amber, "center", "bold");
    if (k >= 3) text(Math.abs(s.info.ang) > 0.6 ? "curva cerrada: gas 0,4" : "gas a fondo", st.x + st.w / 2, st.y + st.h / 2 + 62, 16, C.ink2, "center", "bold");
  }
};

// RESUMEN
S.resumen = {
  full: true,
  init() { return {}; },
  draw(s, lt, sc, st) {
    const k = frasesIdx(sc, lt + sc.start);
    ctx.fillStyle = "#12192a"; ctx.fillRect(st.x, st.y, st.w, st.h);
    const items = [
      ["Box2D en metros", "PIXEL_TO_METERS al entrar, METERS_TO_PIXELS al dibujar", 0],
      ["Cuerpos + fixtures", "estático · dinámico · cinemático · SetAsBox con medias medidas", 0],
      ["Fuerza vs impulso", "fuerza: poco a poco (motor) · impulso: de golpe (agarre, turbo)", 1],
      ["Rozamiento a mano", "vista cenital: gravedad 0 y arrastre -k·v", 2],
      ["Agarre y derrape", "impulso = -m · v_lateral, con límite (freno de mano × 0,25)", 2],
      ["Sensores y vueltas", "checkpoints en orden con %, nunca destruir en el callback", 3],
      ["IA", "GetLocalPoint + atan2f → volante, waypoints con %", 3]];
    items.forEach(([t, d, from], i) => {
      const on = k >= from; const y = st.y + 40 + i * 66;
      ctx.globalAlpha = on ? 1 : 0.18;
      ctx.fillStyle = "#1c2438"; rr(st.x + 60, y, st.w - 120, 54, 12); ctx.fill();
      ctx.fillStyle = C.green; ctx.beginPath(); ctx.arc(st.x + 92, y + 27, 14, 0, 7); ctx.fill();
      text("✓", st.x + 92, y + 34, 18, "#0e1320", "center", "bold");
      text(t, st.x + 122, y + 34, 24, C.ink, "left", "bold");
      text(d, st.x + 430, y + 33, 18, C.ink2, "left");
      ctx.globalAlpha = 1;
    });
    if (k >= 4) label("Practica cada idea en GameDev Duo · ¡A programar!", W / 2, st.y + st.h - 6, C.amber, 24);
  }
};

// ---------------- composición de un frame ----------------
