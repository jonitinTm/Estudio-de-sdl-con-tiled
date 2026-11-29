"use strict";
// ---------------- Demos de las clases 0 y 6 ----------------
S.bucle = {
  init() { return { frame: 0, last: -1, trail: [] }; },
  draw(s, lt, sc, st) {
    bgStage(st);
    const k = rawIdx(sc, lt + sc.start);
    const P = 1.5, ph = (lt % P) / P, cyc = Math.floor(lt / P);
    if (cyc !== s.last) { s.last = cyc; s.frame++; s.trail.push(s.frame); if (s.trail.length > 9) s.trail.shift(); }
    const cx = st.x + st.w / 2, cy = st.y + 210, R = 130;
    const etapas = [["Leer input", "teclas", C.blue], ["Actualizar", "física + reglas", C.amber], ["Dibujar", "pantalla", C.green]];
    const act = Math.floor(ph * 3);
    ctx.strokeStyle = "#26314d"; ctx.lineWidth = 6; ctx.beginPath(); ctx.arc(cx, cy, R, 0, 7); ctx.stroke();
    ctx.strokeStyle = C.amber; ctx.lineWidth = 6; ctx.beginPath(); ctx.arc(cx, cy, R, -Math.PI / 2, -Math.PI / 2 + ph * Math.PI * 2); ctx.stroke();
    etapas.forEach(([t, d, col], i) => {
      const a = -Math.PI / 2 + i * Math.PI * 2 / 3, x = cx + Math.cos(a) * R, y = cy + Math.sin(a) * R;
      const on = i === act, hi = k >= 1 && k <= 3 ? k - 1 === i : on;
      ctx.fillStyle = hi ? col : "#1a2440"; rr(x - 92, y - 32, 184, 64, 14); ctx.fill();
      ctx.strokeStyle = col; ctx.lineWidth = 2; ctx.stroke();
      text(t, x, y - 4, 21, hi ? "#0a0f1d" : C.ink, "center", "700", DISP);
      text(d, x, y + 20, 14, hi ? "#0a0f1d" : C.ink2, "center", "600");
    });
    text(`frame ${s.frame}`, cx, cy + 10, 28, C.ink, "center", "700", MONO);
    // pelota que avanza un poco cada frame
    const by = st.y + st.h - 60;
    ctx.strokeStyle = "#26314d"; ctx.lineWidth = 2; ctx.beginPath(); ctx.moveTo(st.x + 40, by); ctx.lineTo(st.x + st.w - 40, by); ctx.stroke();
    s.trail.forEach((f, i) => { const x = st.x + 60 + ((f * 34) % (st.w - 120)); ctx.globalAlpha = (i + 1) / s.trail.length; ctx.fillStyle = C.orange; ctx.beginPath(); ctx.arc(x, by - 14, 11, 0, 7); ctx.fill(); });
    ctx.globalAlpha = 1;
    text("cada frame: un poco más lejos → parece movimiento", st.x + 40, by + 34, 16, C.ink2, "left", "600");
    text("(a cámara lenta: de verdad son 60 vueltas por segundo)", st.x + st.w - 40, st.y + 30, 14, C.ink3, "right", "400");
  }
};

S.coords = {
  init() { return {}; },
  draw(s, lt, sc, st) {
    bgStage(st, "#0f1628");
    const k = rawIdx(sc, lt + sc.start);
    const x0 = st.x + 60, y0 = st.y + 50, w = st.w - 110, h = st.h - 100;
    ctx.fillStyle = "#131c33"; rr(x0, y0, w, h, 8); ctx.fill(); ctx.strokeStyle = C.line; ctx.lineWidth = 2; ctx.stroke();
    ctx.fillStyle = C.amber; ctx.beginPath(); ctx.arc(x0, y0, 8, 0, 7); ctx.fill();
    label("(0, 0)", x0 + 46, y0 + 34, C.amber, 18);
    if (k >= 1) { arrow(x0, y0, x0 + 220, y0, C.blue, 5); text("x +", x0 + 230, y0 + 6, 22, C.blue, "left", "700"); arrow(x0, y0, x0, y0 + 220, C.green, 5); text("y +", x0 + 10, y0 + 248, 22, C.green, "left", "700"); }
    // punto que se mueve con sus coordenadas
    const px = x0 + 300 + Math.cos(lt * 0.7) * 120, py = y0 + 190 + Math.sin(lt * 0.9) * 90;
    ctx.fillStyle = "#fff"; ctx.beginPath(); ctx.arc(px, py, 7, 0, 7); ctx.fill();
    text(`(${Math.round(px - x0)}, ${Math.round(py - y0)})`, px + 12, py - 10, 17, C.ink, "left", "600", MONO);
    if (k >= 2) { const ax = x0 + w - 120, ay = y0 + h - 60; arrow(ax, ay, ax, ay - 130, C.red, 6); label("subir = y negativa", ax, ay - 150, C.red, 17); }
    if (k >= 3) { const cx = x0 + w - 260, cy = y0 + h - 90; drawCar(cx, cy, 0, C.purple, 1.4); arrow(cx, cy - 34, cx, cy - 100, C.blue, 4); text("(0, -1)", cx + 12, cy - 84, 17, C.blue, "left", "700", MONO); }
    if (k >= 4) {
      const cx = x0 + 150, cy = y0 + h - 100; const a = (lt * 0.8) % (Math.PI * 1.5);
      ctx.strokeStyle = C.amber; ctx.lineWidth = 3; ctx.beginPath(); ctx.arc(cx, cy, 50, -Math.PI / 2, -Math.PI / 2 + a); ctx.stroke();
      arrow(cx, cy, cx + Math.cos(-Math.PI / 2 + a) * 50, cy + Math.sin(-Math.PI / 2 + a) * 50, C.amber, 3, 10);
      text("ángulo + = sentido horario", cx - 60, cy + 82, 17, C.amber, "left", "700");
    }
  }
};

