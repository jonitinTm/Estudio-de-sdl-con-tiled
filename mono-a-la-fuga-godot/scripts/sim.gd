class_name Sim
extends RefCounted
## La partida: física de Tico, Gruñón, avispas, monedas y banderas.
## No dibuja nada: avisa con la señal `ev` y la vista 3D reacciona.
## Así se puede probar sin pantalla (tests/bot.gd).

signal ev(tipo: String, d: Dictionary)

var w: Mundo
var m := {}
var gor := {}
var run := {}
var inp := {"down": false, "buf": 0.0}
var cp = null                 # foto de la última bandera
var asist := {"tramo": -1, "n": 0, "f": 1.0, "ult": -1}


func empezar(nivel: int) -> void:
	w = Mundo.nuevo(nivel)
	m = {"x": C.CL, "y": 0.0, "vx": 0.0, "vy": 0.0, "st": "cling", "side": "L", "hook": null, "L": 0.0,
		"cd": 0.0, "inv": 0.0, "last_hook": null, "solt_t": -9.0, "face": 1.0, "sx": 1.0, "sy": 1.0, "flip": 0.0,
		"dtm": 0.0, "dvx": 0.0, "dvy": 0.0, "drot": 0.0}
	gor = {"y": -C.GAP, "roar": 0.0, "near": false}
	run = {"lvl": nivel, "coins": 0, "t": 0.0, "max": 0.0, "cause": "", "combo": 0, "combo_t": 0.0,
		"chain": 0, "land_t": -9.0, "won": false, "muertes": 0, "danger": false}
	inp = {"down": false, "buf": 0.0}
	cp = null
	_ayuda_volver()
	ev.emit("empieza", {"lvl": nivel})


# ---------- banderas ----------
func _foto() -> Dictionary:
	var c := []
	for k in w.coins:
		c.append(k.got)
	var mm := m.duplicate()
	mm.hook = null
	mm.last_hook = null
	return {"m": mm, "gor": gor.duplicate(), "run": run.duplicate(), "coins": c, "wasps": w.wasps.duplicate(true),
		"cps": w.cps.map(func(x): return x.got)}


func desde_bandera() -> void:
	if cp == null:
		var muertes: int = run.muertes
		empezar(run.lvl)
		run.muertes = muertes
		return
	m = cp.m.duplicate()
	gor = cp.gor.duplicate()
	var muertes: int = run.muertes
	run = cp.run.duplicate()
	run.muertes = muertes
	for i in w.coins.size():
		w.coins[i].got = cp.coins[i]
	w.wasps = cp.wasps.duplicate(true)
	for i in w.cps.size():
		w.cps[i].got = cp.cps[i]
	m.inv = 1.6
	m.st = "cling"
	gor.y = m.y - C.GAP - 80.0
	inp = {"down": false, "buf": 0.0}
	_ayuda_volver()
	ev.emit("sigue", {})


# ---------- ayuda automática ----------
func _ayuda_muerte() -> void:
	var i := w.tramo_de(m.y)
	if i == asist.tramo:
		asist.n += 1
	else:
		asist.tramo = i
		asist.n = 1


func _ayuda_volver() -> void:
	asist.f = 0.8 if asist.n >= C.AYUDA_LENTO20 else (0.9 if asist.n >= C.AYUDA_LENTO10 else 1.0)


func _ayuda_paso() -> void:
	# al pasar 2 tramos más allá del difícil, la ayuda se va quitando
	if asist.tramo >= 0 and w.tramo_de(m.y) > asist.tramo + 1:
		asist.f = minf(1.0, asist.f + 0.1)
		if asist.f >= 1.0:
			asist.n = 0
			asist.tramo = -1


func resaltar_tramo() -> int:
	return asist.tramo if asist.n >= C.AYUDA_RESALTAR else -1


# ---------- acciones ----------
func pulsar() -> void:
	inp.down = true
	inp.buf = C.BUF


func soltar_boton() -> void:
	inp.down = false


