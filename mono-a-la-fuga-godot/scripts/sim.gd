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
var mej := {}                 # mejoras compradas en la tienda (id -> nivel)
var gap := C.GAP              # distancia máxima del perseguidor (mejora "ventaja")
var cola_alc := C.TAIL        # alcance de la cola (mejora "cola larga")
var iman := 0.0               # radio del imán de monedas


func empezar(nivel: int, semilla := -1) -> void:
	if nivel == C.INF:
		w = Mundo.infinito(semilla if semilla >= 0 else int(Time.get_unix_time_from_system() * 1000.0) & 0x7fffffff)
	else:
		w = Mundo.nuevo(nivel)
	gap = C.GAP + 35.0 * mej.get("ventaja", 0)
	cola_alc = C.TAIL + 14.0 * mej.get("cola", 0)
	iman = 40.0 + 26.0 * mej.get("iman", 0) if mej.get("iman", 0) > 0 else 0.0
	m = {"x": C.CL, "y": 0.0, "vx": 0.0, "vy": 0.0, "st": "cling", "side": "L", "hook": null, "L": 0.0,
		"cd": 0.0, "inv": 0.0, "last_hook": null, "solt_t": -9.0, "face": 1.0, "sx": 1.0, "sy": 1.0, "flip": 0.0,
		"dtm": 0.0, "dvx": 0.0, "dvy": 0.0, "drot": 0.0, "flor": null, "fcd": 0.0, "last_flor": null,
		"burbuja": mej.get("burbuja", 0) > 0, "casco": int(mej.get("casco", 0))}
	gor = {"y": -gap, "roar": 0.0, "near": false, "hp": 0, "hpmax": 0, "stun": 0.0, "kb": 0.0, "lanza": 0.0}
	run = {"lvl": nivel, "coins": 0, "t": 0.0, "max": 0.0, "cause": "", "combo": 0, "combo_t": 0.0,
		"chain": 0, "land_t": -9.0, "won": false, "muertes": 0, "danger": false,
		"jefe": C.es_jefe(nivel), "atk": 2.5, "ko": 0.0, "dragon": C.es_jefe(nivel) and C.JEFES[nivel].get("dragon", false),
		"inf": nivel == C.INF, "zona": 0, "metros_sig": 100, "pod": 1.0}
	if run.jefe:
		gor.hp = C.JEFES[nivel].hp
		gor.hpmax = gor.hp
	if run.dragon:
		# Ascuas vuela por encima; tus amigos (abajo) te ayudan cada cierto tiempo
		run.dr = {"x": C.W / 2.0, "y": 420.0, "ph": 0.0, "carga": 0.0, "tipo": "", "apunta": C.W / 2.0, "enc": 1.0, "golpe": 0.0}
		run.ali = {"g": 3.5, "j": 7.0, "b": 0.5}
		gor.y = -700.0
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
	mm.flor = null
	mm.last_flor = null
	return {"m": mm, "gor": gor.duplicate(), "run": run.duplicate(), "coins": c, "wasps": w.wasps.duplicate(true),
		"cps": w.cps.map(func(x): return x.got), "snakes": w.snakes.duplicate(true), "spiders": w.spiders.duplicate(true),
		"birds": w.birds.duplicate(true), "zones": w.zones.duplicate(true), "hunters": w.hunters.duplicate(true),
		"flores": w.flores.map(func(f): return [f.ph, f.a, f.sq])}


