"use strict";
// ---------------- Tipos genéricos de escena ----------------
function at(sc, lt, i) { const f = sc.frases[Math.min(i, sc.frases.length - 1)]; return lt + sc.start - f.start; }  // segundos desde que empezó la frase i
function appear(sc, lt, i, dur = 0.5) { return i < 0 ? 1 : ease(at(sc, lt, i) / dur); }
function spaced(s, x, y, size, color, sp = 2, weight = "700", align = "left") { const old = ctx.letterSpacing; try { ctx.letterSpacing = sp + "px"; } catch (e) {} text(s, x, y, size, color, align, weight, FONT); try { ctx.letterSpacing = "0.3px"; } catch (e) {} }

function fondoPortada(lt) {
  const g = ctx.createLinearGradient(0, 0, W, H); g.addColorStop(0, "#0b1224"); g.addColorStop(1, "#141030"); ctx.fillStyle = g; ctx.fillRect(0, 0, W, H);
  ctx.strokeStyle = "rgba(255,255,255,.035)"; ctx.lineWidth = 1;
  for (let x = (-(lt * 12) % 48); x < W; x += 48) { ctx.beginPath(); ctx.moveTo(x, 0); ctx.lineTo(x, H); ctx.stroke(); }
  for (let y = 0; y < H; y += 48) { ctx.beginPath(); ctx.moveTo(0, y); ctx.lineTo(W, y); ctx.stroke(); }
  // trazada decorativa
  ctx.strokeStyle = "rgba(255,182,39,.10)"; ctx.lineWidth = 46; ctx.beginPath(); ctx.ellipse(980, 330, 330, 230, -0.2, 0, 7); ctx.stroke();
  ctx.strokeStyle = "rgba(255,255,255,.08)"; ctx.lineWidth = 2; ctx.setLineDash([14, 14]); ctx.beginPath(); ctx.ellipse(980, 330, 330, 230, -0.2, 0, 7); ctx.stroke(); ctx.setLineDash([]);
  const a = lt * 0.45, px = 980 + Math.cos(a) * 330 * Math.cos(-0.2) - Math.sin(a) * 230 * Math.sin(-0.2), py = 330 + Math.cos(a) * 330 * Math.sin(-0.2) + Math.sin(a) * 230 * Math.cos(-0.2);
  const a2 = a + 0.01, qx = 980 + Math.cos(a2) * 330 * Math.cos(-0.2) - Math.sin(a2) * 230 * Math.sin(-0.2), qy = 330 + Math.cos(a2) * 330 * Math.sin(-0.2) + Math.sin(a2) * 230 * Math.cos(-0.2);
  ctx.globalAlpha = 0.9; drawCar(px, py, Math.atan2(qy - py, qx - px) + Math.PI / 2, C.amber, 1.2, true); ctx.globalAlpha = 1;
}

S.__portada = {
  full: true, own: true,
  init() { return {}; },
  draw(s, lt, sc) {
    fondoPortada(lt);
    const a = ease(lt / 0.9);
    ctx.globalAlpha = a;
    spaced(TL.serie || "FÍSICA DE JUEGOS CON BOX2D  ·  CURSO EN 7 CLASES", 70, 118, 15, C.amber, 3);
    text("Clase", 70, 210, 40, C.ink2, "left", "600", DISP);
    text(String(sc.num), 70 + 128, 250, 130, C.amber, "left", "700", DISP);
    const tl = wrapText(sc.titulo, 640, `700 50px ${DISP}`);
    tl.forEach((l, i) => text(l, 70, 320 + i * 56, 48, C.ink, "left", "700", DISP));
    // objetivos
    const oy = 320 + tl.length * 56 + 6;
    spaced("HOY APRENDERÁS", 70, oy, 14, C.ink3, 3);
    sc.objetivos.forEach(([t, k], i) => {
      const v = appear(sc, lt, k, 0.6) * a; ctx.globalAlpha = 0.15 + 0.85 * v;
      ctx.font = `600 21px ${FONT}`; const w0 = Math.max(...sc.objetivos.filter((_, j) => j % 2 === 0).map(([q]) => ctx.measureText(q).width));
      const two = 70 + 36 + w0 + 50 + Math.max(...sc.objetivos.filter((_, j) => j % 2 === 1).map(([q]) => ctx.measureText(q).width)) + 36 < 1230;
      const x = two ? 70 + (i % 2) * Math.max(330, w0 + 86) : 70, y = oy + 18 + (two ? Math.floor(i / 2) : i) * (two ? 44 : 36);
      ctx.fillStyle = v > 0.5 ? C.green : C.line; ctx.beginPath(); ctx.arc(x + 14, y + 12, 11, 0, 7); ctx.fill();
      text("✓", x + 14, y + 18, 15, "#0a0f1d", "center", "800", "DejaVu Sans");
      text(t, x + 36, y + 20, 21, C.ink, "left", "600");
    });
    ctx.globalAlpha = 1;
  }
};