func saltar() -> void:
	m.vx = (1.0 if m.side == "L" else -1.0) * C.JX
	m.vy = C.JUMP * C.JY
	m.face = 1.0 if m.side == "L" else -1.0
	var de: String = m.side
	m.st = "air"
	m.side = ""
	inp.buf = 0.0
	m.sx = 0.72
	m.sy = 1.32
	run.chain = run.chain + 1 if run.t - run.land_t < 0.3 else 1
	var c: int = run.chain
	if c >= C.RACHA[0]:
		if c >= C.RACHA[1]:
			run.coins += 1
		var txt := "¡IMPARABLE x%d!" % c if c >= C.RACHA[2] else ("¡VELOZ x%d! +1" % c if c >= C.RACHA[1] else "¡RÁPIDO x%d!" % c)
		ev.emit("pop", {"x": m.x, "y": m.y + 34.0, "s": txt, "c": Color("#ff7ad9") if c >= C.RACHA[2] else (Color("#7fd8ff") if c >= C.RACHA[1] else Color("#7cf08c"))})
	ev.emit("salto", {"x": m.x, "y": m.y, "de": de, "chain": c})


func aterrizar(s: String) -> void:
	var fuerte: bool = absf(m.vx) > 300.0
	m.st = "cling"
	m.side = s
	m.hook = null
	m.vx = 0.0
	m.vy = 0.0
	m.x = C.lane(s)
	m.flip = 0.0
	run.land_t = run.t
	m.sx = 1.3
	m.sy = 0.76
	ev.emit("aterriza", {"x": m.x, "y": m.y, "s": s, "fuerte": fuerte})
	if w.thorn_at(s, m.y):
		golpe("espinas")


func golpe(causa: String) -> void:
	if m.inv > 0.0 or m.st == "dead" or run.won:
		return
	morir(causa)


func morir(causa: String) -> void:
	_ayuda_muerte()
	m.st = "dead"
	m.dtm = 0.0
	run.cause = causa
	run.muertes += 1
	m.dvx = (-1.0 if randf() < 0.5 else 1.0) * 120.0
	m.dvy = 420.0
	m.drot = 0.0
	ev.emit("muerte", {"x": m.x, "y": m.y, "causa": causa, "tramo": w.tramo_de(m.y)})


func alcance(h: Dictionary) -> float:
	return C.TAIL * 1.35 + 10.0 if h.l else C.TAIL


func agarrar() -> void:
	var best = null
	var bd := INF
	for h in w.hooks:
		if is_same(h, m.last_hook) and m.cd > 0.0:
			continue
		# en una cadena nunca se vuelve a la liana de abajo
		if m.last_hook != null and m.last_hook.l and h.l and not is_same(h, m.last_hook) and h.y < m.last_hook.y - 20.0 and run.t - m.solt_t < 1.5:
			continue
		var d := Vector2(h.x - m.x, h.y - m.y).length()
		if d < alcance(h) and d < bd:
			bd = d
			best = h
	if best == null:
		return
	m.st = "swing"
	m.hook = best
	m.L = maxf(50.0, bd)
	m.flip = 0.0
	ev.emit("agarra", {"x": best.x, "y": best.y})


func _apuntar(h: Dictionary) -> void:
	if h.sig != null:
		var t := 0.42
		var tx: float = h.sig.x
		var ty: float = h.sig.y - 40.0
		m.vx = (tx - m.x) / t
		m.vy = (ty - m.y + C.G / 2.0 * t * t) / t
		m.face = signf(m.vx) if m.vx != 0.0 else 1.0
		return
	var lado := signf(m.vx) if absf(m.vx) > 120.0 else (1.0 if m.x < C.W / 2.0 else -1.0)
	for dir in [lado, -lado]:
		var vx: float = dir * 380.0
		var dx: float = (C.CR if dir > 0 else C.CL) - m.x
		var t := maxf(0.12, dx / vx)
		var vy: float = (h.ty + 70.0 - m.y + C.G / 2.0 * t * t) / t
		if vy < 1250.0:
			m.vx = vx
			m.vy = maxf(vy, 300.0)
			m.face = dir
			return
	m.vx = lado * 380.0
	m.vy = 1250.0
	m.face = lado