func desde_bandera() -> void:
	if cp == null:
		# contra un jefe se sigue con los golpes ya dados: no hay que repetir todo el combate
		var muertes: int = run.muertes
		var hp: int = gor.hp
		empezar(run.lvl)
		run.muertes = muertes
		if run.jefe:
			gor.hp = hp
		return
	m = cp.m.duplicate()
	gor = cp.gor.duplicate()
	var muertes: int = run.muertes
	run = cp.run.duplicate()
	run.muertes = muertes
	for i in w.coins.size():
		w.coins[i].got = cp.coins[i]
	# se restaura dentro de los mismos diccionarios: la vista 3D sigue dibujándolos
	for k in ["wasps", "snakes", "spiders", "birds", "zones", "hunters"]:
		var A: Array = w.get(k)
		var B: Array = cp[k]
		for i in mini(A.size(), B.size()):
			A[i].merge((B[i] as Dictionary).duplicate(true), true)
	w.darts.clear()
	for i in w.flores.size():
		w.flores[i].ph = cp.flores[i][0]
		w.flores[i].a = cp.flores[i][1]
		w.flores[i].sq = 0.0
	w.warn.clear()
	w.nuts.clear()
	for i in w.cps.size():
		w.cps[i].got = cp.cps[i]
	m.inv = 1.6
	m.st = "cling"
	gor.y = m.y - gap - 80.0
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
	if run.get("inf", false):
		return -1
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
	# las plumas de Doña Pluma aguantan un golpe
	if m.get("burbuja", false):
		m.burbuja = false
		m.inv = 1.0
		ev.emit("plop", {"x": m.x, "y": m.y})
		return
	# el casco de coco de la tienda
	if m.get("casco", 0) > 0:
		m.casco -= 1
		m.inv = 1.0
		ev.emit("casco", {"x": m.x, "y": m.y, "quedan": m.casco})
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
	return cola_alc * 1.35 + 10.0 if h.l else cola_alc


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


# ---------- flor cañón ----------
func tragar(f: Dictionary) -> void:
	m.st = "flor"
	m.flor = f
	m.vx = 0.0
	m.vy = 0.0
	m.flip = 0.0
	m.hook = null
	m.fcd = 0.22
	inp.buf = 0.0
	inp.down = false
	# la flecha arranca un poco antes del verde y va hacia él: nunca hay que esperar una vuelta entera
	f.sq = 0.35
	f.ph = asin(-0.5 / C.AFLOR) if Mundo.ang_flor(f) > 0.0 else PI - asin(0.5 / C.AFLOR)
	ev.emit("traga", {"x": f.x, "y": f.y})


func disparar_flor(f: Dictionary) -> void:
	var err := absf(f.a - Mundo.ang_flor(f))
	m.last_flor = f
	m.flor = null
	m.st = "air"
	inp.buf = 0.0
	f.sq = 0.4
	if err < C.TOLFLOR:
		var v := Mundo.tiro_flor(f)
		m.vx = v.x
		m.vy = v.y
		m.face = signf(v.x) if v.x != 0.0 else 1.0
		m.flip = 0.42
		m.sx = 0.6
		m.sy = 1.5
		var perfecto := err < 0.1
		if perfecto:
			run.coins += 2
		ev.emit("dispara", {"x": f.x, "y": f.y, "perfecto": perfecto})
		ev.emit("pop", {"x": m.x, "y": m.y + 40.0, "s": "¡PERFECTO! +2" if perfecto else "¡FIUUU!", "c": Color("#ff7ad9") if perfecto else Color("#a6f26e")})
	else:
		# fallo amable: la flor escupe flojito y te vuelve a tragar
		m.vx = 0.0
		m.vy = 430.0
		ev.emit("escupe", {"x": f.x, "y": f.y})
		ev.emit("pop", {"x": m.x, "y": m.y + 40.0, "s": "¡PUAJ! espera el verde", "c": Color.WHITE})


static func vaiven(ph: float) -> float:
	var u := fposmod(ph / TAU, 1.0)
	var sm := func(t: float) -> float: return t * t * (3.0 - 2.0 * t)
	if u < 0.35:
		return 1.0
	if u < 0.5:
		return 1.0 - 2.0 * sm.call((u - 0.35) / 0.15)
	if u < 0.85:
		return -1.0
	return -1.0 + 2.0 * sm.call((u - 0.85) / 0.15)


func vel_gorila() -> float:
	var lv: int = C.JEFES[run.lvl].lvl if run.jefe else run.lvl
	if run.inf:
		lv = int(minf(21.0, 1.0 + maxf(0.0, m.y) / 3000.0))
	return 125.0 + lv * 3.0 + minf(20.0, run.t * 0.35)


## Modo infinito: todo va un poco más rápido cuanto más alto (hasta +30 % a los 480 m)
func vel_inf() -> float:
	return 1.0 + minf(maxf(0.0, m.y) / 80000.0, 0.3)


