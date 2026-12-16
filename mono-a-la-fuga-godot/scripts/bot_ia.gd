class_name BotIA
extends RefCounted
## Jugador automático sencillo: sirve para las pruebas y para el modo demostración.
## Juega como un niño atento: espera a los bichos, cambia de árbol ante el peligro
## y en la flor toca cuando la flecha está verde.

var s: Sim
var swing_t := 0.0
var flor_t := 0.0


func _init(sim: Sim) -> void:
	s = sim


## ¿Chocaría con algún bicho si salto ahora? Simula el salto y dónde estará cada bicho.
func _cruce_ocupado() -> bool:
	var m := s.m
	var w := s.w
	var dir := 1.0 if m.side == "L" else -1.0
	# jefe: roca por el medio a punto de salir o subiendo
	for a in w.avisos_r:
		if absf(a.x - C.W / 2.0) < 5.0 and a.t < 0.7:
			return true
	for r in w.rocas:
		if absf(r.x - C.W / 2.0) < 5.0 and r.y < m.y + 300.0 and r.y > m.y - 500.0:
			return true
	for a in w.avisos_f:
		if absf(a.x - C.W / 2.0) < 5.0 and a.t < 0.7:
			return true
	for f in w.fuegos:
		if absf(f.x - C.W / 2.0) < 5.0:
			return true
	var t := 0.0
	while t < 0.62:
		var ta := t * C.AIRK
		var x: float = m.x + dir * C.JX * ta
		var y: float = m.y + C.JUMP * C.JY * ta - C.G / 2.0 * ta * ta
		if x < C.CL or x > C.CR:
			break
		for a in w.wasps:
			if absf(a.y - y) > 80.0:
				continue
			if a.get("k", "") == "bat":
				var ph: float = a.ph + a.sp * t
				var xb: float = (a.x0 + a.x1) / 2.0 + sin(ph) * (a.x1 - a.x0) / 2.0
				var yb: float = a.y + sin(ph * 2.0) * 30.0
				if Vector2(xb - x, yb - y).length() < C.R + 3.0 + 9.0:
					return true
				continue
			var xa: float = clampf(a.x + a.sp * maxf(0.0, t - maxf(a.pausa, 0.0)), a.x0, a.x1)
			if Vector2(xa - x, a.cy - y).length() < C.R + 8.0 + 14.0:
				return true
		for d in w.darts:
			if Vector2(d.x + d.vx * t - x, d.y + d.vy * t - y).length() < C.R + 6.0 + 14.0:
				return true
		for b in w.bolas_f:
			var bp := Vector2(b.x + b.vx * t, b.y + b.vy * t - 130.0 * t * t)
			if bp.distance_to(Vector2(x, y)) < C.R + 11.0 + 14.0:
				return true
		for a in w.spiders:
			if absf(a.x - x) > 60.0:
				continue
			var ya: float = a.y0 + a.amp * Sim.vaiven(a.ph + a.sp * t)
			if Vector2(a.x - x, ya - y).length() < C.R + 9.0 + 14.0:
				return true
		for b in w.birds:
			if absf(b.y - y) > 60.0:
				continue
			var xb := INF
			if b.st == 2:
				xb = b.x + b.dir * b.sp * t
			elif b.st == 1 and t > b.t:
				xb = (-40.0 if b.dir > 0.0 else C.W + 40.0) + b.dir * b.sp * (t - b.t)
			if Vector2(xb - x, b.y - y).length() < C.R + 14.0 + 30.0:
				return true
		t += 0.02
	return false