S.montaje = {
  init() { const w = mkWorld(0, 0); const car = mkCar(w, 0, 0, Math.PI / 2); return { w, car, stage: -1, marks: [], t0: 0 }; },
  draw(s, lt, sc, st) {
    const k = rawIdx(sc, lt + sc.start), stage = Math.max(0, Math.min(4, k));
    const cm = cam(st, 24, st.w / 2, st.h / 2 + 20, false), b = s.car.body;
    if (stage !== s.stage) {
      s.stage = stage; s.t0 = lt; s.marks = [];
      b.setPosition(V(-10, 2)); b.setAngle(Math.PI / 2); b.setLinearVelocity(V(0, 0)); b.setAngularVelocity(0);
      s.car.grip = stage >= 1; s.car.maxLat = stage >= 4 ? 0.5 : 99; s.car.drag = stage >= 2 ? 0.35 : 0;
      if (stage <= 1) b.applyLinearImpulse(V(b.getMass() * 7, 0), b.getWorldCenter(), true);
    }
    const t = lt - s.t0;
    for (let n = 0; n < 2; n++) {
      s.car.handbrake = stage >= 4 && (t % 3.2) > 2.2;
      s.car.friction();
      if (stage >= 2) s.car.drive(1);
      if (stage <= 1) b.setAngularVelocity(t > 0.8 && t < 1.6 ? -1.6 : 0);
      else if (stage >= 3) s.car.steer(stage === 4 ? 0.85 : Math.sin(t * 1.3) * 0.8);
      else b.setAngularVelocity(0);
      s.w.step(1 / 60, 8, 3);
    }
    const p = b.getPosition(); const lim = 13.5, limy = 9.5;
    if (Math.abs(p.x) > lim || Math.abs(p.y) > limy) b.setPosition(V(p.x > lim ? -lim : p.x < -lim ? lim : p.x, p.y > limy ? -limy : p.y < -limy ? limy : p.y));
    bgStage(st, C.asphalt); grid(st, 48, "rgba(255,255,255,.04)");
    if (s.car.drifting) { const r = s.car.right(), f = s.car.forward(); [-1, 1].forEach((q) => s.marks.push(cm.w2s(V(p.x + r.x * 0.45 * q + f.x * 0.6, p.y + r.y * 0.45 * q + f.y * 0.6)))); }
    if (s.marks.length > 1800) s.marks.splice(0, 200);
    ctx.fillStyle = "rgba(10,10,10,.55)"; s.marks.forEach((m) => { ctx.beginPath(); ctx.arc(m.x, m.y, 3, 0, 7); ctx.fill(); });
    const sp = cm.w2s(b.getPosition()); drawCar(sp.x, sp.y, b.getAngle(), C.red, 1.3, s.car.drifting);
    const lat = s.car.lat(); if (Math.hypot(lat.x, lat.y) > 0.3) arrow(sp.x, sp.y, sp.x + lat.x * 22, sp.y + lat.y * 22, C.red, 4, 10);
    // pasos
    const nombres = ["1 Nada", "2 Agarre", "3 Motor", "4 Dirección", "5 Derrape"];
    nombres.forEach((nm, i) => { const x = st.x + 16 + i * 131, on = i <= stage, cur = i === stage;
      ctx.fillStyle = cur ? C.amber : on ? "#2b3a5c" : "rgba(10,14,24,.7)"; rr(x, st.y + 14, 123, 38, 10); ctx.fill();
      text(nm, x + 61, st.y + 39, 16, cur ? "#0a0f1d" : on ? C.ink : C.ink3, "center", "700"); });
    text(`${s.car.speed().toFixed(1)} m/s${s.car.handbrake ? " · freno de mano" : ""}`, st.x + st.w - 20, st.y + st.h - 18, 16, C.ink2, "right", "600", MONO);
  }
};