## Altura en metros de verdad del mundo 3D (1 px = 0,02 m)
func metros() -> int:
	return int(maxf(0.0, run.max) * C.K)


func _infinito(dt: float) -> void:
	w.extender(m.y)
	run.pod -= dt
	if run.pod <= 0.0:
		run.pod = 1.0
		w.podar(minf(gor.y, m.y) - 900.0)
	var z := C.zona_inf(m.y)
	if z != run.zona and m.st == "cling":
		run.zona = z
		ev.emit("zona", {"i": z, "bicho": C.MUNDOS[z].bicho})
	if metros() >= run.metros_sig:
		ev.emit("metros", {"m": run.metros_sig})
		run.metros_sig += 100


# ---------- un paso de simulación ----------
func paso(dt: float) -> void:
	if run.inf:
		dt *= vel_inf()
		if m.st != "dead":
			_infinito(dt)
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

	if m.st == "flor":
		var f: Dictionary = m.flor
		m.fcd = maxf(0.0, m.fcd - dt)
		m.x += (f.x - m.x) * minf(1.0, dt * 18.0)
		m.y += (f.y - m.y) * minf(1.0, dt * 18.0)
		# en la zona verde la flecha va más despacio: ~0,8 s para tocar
		var verde := absf(f.a - Mundo.ang_flor(f)) < C.TOLFLOR
		f.ph += dt * f.w * (0.4 if verde else 1.0)
		f.a = C.AFLOR * sin(f.ph)
		if inp.buf > 0.0 and m.fcd <= 0.0:
			disparar_flor(f)
	for f in w.flores:
		f.sq = maxf(0.0, f.sq - dt)
		if not is_same(f, m.flor):
			f.ph += dt * f.w * 0.5
			f.a = C.AFLOR * sin(f.ph)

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
		if m.st == "air":
			for f in w.flores:
				# la flor aspira al mono que pasa por encima de su boca (si acaba de salir de ella, solo al caer)
				if absf(m.x - f.x) < 50.0 and m.y > f.y - 300.0 and m.y < f.y + 90.0 and (not is_same(f, m.last_flor) or m.vy < 0.0):
					tragar(f)
					break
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
		if c.got or absf(c.y - m.y) > 40.0 + iman:
			continue
		var dc := Vector2(m.x - c.x, m.y - c.y)
		# imán: las monedas cercanas vuelan hacia Tico
		if iman > 0.0 and dc.length() < iman:
			var k := minf(1.0, dt * 9.0)
			c.x += dc.x * k
			c.y += dc.y * k
			c.iman = true
			dc = Vector2(m.x - c.x, m.y - c.y)
		if dc.length() < C.R + 12.0:
			c.got = true
			run.coins += 1
			# bolsa grande: de vez en cuando una vale doble
			var bl: int = mej.get("bolsa", 0)
			if bl > 0:
				run.n_mon = run.get("n_mon", 0) + 1
				if run.n_mon % C.BOLSA[bl] == 0:
					run.coins += 1
					ev.emit("pop", {"x": c.x, "y": c.y + 20.0, "s": "¡DOBLE!", "c": Color("#ffd23f")})
			run.combo += 1
			run.combo_t = C.COMBO_VENTANA
			ev.emit("moneda", {"i": i, "x": c.x, "y": c.y, "combo": run.combo})

	# avispas (con la ayuda automática van más despacio)
	var dte: float = dt * asist.f
	for a in w.wasps:
		var bat: bool = a.get("k", "") == "bat"
		if bat:
			# murciélago: vuela en ocho
			a.ph += dte * a.sp
			a.x = (a.x0 + a.x1) / 2.0 + sin(a.ph) * (a.x1 - a.x0) / 2.0
			a.cy = a.y + sin(a.ph * 2.0) * 30.0
		else:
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
		if d < C.R + (3.0 if bat else 8.0):
			golpe("murcielago" if bat else "avispa")
			if m.st == "dead":
				return
		elif d < C.R + 34.0 and not a.nm:
			a.nm = true
			ev.emit("pop", {"x": m.x, "y": m.y + 30.0, "s": "¡UF!", "c": Color.WHITE})
		elif d > 70.0:
			a.nm = false

	if _bichos(dte):
		return
	if run.jefe:
		if _jefe(dt):
			return
		if run.ko > 0.0:
			return
		if run.dragon:
			# contra el dragón no te persigue nadie: abajo están tus amigos
			gor.y = m.y - 700.0
			gor.near = false

	# Gruñón sube; si te alejas mucho pega un acelerón
	var dist0: float = m.y - gor.y
	gor.y += vel_gorila() * asist.f * (0.78 if dist0 < 140.0 else 1.0) * (0.7 if m.st == "flor" else 1.0) * dt
	var lim: float = m.y - gap
	if gor.y < lim and gor.stun <= 0.0:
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