S.__puntos = {
  full: true,
  init() { return {}; },
  draw(s, lt, sc, st) {
    bgStage(st, "#0f1628");
    const k = rawIdx(sc, lt + sc.start);
    const items = sc.items, n = items.length, cols = n > 3 ? 2 : n, rows = Math.ceil(n / cols);
    const pad = 28, gap = 18, notaH = sc.nota ? 70 : 0;
    const cw = (st.w - pad * 2 - gap * (cols - 1)) / cols, ch = Math.min(150, (st.h - pad * 2 - gap * (rows - 1) - notaH) / rows);
    const y0 = st.y + pad + Math.max(0, (st.h - pad * 2 - notaH - rows * ch - (rows - 1) * gap) / 2);
    items.forEach(([t, d, kk], i) => {
      const v = appear(sc, lt, kk, 0.5), cur = k === kk;
      const x = st.x + pad + (i % cols) * (cw + gap), y = y0 + Math.floor(i / cols) * (ch + gap) + (1 - v) * 18;
      ctx.globalAlpha = 0.12 + 0.88 * v;
      ctx.fillStyle = cur ? "#1c2744" : C.panel; rr(x, y, cw, ch, 14); ctx.fill();
      ctx.strokeStyle = cur ? C.amber : C.line; ctx.lineWidth = cur ? 2.5 : 1.5; ctx.stroke();
      ctx.fillStyle = cur ? C.amber : "#26314d"; ctx.beginPath(); ctx.arc(x + 40, y + ch / 2, 22, 0, 7); ctx.fill();
      text(String(i + 1), x + 40, y + ch / 2 + 8, 22, cur ? "#0a0f1d" : C.ink, "center", "700", DISP);
      const tw = cw - 100;
      const tl = wrapText(t, tw, `700 25px ${DISP}`);
      const dl = d ? wrapText(d, tw, `400 19px ${MONO}`) : [];
      const blockH = tl.length * 30 + (dl.length ? 10 + dl.length * 26 : 0);
      let ty = y + ch / 2 - blockH / 2 + 24;
      tl.forEach((l) => { text(l, x + 80, ty, 25, C.ink, "left", "700", DISP); ty += 30; });
      ty += 6; dl.forEach((l) => { text(l, x + 80, ty, 19, cur ? C.amber : C.ink2, "left", "400", MONO); ty += 26; });
    });
    ctx.globalAlpha = 1;
    if (sc.nota) {
      const [t, kk] = sc.nota, v = appear(sc, lt, kk, 0.5); ctx.globalAlpha = v;
      const y = st.y + st.h - pad - 56;
      ctx.fillStyle = "rgba(90,169,255,.12)"; rr(st.x + pad, y, st.w - pad * 2, 56, 12); ctx.fill(); ctx.strokeStyle = C.blue; ctx.lineWidth = 1.5; ctx.stroke();
      ctx.fillStyle = C.blue; ctx.beginPath(); ctx.arc(st.x + pad + 30, y + 28, 13, 0, 7); ctx.fill(); text("i", st.x + pad + 30, y + 35, 18, "#0a0f1d", "center", "800");
      text(t, st.x + pad + 56, y + 36, 21, C.ink, "left", "600");
      ctx.globalAlpha = 1;
    }
  }
};

S.__calc = {
  full: true,
  init() { return {}; },
  draw(s, lt, sc, st) {
    bgStage(st, "#0f1628"); grid(st, 32, "rgba(255,255,255,.03)");
    const k = rawIdx(sc, lt + sc.start);
    const n = sc.lines.length, lh = Math.min(74, (st.h - 60) / n), y0 = st.y + (st.h - n * lh) / 2 + lh * 0.62;
    sc.lines.forEach(([t, kk], i) => {
      const v = appear(sc, lt, kk, 0.45), cur = kk === k || (i === n - 1 && k > kk && sc.lines.every(([, q]) => q <= kk));
      const y = y0 + i * lh;
      ctx.globalAlpha = v * (cur ? 1 : 0.62);
      const bad = t.startsWith("✗");
      if (cur) { ctx.fillStyle = bad ? "rgba(255,107,107,.12)" : "rgba(255,182,39,.10)"; rr(st.x + 40, y - lh * 0.62, st.w - 80, lh * 0.86, 10); ctx.fill(); ctx.fillStyle = bad ? C.red : C.amber; rr(st.x + 40, y - lh * 0.62, 5, lh * 0.86, 2); ctx.fill(); }
      text(String(i + 1), st.x + 78, y, 18, C.ink3, "center", "600", MONO);
      let size = 30; ctx.font = `600 ${size}px ${MONO}`; const w = ctx.measureText(t).width; if (w > st.w - 180) size = size * (st.w - 180) / w;
      text(t, st.x + 110, y, size, bad ? C.red : cur ? C.ink : C.ink2, "left", "600", MONO);
    });
    ctx.globalAlpha = 1;
  }
};