func soltar() -> void:
	m.last_hook = m.hook
	m.hook = null
	m.st = "air"
	m.cd = 0.3
	m.solt_t = run.t
	if m.vy > 0.0:
		var sp := Vector2(m.vx, m.vy).length()
		if sp < 520.0:
			m.vx *= 520.0 / sp
			m.vy *= 520.0 / sp
	var dir := signf(m.vx) if absf(m.vx) > 120.0 else (1.0 if m.x < C.W / 2.0 else -1.0)
	m.vx = dir * maxf(absf(m.vx), 330.0)
	m.vy = maxf(m.vy, 0.0) + 400.0
	m.face = dir
	var lh: Dictionary = m.last_hook
	if lh.l and (lh.ty != null or lh.sig != null):
		_apuntar(lh)
	if Vector2(m.vx, m.vy).length() > 700.0 and m.vy > 300.0:
		m.flip = 0.42
		ev.emit("pop", {"x": m.x, "y": m.y + 34.0, "s": "¡VOLTERETA!", "c": Color("#a6f26e")})
	m.sx = 0.8
	m.sy = 1.25
	ev.emit("suelta", {"x": m.x, "y": m.y})


func boing(se: Dictionary) -> void:
	se.a = 0.35
	m.st = "air"
	m.vx = (1.0 if m.side == "L" else -1.0) * C.JX * 0.85
	m.vy = C.JUMP * C.JY * 1.45
	m.face = 1.0 if m.side == "L" else -1.0
	m.side = ""
	m.sx = 0.6
	m.sy = 1.5
	m.flip = 0.42
	inp.buf = 0.0
	ev.emit("boing", {"x": m.x, "y": m.y})
	ev.emit("pop", {"x": m.x, "y": m.y + 30.0, "s": "¡BOING!", "c": Color("#ff7ad9")})


func vel_gorila() -> float:
	return 125.0 + run.lvl * 3.0 + minf(20.0, run.t * 0.35)