## Serpientes, cocos, arañas y tucanes. Devuelve true si Tico ha caído.
func _bichos(dte: float) -> bool:
	# serpientes que bajan por el tronco: al despertar se sacuden y sisean antes de bajar
	for sn in w.snakes:
		if not sn.on and m.y > sn.y - 520.0:
			sn.on = true
			sn.prep = C.AVISO_SERPIENTE
			ev.emit("sisea", {"y": sn.y, "s": sn.s})
		if sn.prep > 0.0:
			sn.prep -= dte
		elif sn.on:
			sn.y -= sn.sp * dte * sn.baja
			if sn.y < sn.top - 190.0:
				sn.baja = -1.0
			elif sn.y > sn.top:
				sn.baja = 1.0
		sn.t += dte
		if absf(m.x - C.lane(sn.s)) < 18.0 and absf(m.y - sn.y) < C.R + 14.0:
			golpe("serpiente")
			if m.st == "dead":
				return true
		elif absf(m.x - C.lane(sn.s)) < 22.0 and absf(m.y - sn.y) < C.R + 60.0 and not sn.nm and m.st != "cling":
			sn.nm = true
			ev.emit("pop", {"x": m.x, "y": m.y + 30.0, "s": "¡UF!", "c": Color.WHITE})
	# lluvia de cocos: avisan en tu árbol y caen
	var en_zona := false
	for z in w.zones:
		if m.y < z.y0 or m.y > z.y1:
			continue
		en_zona = true
		# al final de la lluvia ya no se avisa: no caen cocos sobre el tramo siguiente
		if m.y > z.y1 - 120.0:
			continue
		z.t -= dte
		if z.t <= 0.0:
			z.t = z.per
			var s: String
			if m.st == "cling":
				s = m.side if w.r() < 0.7 else C.otro(m.side)
			else:
				s = "L" if w.r() < 0.5 else "R"
			var k := {"x": C.lane(s) + (w.r() - 0.5) * 10.0, "t": C.AVISO_COCOS}
			w.warn.append(k)
			ev.emit("aviso_coco", {"x": k.x})
	if not en_zona:
		w.warn.clear()
	for i in range(w.warn.size() - 1, -1, -1):
		var k: Dictionary = w.warn[i]
		k.t -= dte
		if k.t <= 0.0:
			w.nuts.append({"x": k.x, "y": m.y + 450.0, "vy": -220.0, "rot": 0.0})
			w.warn.remove_at(i)
			ev.emit("coco_cae", {})
	for i in range(w.nuts.size() - 1, -1, -1):
		var n: Dictionary = w.nuts[i]
		n.vy -= C.G * 0.45 * dte
		n.y += n.vy * dte
		n.rot += dte * 8.0
		if Vector2(n.x - m.x, n.y - m.y).length() < C.R + 10.0:
			w.nuts.remove_at(i)
			golpe("coco")
			if m.st == "dead":
				return true
			continue
		if n.y < gor.y - 300.0:
			w.nuts.remove_at(i)
	# arañas: se paran arriba y abajo; solo cruzan el paso un momento
	for a in w.spiders:
		a.ph += dte * a.sp
		a.y = a.y0 + a.amp * vaiven(a.ph)
		var d := Vector2(a.x - m.x, a.y - m.y).length()
		if d < C.R + 9.0:
			golpe("arana")
			if m.st == "dead":
				return true
		elif d < C.R + 32.0 and not a.nm:
			a.nm = true
			ev.emit("pop", {"x": m.x, "y": m.y + 30.0, "s": "¡UF!", "c": Color.WHITE})
		elif d > 70.0:
			a.nm = false
	# tucanes: flecha roja de aviso y cruzan toda la selva
	for b in w.birds:
		if b.st == 0 and m.y > b.y - 300.0:
			b.st = 1
			b.t = C.AVISO_TUCANES
			ev.emit("aviso_tucan", {"y": b.y, "dir": b.dir})
		elif b.st == 1:
			b.t -= dte
			if b.t <= 0.0:
				b.st = 2
				b.x = -40.0 if b.dir > 0.0 else C.W + 40.0
				ev.emit("tucan", {})
		elif b.st == 2:
			b.x += b.dir * b.sp * dte
			if b.x < -80.0 or b.x > C.W + 80.0:
				b.st = 3
				continue
			var d := Vector2(b.x - m.x, b.y - m.y).length()
			if d < C.R + 14.0:
				golpe("tucan")
				if m.st == "dead":
					return true
			elif d < C.R + 40.0 and not b.nm:
				b.nm = true
				ev.emit("pop", {"x": m.x, "y": m.y + 30.0, "s": "¡POR POCO!", "c": Color.WHITE})
	return _cazadores(dte)