S.__codigo = {
  full: true, own: true,
  init() { return {}; },
  draw(s, lt, sc, st) {
    const k = rawIdx(sc, lt + sc.start), f = sc.frases[Math.max(0, k)];
    drawCode(st, sc.code, f && f.hl, ease(lt / 0.6), fileFor(sc));
  }
};

S.__comparar = {
  full: true,
  init() { return {}; },
  draw(s, lt, sc, st) {
    bgStage(st, "#0f1628");
    const k = rawIdx(sc, lt + sc.start);
    const pad = 26, colW = (st.w - pad * 3 - 200) / 2, xL = st.x + pad + 200, xR = xL + colW + pad;
    label("✗  Mal", xL + colW / 2, st.y + 46, C.red, 20); label("✓  Bien", xR + colW / 2, st.y + 46, C.green, 20);
    const nLines = sc.pares.map(([a, b]) => Math.max(a.split("\n").length, b.split("\n").length));
    const totalL = nLines.reduce((x, y) => x + y, 0);
    const avail = st.h - 90 - pad - (sc.pares.length - 1) * 14;
    const lh = Math.min(30, avail / (totalL + sc.pares.length * 1.1));
    let y = st.y + 76;
    sc.pares.forEach(([mal, bien, nom, kk], i) => {
      const v = appear(sc, lt, kk, 0.5), cur = k === kk; const h = nLines[i] * lh + lh * 1.1;
      ctx.globalAlpha = 0.1 + 0.9 * v;
      ctx.fillStyle = cur ? "#1c2744" : C.panel; rr(st.x + pad, y, st.w - pad * 2, h, 12); ctx.fill();
      if (cur) { ctx.strokeStyle = C.amber; ctx.lineWidth = 2; ctx.stroke(); }
      const nl = wrapText(nom, 170, `700 18px ${FONT}`); nl.forEach((l, j) => text(l, st.x + pad + 16, y + h / 2 - (nl.length - 1) * 11 + 6 + j * 22, 18, cur ? C.amber : C.ink, "left", "700"));
      const sz = Math.min(17, lh * 0.62);
      [[mal, xL, C.red], [bien, xR, C.green]].forEach(([code, x, col]) => {
        ctx.fillStyle = "#070b16"; rr(x, y + 8, colW, h - 16, 8); ctx.fill(); ctx.fillStyle = col; rr(x, y + 8, 4, h - 16, 2); ctx.fill();
        code.split("\n").forEach((ln, j) => {
          let size = sz; ctx.font = `400 ${size}px ${MONO}`; const w = ctx.measureText(ln).width; if (w > colW - 30) size = size * (colW - 30) / w;
          const isCom = ln.trim().startsWith("//");
          text(ln, x + 16, y + 8 + lh * 0.55 + (j + 0.5) * lh, size, isCom ? "#7f88a6" : C.ink, "left", "400", MONO);
        });
      });
      y += h + 14;
    });
    ctx.globalAlpha = 1;
  }
};