## ¿Hay peligro si sigo en mi árbol?
func _peligro_aqui() -> bool:
	var m := s.m
	var w := s.w
	if w.thorn_at(m.side, m.y + 50.0):
		return true
	for sn in w.snakes:
		if sn.s == m.side and sn.on and sn.y - m.y < 170.0 and sn.y - m.y > -30.0:
			return true
	for k in w.warn:
		if absf(k.x - m.x) < 20.0 and k.t < 1.0:
			return true
	for n in w.nuts:
		if absf(n.x - m.x) < 25.0 and n.y > m.y and n.y - m.y < 420.0:
			return true
	# tapón que viene hacia mí
	for d in w.darts:
		var rel := Vector2(m.x - d.x, m.y - d.y)
		if rel.length() < 260.0 and rel.dot(Vector2(d.vx, d.vy)) > 0.0:
			var t: float = rel.dot(Vector2(d.vx, d.vy)) / (C.TAPON_V * C.TAPON_V)
			var pt := Vector2(d.x + d.vx * t, d.y + d.vy * t)
			if (pt - Vector2(m.x, m.y + C.CLIMB * t)).length() < 30.0:
				return true
	# cazador apuntando con el láser fijado y yo parado al final del tronco
	for h in w.hunters:
		if h.st == 3 and absf(h.ay - m.y) < 20.0 and absf(h.ax - m.x) < 20.0:
			return true
	# dragón: franja naranja en mi árbol o bola de fuego que viene
	for a in w.avisos_f:
		if absf(a.x - m.x) < 20.0 and a.t < 0.6:
			return true
	for b in w.bolas_f:
		for k in 8:
			var tt := k * 0.1
			var bp := Vector2(b.x + b.vx * tt, b.y + b.vy * tt - 130.0 * tt * tt)
			if bp.distance_to(Vector2(m.x, m.y + C.CLIMB * tt)) < C.R + 11.0 + 8.0:
				return true
	# jefe: franja roja en mi árbol
	for a in w.avisos_r:
		if absf(a.x - m.x) < 20.0 and a.t < 0.6:
			return true
	return false


func _murcielago_cerca() -> bool:
	for a in s.w.wasps:
		if a.get("k", "") == "bat" and a.y - s.m.y > 0.0 and a.y - s.m.y < 320.0:
			return true
	return false


func _destino_seguro() -> bool:
	var m := s.m
	var w := s.w
	var otro := C.otro(m.side)
	# Tico aterriza unos 200 px más arriba de donde salta
	for dy in [170.0, 200.0, 230.0]:
		if w.thorn_at(otro, m.y + dy):
			return false
	for a in w.avisos_r:
		if absf(a.x - C.lane(otro)) < 20.0 and a.t < 0.75:
			return false
	var y: float = m.y + 200.0
	for sn in w.snakes:
		if sn.s == otro and absf(sn.y - y) < 90.0:
			return false
	return true


func decide(dt: float) -> void:
	var m := s.m
	var w := s.w
	if m.st == "cling":
		s.soltar_boton()
		var g = w.seg_at(m.side, m.y)
		var fin: bool = g != null and m.y > g.y1 - 30.0
		# con un murciélago cerca, salta en cuanto haya hueco y el otro árbol ya esté ahí
		if not fin and _murcielago_cerca():
			var g2 = w.seg_at(C.otro(m.side), m.y + 120.0)
			if g2 != null and g2.y1 > m.y + 300.0:
				fin = true
		var peligro := _peligro_aqui()
		# huir al otro árbol solo si allí hay tronco donde aterrizar
		if peligro and not fin and w.seg_at(C.otro(m.side), m.y + 200.0) == null:
			peligro = false
		if fin or peligro:
			if not peligro and _cruce_ocupado():
				return
			if not fin and not _destino_seguro():
				return
			s.pulsar()
	elif m.st == "flor":
		flor_t += dt
		var f: Dictionary = m.flor
		if flor_t > 0.25 and absf(f.a - Mundo.ang_flor(f)) < C.TOLFLOR * 0.5:
			s.pulsar()
			flor_t = 0.0
	elif m.st == "air":
		flor_t = 0.0
		var cerca := false
		for h in w.hooks:
			if Vector2(h.x - m.x, h.y - m.y).length() < s.alcance(h) and not is_same(h, m.last_hook):
				cerca = true
		if cerca:
			s.inp.down = true
			swing_t = 0.0
	elif m.st == "swing":
		swing_t += dt
		s.inp.down = swing_t < 0.25