## Cazadores: salen del arbusto, apuntan con el láser (que sigue a Tico), lo fijan parpadeando
## y disparan un tapón de corcho en línea recta. Saltar contra el cazador lo echa del puesto.
## Estados: 0 escondido, 1 sale, 2 apunta, 3 fijado, 5 se esconde, 6 cae, 7 ya se fue.
func _cazadores(dte: float) -> bool:
	for i in range(w.hunters.size() - 1, -1, -1):
		var h: Dictionary = w.hunters[i]
		h.t -= dte
		h.retro = maxf(0.0, h.retro - dte)
		if h.st > 0 and h.st < 5 and m.st != "cling" and Vector2(m.x - h.x, m.y - (h.y + 22.0)).length() < C.R + 20.0:
			h.st = 6
			h.t = 1.2
			h.vy = 300.0
			h.vx = (-1.0 if h.s == "L" else 1.0) * 120.0
			run.coins += 3
			ev.emit("fuera", {"x": h.x, "y": h.y + 20.0})
			continue
		match h.st:
			0:
				if m.y > h.y - 560.0 and m.y < h.y + 40.0:
					h.st = 1
					h.t = 0.3
					ev.emit("cazador", {"x": h.x, "y": h.y})
			1:
				if h.t <= 0.0:
					h.st = 2
					h.t = 0.75 - h.rapido
			2:
				h.ax = m.x
				h.ay = m.y
				if h.t <= 0.0:
					h.st = 3
					h.t = C.CAZADOR_FIJADO - h.rapido * 0.3
					ev.emit("fijado", {"x": h.x, "y": h.y})
			3:
				if h.t <= 0.0:
					var dir := Vector2(h.ax - h.x, h.ay - (h.y + 30.0)).normalized()
					var p := Vector2(h.x, h.y + 30.0) + dir * 26.0
					w.darts.append({"x": p.x, "y": p.y, "vx": dir.x * C.TAPON_V, "vy": dir.y * C.TAPON_V, "rot": atan2(dir.y, dir.x), "nm": false})
					ev.emit("tapon", {"x": p.x, "y": p.y})
					h.tiros -= 1
					h.retro = 0.25
					h.st = 2 if h.tiros > 0 else 5
					h.t = (0.6 - h.rapido) if h.tiros > 0 else 1.0
			5:
				if h.t <= 0.0:
					h.st = 7
			6:
				h.vy -= C.G * dte
				h.x += h.vx * dte
				h.y += h.vy * dte
				if h.t <= 0.0:
					h.st = 8
		# si Tico ya pasó de largo, se rinde
		if (h.st == 2 or h.st == 3) and m.y > h.y + 330.0:
			h.st = 5
			h.t = 0.4
	for i in range(w.darts.size() - 1, -1, -1):
		var d: Dictionary = w.darts[i]
		d.x += d.vx * dte
		d.y += d.vy * dte
		if d.x < -40.0 or d.x > C.W + 40.0 or absf(d.y - m.y) > 900.0:
			w.darts.remove_at(i)
			continue
		var dd := Vector2(d.x - m.x, d.y - m.y).length()
		if dd < C.R + 6.0:
			w.darts.remove_at(i)
			golpe("cazador")
			if m.st == "dead":
				return true
		elif dd < C.R + 34.0 and not d.nm:
			d.nm = true
			ev.emit("pop", {"x": m.x, "y": m.y + 30.0, "s": "¡POR POCO!", "c": Color.WHITE})
	return false