S.__cierre = {
  full: true,
  init() { return {}; },
  draw(s, lt, sc, st) {
    bgStage(st, "#0f1628");
    const k = rawIdx(sc, lt + sc.start);
    const lw = st.w * 0.6;
    spaced("LO QUE TE LLEVAS", st.x + 40, st.y + 52, 14, C.ink3, 3);
    const n = sc.items.length, ih = Math.min(66, (st.h - 110) / n);
    sc.items.forEach(([t, kk], i) => {
      const v = appear(sc, lt, kk, 0.5), y = st.y + 76 + i * ih;
      ctx.globalAlpha = 0.12 + 0.88 * v;
      ctx.fillStyle = C.panel; rr(st.x + 40, y, lw - 40, ih - 12, 12); ctx.fill();
      ctx.fillStyle = C.green; ctx.beginPath(); ctx.arc(st.x + 70, y + (ih - 12) / 2, 13, 0, 7); ctx.fill();
      text("✓", st.x + 70, y + (ih - 12) / 2 + 6, 16, "#0a0f1d", "center", "800", "DejaVu Sans");
      let size = 22; ctx.font = `600 ${size}px ${FONT}`; const w = ctx.measureText(t).width; if (w > lw - 120) size *= (lw - 120) / w;
      text(t, st.x + 96, y + (ih - 12) / 2 + 8, size, C.ink, "left", "600");
    });
    ctx.globalAlpha = 1;
    const last = sc.frases.length - 1, v = appear(sc, lt, last, 0.7);
    ctx.globalAlpha = v;
    const x = st.x + lw + 20, w = st.w - lw - 60, y = st.y + st.h / 2 - 90;
    ctx.fillStyle = "#1c2744"; rr(x, y, w, 180, 16); ctx.fill(); ctx.strokeStyle = C.amber; ctx.lineWidth = 2; ctx.stroke();
    spaced("A CONTINUACIÓN", x + 24, y + 42, 13, C.amber, 3);
    wrapText(sc.siguiente, w - 48, `700 28px ${DISP}`).forEach((l, i) => text(l, x + 24, y + 86 + i * 34, 28, C.ink, "left", "700", DISP));
    ctx.globalAlpha = 1;
  }
};


S.__pregunta = {
  full: true,
  init() { return {}; },
  draw(s, lt, sc, st) {
    bgStage(st, "#0f1628");
    const T = lt + sc.start, k = rawIdx(sc, T), rev = k >= sc.revela;
    spaced("PREGUNTA DE REPASO", st.x + 40, st.y + 46, 14, C.amber, 3);
    const ql = wrapText(sc.pregunta, st.w - 80, `700 30px ${DISP}`);
    ql.forEach((l, i) => text(l, st.x + 40, st.y + 92 + i * 38, 30, C.ink, "left", "700", DISP));
    const oy = st.y + 92 + ql.length * 38 + 10, n = sc.opciones.length, cols = 2, gap = 16;
    const cw = (st.w - 80 - gap) / cols, chh = 70;
    sc.opciones.forEach((o, i) => {
      const x = st.x + 40 + (i % cols) * (cw + gap), y = oy + Math.floor(i / cols) * (chh + gap);
      const ok = i === sc.correcta;
      ctx.globalAlpha = rev && !ok ? 0.35 : appear(sc, lt, 0, 0.5);
      ctx.fillStyle = rev && ok ? "rgba(91,209,122,.16)" : C.panel; rr(x, y, cw, chh, 14); ctx.fill();
      ctx.strokeStyle = rev && ok ? C.green : C.line; ctx.lineWidth = rev && ok ? 3 : 1.5; ctx.stroke();
      ctx.fillStyle = rev && ok ? C.green : "#26314d"; ctx.beginPath(); ctx.arc(x + 36, y + chh / 2, 20, 0, 7); ctx.fill();
      text("ABCD"[i], x + 36, y + chh / 2 + 7, 20, rev && ok ? "#0a0f1d" : C.ink, "center", "700", DISP);
      let size = 22; ctx.font = `600 ${size}px ${FONT}`; const w = ctx.measureText(o).width; if (w > cw - 90) size *= (cw - 90) / w;
      text(o, x + 70, y + chh / 2 + 8, size, C.ink, "left", "600");
      if (rev && ok) text("✓", x + cw - 30, y + chh / 2 + 10, 28, C.green, "center", "800", "DejaVu Sans");
    });
    ctx.globalAlpha = 1;
    // cuenta atrás durante el silencio
    const f1 = sc.frases[1], fin = f1.end + (f1.silencio || 0);
    if (T > f1.end && T < fin + 0.3) {
      const left = Math.max(0, fin - T), cx = st.x + st.w - 80, cy = st.y + 60;
      ctx.strokeStyle = "#26314d"; ctx.lineWidth = 8; ctx.beginPath(); ctx.arc(cx, cy, 34, 0, 7); ctx.stroke();
      ctx.strokeStyle = C.amber; ctx.beginPath(); ctx.arc(cx, cy, 34, -Math.PI / 2, -Math.PI / 2 + Math.PI * 2 * left / (f1.silencio || 1)); ctx.stroke();
      text(String(Math.ceil(left)), cx, cy + 12, 32, C.ink, "center", "700", DISP);
      text("piensa…", cx, cy + 62, 15, C.ink2, "center", "600");
    }
  }
};