# ---------- un paso de simulación ----------
func paso(dt: float) -> void:
	run.t += dt
	for se in w.setas:
		se.a = maxf(0.0, se.a - dt)
	if m.st == "dead":
		m.dtm += dt
		m.dvy -= C.G * 0.6 * dt
		m.x += m.dvx * dt
		m.y += m.dvy * dt
		m.drot += dt * 9.0
		if run.cause == "gorila":
			gor.y += (m.y - 70.0 - gor.y) * minf(1.0, dt * 5.0)
		return
	if run.won:
		m.y += 60.0 * dt
		return
	m.inv = maxf(0.0, m.inv - dt)
	m.cd = maxf(0.0, m.cd - dt)
	inp.buf = maxf(0.0, inp.buf - dt)
	m.flip = maxf(0.0, m.flip - dt)
	var kq := minf(1.0, dt * 12.0)
	m.sx += (1.0 - m.sx) * kq
	m.sy += (1.0 - m.sy) * kq

	if m.st == "cling":
		var g = w.seg_at(m.side, m.y)
		if g == null:
			m.st = "air"
			m.vx = 0.0
			m.vy = 0.0
		else:
			m.y = minf(m.y + C.CLIMB * dt, g.y1 - 8.0)
			var se = null
			for o in w.setas:
				if o.s == m.side and absf(o.y - m.y) < 16.0:
					se = o
					break
			if se != null:
				boing(se)
			elif inp.buf > 0.0:
				saltar()
			elif w.thorn_at(m.side, m.y):
				golpe("espinas")

	if m.st == "air" or m.st == "swing":
		var dt0 := dt
		dt *= C.AIRK if m.st == "air" else C.SWINGK
		m.vy = maxf(m.vy - C.G * dt, -1100.0)
		if m.st == "swing":
			var h: Dictionary = m.hook
			var rx: float = m.x - h.x
			var ry: float = m.y - h.y
			var d := maxf(Vector2(rx, ry).length(), 0.001)
			var tx := -ry / d
			var ty := rx / d
			var vt: float = m.vx * tx + m.vy * ty
			var sg := 1.0 if vt >= 0.0 else -1.0
			if Vector2(m.vx, m.vy).length() < 640.0:
				m.vx += tx * sg * 260.0 * dt
				m.vy += ty * sg * 260.0 * dt
		m.x += m.vx * dt
		m.y += m.vy * dt
		if m.st == "swing":
			var h: Dictionary = m.hook
			var rx: float = m.x - h.x
			var ry: float = m.y - h.y
			var d := Vector2(rx, ry).length()
			if d > m.L:
				var nx := rx / d
				var ny := ry / d
				m.x = h.x + nx * m.L
				m.y = h.y + ny * m.L
				var rad: float = m.vx * nx + m.vy * ny
				if rad > 0.0:
					m.vx -= rad * nx
					m.vy -= rad * ny
			if absf(m.vx) > 20.0:
				m.face = 1.0 if m.vx > 0.0 else -1.0
			if not inp.down:
				soltar()
		if m.x <= C.CL:
			m.x = C.CL
			if w.seg_at("L", m.y) != null:
				aterrizar("L")
			elif m.vx < 0.0:
				m.vx = -m.vx * 0.3
		elif m.x >= C.CR:
			m.x = C.CR
			if w.seg_at("R", m.y) != null:
				aterrizar("R")
			elif m.vx > 0.0:
				m.vx = -m.vx * 0.3
		if m.st == "air" and inp.down:
			agarrar()
		dt = dt0
	if m.st == "dead":
		return
	run.max = maxf(run.max, m.y)
	_ayuda_paso()

	# monedas y racha
	run.combo_t -= dt
	if run.combo_t <= 0.0:
		run.combo = 0
	for i in w.coins.size():
		var c: Dictionary = w.coins[i]
		if c.got or absf(c.y - m.y) > 40.0:
			continue
		if Vector2(m.x - c.x, m.y - c.y).length() < C.R + 12.0:
			c.got = true
			run.coins += 1
			run.combo += 1
			run.combo_t = C.COMBO_VENTANA
			ev.emit("moneda", {"i": i, "x": c.x, "y": c.y, "combo": run.combo})

	# avispas (con la ayuda automática van más despacio)
	var dte: float = dt * asist.f
	for a in w.wasps:
		if a.pausa > 0.0:
			a.pausa -= dte
		else:
			a.x += a.sp * dte
		if a.x < a.x0:
			a.x = a.x0
			a.sp = absf(a.sp)
			a.pausa = 1.1
		if a.x > a.x1:
			a.x = a.x1
			a.sp = -absf(a.sp)
			a.pausa = 1.1
		a.tt += dte
		a.cy = a.y + sin(a.tt * 3.0 + a.ph) * 10.0
		var d := Vector2(a.x - m.x, a.cy - m.y).length()
		if d < C.R + 8.0:
			golpe("avispa")
			if m.st == "dead":
				return
		elif d < C.R + 34.0 and not a.nm:
			a.nm = true
			ev.emit("pop", {"x": m.x, "y": m.y + 30.0, "s": "¡UF!", "c": Color.WHITE})
		elif d > 70.0:
			a.nm = false

	# Gruñón sube; si te alejas mucho pega un acelerón
	var dist0: float = m.y - gor.y
	gor.y += vel_gorila() * asist.f * (0.78 if dist0 < 140.0 else 1.0) * dt
	var lim: float = m.y - C.GAP
	if gor.y < lim:
		gor.y += (lim - gor.y) * minf(1.0, dt * 1.6)
	var dist: float = m.y - gor.y
	if dist < 150.0 and not gor.near:
		gor.near = true
		gor.roar = 0.8
		ev.emit("ruge", {})
	if dist > 240.0:
		gor.near = false
	gor.roar = maxf(0.0, gor.roar - dt)
	if dist < 85.0:
		run.danger = true
	if run.danger and dist > 180.0:
		run.danger = false
		run.coins += 3
		ev.emit("pop", {"x": m.x, "y": m.y + 40.0, "s": "¡POR LOS PELOS! +3", "c": Color("#7cf08c")})
		ev.emit("porlospelos", {})
	if m.y - C.R < gor.y + 6.0:
		morir("gorila")
		return

	# banderas y meta
	for k in w.cps.size():
		var c: Dictionary = w.cps[k]
		if not c.got and m.y >= c.y and m.st == "cling":
			c.got = true
			cp = _foto()
			ev.emit("bandera", {"i": k, "y": c.y, "s": m.side})
	if m.y >= w.finish:
		run.won = true
		ev.emit("gana", {})


func estrellas() -> int:
	var n := 1
	if w.total > 0 and float(run.coins) / float(w.total) >= 0.7:
		n += 1
	if run.muertes == 0:
		n += 1
	return n