# ================= jefes =================
func fase_jefe() -> int:
	if not run.get("jefe", false):
		return 0
	return clampi(gor.hpmax - gor.hp, 0, C.JEFES[run.lvl].fases.size() - 1)


## ¿Puede Tico esquivar una roca en su carril? El otro árbol tiene que estar libre.
func _esquivable(s: String, mas := 0.0) -> bool:
	var otro := C.otro(s)
	for dy in [120.0, 170.0, 220.0, 270.0, 320.0 + mas]:
		if w.seg_at(otro, m.y + dy) == null or w.thorn_at(otro, m.y + dy):
			return false
	return true


## Cocos bomba, rocas y K.O. Devuelve true si Tico ha caído.
func _jefe(dt: float) -> bool:
	var J: Dictionary = C.JEFES[run.lvl]
	if run.dragon:
		return _dragon(dt)
	gor.stun = maxf(0.0, gor.stun - dt)
	gor.lanza = maxf(0.0, gor.lanza - dt)
	if gor.kb > 0.0:
		var k := minf(gor.kb, 1100.0 * dt)
		gor.y -= k
		gor.kb -= k
	# K.O.: el jefe cae y ganas
	if run.ko > 0.0:
		run.ko -= dt
		gor.y -= 240.0 * dt
		m.inv = 1.0
		if run.ko <= 0.0:
			run.won = true
			ev.emit("gana", {})
		return false
	# cocos bomba: Tico los coge al pasar y los lanza solo
	for b in w.bombas:
		if b.got or absf(b.y - m.y) > 60.0:
			continue
		if Vector2(b.x - m.x, b.y - m.y).length() < C.R + 18.0:
			b.got = true
			w.tiros.append({"x0": m.x, "y0": m.y, "x": m.x, "y": m.y, "t": 0.0})
			m.sx = 1.3
			m.sy = 0.75
			ev.emit("toma", {"x": m.x, "y": m.y})
	for i in range(w.tiros.size() - 1, -1, -1):
		var tr: Dictionary = w.tiros[i]
		tr.t += dt / 0.5
		var k := minf(1.0, tr.t)
		var tx := C.W / 2.0
		var ty: float = gor.y - 85.0
		tr.x = tr.x0 + (tx - tr.x0) * k
		tr.y = tr.y0 + (ty - tr.y0) * k + sin(k * PI) * 140.0
		if tr.t >= 1.0:
			w.tiros.remove_at(i)
			if gor.hp <= 0:
				continue
			gor.hp -= 1
			gor.stun = 1.8
			gor.kb = 260.0
			gor.roar = 1.0
			w.avisos_r.clear()
			ev.emit("bonk", {"x": tx, "y": ty, "hp": gor.hp})
			if gor.hp <= 0:
				run.ko = 2.2
				w.rocas.clear()
				ev.emit("ko", {"x": tx, "y": ty})
				return false
			run.atk = maxf(run.atk, 1.2)
	# ataque: con el aviso rojo, una roca sube por un carril
	if gor.stun <= 0.0 and m.st != "dead":
		run.atk -= dt
		if run.atk <= 0.0:
			var F: Dictionary = J.fases[fase_jefe()]
			var s1 := ""
			if m.st == "cling":
				s1 = m.side if _esquivable(m.side) else ""
			if s1 == "":
				run.atk = 0.4
			else:
				run.atk = F.per
				w.avisos_r.append({"x": C.lane(s1), "t": C.AVISO_ROCA, "t0": C.AVISO_ROCA})
				# la segunda roca va al otro árbol: solo si al volver al primero no hay pinchos
				if F.doble and _esquivable(C.otro(s1), 250.0):
					var t2 := C.AVISO_ROCA + 1.0
					w.avisos_r.append({"x": C.lane(C.otro(s1)), "t": t2, "t0": t2})
				# por el medio: sale después de que Tico haya cruzado (si salta a tiempo)
				if F.get("centro", false):
					var t3 := C.AVISO_ROCA + 0.5
					w.avisos_r.append({"x": C.W / 2.0, "t": t3, "t0": t3})
				gor.roar = 0.5
				gor.lanza = 0.6
				ev.emit("aviso_roca", {})
	for i in range(w.avisos_r.size() - 1, -1, -1):
		var a: Dictionary = w.avisos_r[i]
		a.t -= dt
		if a.t <= 0.0:
			w.avisos_r.remove_at(i)
			w.rocas.append({"x": a.x, "y": gor.y + 20.0, "vy": C.ROCA_VY, "rot": 0.0})
			gor.lanza = 0.35
			ev.emit("roca", {"x": a.x, "y": gor.y + 20.0})
	for i in range(w.rocas.size() - 1, -1, -1):
		var r: Dictionary = w.rocas[i]
		r.y += r.vy * dt
		r.rot += dt * 10.0
		if r.y > m.y + 900.0:
			w.rocas.remove_at(i)
			continue
		if absf(r.x - m.x) < 22.0 and absf(r.y - m.y) < 26.0:
			golpe("roca")
			if m.st == "dead":
				return true
	return false