// ---------------- composición ----------------
let curId = null, state = null;
function fileFor(sc) {
  if (sc.archivo) return sc.archivo; const c = sc.code || "";
  if (/AICar|steer =|waypoint|RayCast|target =/.test(c)) return "AICar.cpp";
  if (/Car::|GetLateralVelocity|throttle|max_lateral|forward/.test(c)) return "Car.cpp";
  if (/DrawTexture|RAD2DEG/.test(c)) return "Car.cpp · Draw";
  if (/index|checkpoint|LapCompleted|filter|CAT_/.test(c)) return "ModuleGame.cpp";
  if (/b2Vec2 a|b2Dot\(b2Vec2/.test(c)) return "b2Math.h";
  return "ModulePhysics.cpp";
}
function rendererFor(sc) { return sc.tipo === "demo" ? S[sc.demo] : S["__" + sc.tipo]; }
function frame(t) {
  const sc = TL.escenas.find((e) => t >= e.start && t < e.end) || TL.escenas[TL.escenas.length - 1];
  const R = rendererFor(sc);
  const full = sc.tipo !== "demo";
  const st = full ? STAGE_FULL : STAGE;
  if (curId !== sc.id) { curId = sc.id; state = R.init(st); HL.init = false; }
  const lt = t - sc.start;
  try { ctx.letterSpacing = "0.3px"; } catch (e) {}
  ctx.fillStyle = C.bg; ctx.fillRect(0, 0, W, H);
  const idx = TL.escenas.indexOf(sc);
  if (sc.tipo === "portada") R.draw(state, lt, sc, st);
  else {
    // cabecera
    ctx.fillStyle = C.amber; rr(30, 24, 46, 46, 10); ctx.fill();
    text(TL.badge || "b2", 53, 55, 22, "#0a0f1d", "center", "700", DISP);
    spaced(`CLASE ${TL.num} · ${TL.titulo.toUpperCase()}`, 92, 40, 12, C.ink3, 2.2);
    text(sc.titulo, 92, 74, 30, C.ink, "left", "700", DISP);
    const n = TL.escenas.length;
    for (let i = 0; i < n; i++) { ctx.fillStyle = i < idx ? C.amber : i === idx ? C.ink : "#26314d"; const x = W - 30 - (n - i) * 18 + 9; ctx.beginPath(); ctx.arc(x, 47, i === idx ? 5.5 : 4, 0, 7); ctx.fill(); }
    if (R.own) R.draw(state, lt, sc, st);
    else { stageClip(st); R.draw(state, lt, sc, st); ctx.restore(); ctx.strokeStyle = C.line; ctx.lineWidth = 1.5; rr(st.x, st.y, st.w, st.h, 16); ctx.stroke(); }
    if (!full) { const k = rawIdx(sc, t), f = sc.frases[Math.max(0, k)]; drawCode(CODE, sc.code, f && f.hl, ease((lt - 0.3) / 0.8), fileFor(sc)); }
  }
  // subtítulos
  const f = sc.frases.find((fr) => t >= fr.start - 0.05 && t < fr.end + 0.35);
  if (f) {
    const lines = wrapText(f.text, 1160, `600 24px ${FONT}`);
    const lh = 31, y0 = 652 - (lines.length - 1) * lh / 2;
    lines.forEach((ln, i) => {
      ctx.font = `600 24px ${FONT}`; const w = ctx.measureText(ln).width;
      ctx.fillStyle = "rgba(0,0,0,.62)"; rr(W / 2 - w / 2 - 14, y0 + i * lh - 24, w + 28, 33, 8); ctx.fill();
      text(ln, W / 2, y0 + i * lh, 24, "#fff", "center", "600");
    });
  }
  ctx.fillStyle = "#151d33"; ctx.fillRect(0, H - 5, W, 5);
  ctx.fillStyle = C.amber; ctx.fillRect(0, H - 5, W * t / TL.total, 5);
  const fin = Math.min(1, lt / 0.35), fout = Math.min(1, (sc.end - t) / 0.35);
  const a = 1 - Math.min(fin, fout);
  if (a > 0) { ctx.fillStyle = `rgba(0,0,0,${a})`; ctx.fillRect(0, 0, W, H); }
}
window.fontsReady = async () => { await Promise.all(["400 16px Inter", "600 16px Inter", "700 16px Inter", "800 16px Inter", "600 16px 'Space Grotesk'", "700 16px 'Space Grotesk'", "400 16px 'JetBrains Mono'", "italic 400 16px 'JetBrains Mono'"].map((f) => document.fonts.load(f))); return document.fonts.check("700 16px 'Space Grotesk'"); };
window.setTimeline = (tl) => { TL = tl; curId = null; };
window.renderFrames = (i0, n, q) => { const out = []; for (let i = i0; i < i0 + n; i++) { frame(i / FPS); out.push(cv.toDataURL("image/jpeg", q || 0.92)); } return out; };
window.renderAt = (t) => { frame(t); };