# ================= dragón final =================
## Ascuas vuela por encima de Tico: llamaradas por un carril (con franja naranja) y bolas de fuego.
## Los amigos ayudan: Gruñón da cocos bomba, Manchas espanta el fuego y Doña Pluma da plumas
## protectoras (aguantan un golpe). Devuelve true si Tico ha caído.
func _dragon(dt: float) -> bool:
	var d: Dictionary = run.dr
	d.ph += dt
	d.golpe = maxf(0.0, d.golpe - dt)
	gor.stun = maxf(0.0, gor.stun - dt)
	var ty: float = m.y + 360.0 - sin(d.ph * 2.0) * 12.0
	d.y += (ty - d.y) * minf(1.0, dt * 3.0)
	var tx: float = C.W / 2.0
	if run.ko <= 0.0:
		tx = d.apunta if d.carga > 0.0 else C.W / 2.0 + sin(d.ph * 0.9) * 70.0
	d.x += (tx - d.x) * minf(1.0, dt * 2.5)
	if run.ko > 0.0:
		run.ko -= dt
		m.inv = 1.0
		d.enc = maxf(0.3, d.enc - dt * 0.45)
		if run.ko <= 0.0:
			run.won = true
			ev.emit("gana", {})
		return false
	# cocos bomba
	for b in w.bombas:
		if b.got or absf(b.y - m.y) > 60.0:
			continue
		if Vector2(b.x - m.x, b.y - m.y).length() < C.R + 18.0:
			b.got = true
			w.tiros.append({"x0": m.x, "y0": m.y, "x": m.x, "y": m.y, "t": 0.0})
			ev.emit("toma", {"x": m.x, "y": m.y})
	for i in range(w.tiros.size() - 1, -1, -1):
		var tr: Dictionary = w.tiros[i]
		tr.t += dt / 0.45
		var k := minf(1.0, tr.t)
		tr.x = tr.x0 + (d.x - tr.x0) * k
		tr.y = tr.y0 + (d.y - tr.y0) * k + sin(k * PI) * 60.0
		if tr.t >= 1.0:
			w.tiros.remove_at(i)
			if gor.hp <= 0:
				continue
			gor.hp -= 1
			gor.stun = 1.3
			d.golpe = 0.5
			d.carga = 0.0
			w.avisos_f.clear()
			ev.emit("bonk", {"x": d.x, "y": d.y, "hp": gor.hp})
			if gor.hp <= 0:
				run.ko = 2.6
				w.bolas_f.clear()
				w.fuegos.clear()
				ev.emit("ko", {"x": d.x, "y": d.y})
				return false
	# ayudas de los amigos
	var A: Dictionary = run.ali
	A.g -= dt
	A.j -= dt
	A.b -= dt
	if A.g <= 0.0:
		A.g = 6.5
		var bx := C.W / 2.0 + (w.r() - 0.5) * 120.0
		var by: float = m.y + 230.0
		w.bombas.append({"x": bx, "y": by, "got": false})
		ev.emit("ayuda", {"quien": "Gruñón", "txt": "¡Toma, Tico!", "x": bx, "y": by})
	if A.j <= 0.0 and (w.bolas_f.size() > 0 or w.avisos_f.size() > 0):
		A.j = 8.0
		w.bolas_f.clear()
		if w.avisos_f.size() > 0:
			w.avisos_f.clear()
			d.carga = 0.0
		ev.emit("ayuda", {"quien": "Manchas", "txt": "¡GRRAU! ¡Fuera fuego!", "x": m.x, "y": m.y})
	if A.b <= 0.0:
		A.b = 11.0
		if not m.burbuja:
			m.burbuja = true
			ev.emit("ayuda", {"quien": "Doña Pluma", "txt": "¡Plumas protectoras!", "x": m.x, "y": m.y})
	# ataques: llamarada por un carril o tres bolas de fuego
	if gor.stun <= 0.0:
		run.atk -= dt
		if run.atk <= 0.0:
			run.atk = C.JEFES[run.lvl].per
			if w.r() < 0.55:
				var x1 := -1.0
				if m.st == "cling":
					if _esquivable(m.side):
						x1 = C.lane(m.side)
				else:
					x1 = [C.CL, C.W / 2.0, C.CR][int(w.r() * 3.0) % 3]
				if x1 < 0.0:
					run.atk = 0.4
				else:
					w.avisos_f.append({"x": x1, "t": C.AVISO_LLAMA, "t0": C.AVISO_LLAMA})
					d.apunta = x1
					d.carga = C.AVISO_LLAMA
					d.tipo = "llama"
					ev.emit("carga", {"tipo": "llama"})
			else:
				d.carga = 0.55
				d.tipo = "bolas"
				d.apunta = d.x
				ev.emit("carga", {"tipo": "bolas"})
	if d.carga > 0.0:
		d.carga -= dt
		if d.carga <= 0.0 and d.tipo == "bolas":
			for k in [-1, 0, 1]:
				var v := Vector2(m.x + k * 70.0 - d.x, m.y - d.y).normalized() * 330.0
				w.bolas_f.append({"x": d.x, "y": d.y - 20.0, "vx": v.x, "vy": v.y, "nm": false})
			ev.emit("bolas", {"x": d.x, "y": d.y})
	for i in range(w.avisos_f.size() - 1, -1, -1):
		var a: Dictionary = w.avisos_f[i]
		a.t -= dt
		if a.t <= 0.0:
			w.avisos_f.remove_at(i)
			w.fuegos.append({"x": a.x, "t": C.LLAMA_T})
			ev.emit("llama", {"x": a.x})
	for i in range(w.fuegos.size() - 1, -1, -1):
		var f: Dictionary = w.fuegos[i]
		f.t -= dt
		if f.t <= 0.0:
			w.fuegos.remove_at(i)
			continue
		if absf(m.x - f.x) < 26.0 and m.y < d.y:
			golpe("fuego")
			if m.st == "dead":
				return true
	for i in range(w.bolas_f.size() - 1, -1, -1):
		var b: Dictionary = w.bolas_f[i]
		b.vy -= 260.0 * dt
		b.x += b.vx * dt
		b.y += b.vy * dt
		if b.x < -40.0 or b.x > C.W + 40.0 or b.y < m.y - 700.0:
			w.bolas_f.remove_at(i)
			continue
		var dd := Vector2(b.x - m.x, b.y - m.y).length()
		if dd < C.R + 11.0:
			w.bolas_f.remove_at(i)
			golpe("fuego")
			if m.st == "dead":
				return true
		elif dd < C.R + 36.0 and not b.nm:
			b.nm = true
			ev.emit("pop", {"x": m.x, "y": m.y + 30.0, "s": "¡POR POCO!", "c": Color.WHITE})
	return false
