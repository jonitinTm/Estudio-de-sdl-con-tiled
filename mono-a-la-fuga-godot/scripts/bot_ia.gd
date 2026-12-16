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
	var t := 0.0
	while t < 0.62:
		var ta := t * C.AIRK
		var x: float = m.x + dir * C.JX * ta
		var y: float = m.y + C.JUMP * C.JY * ta - C.G / 2.0 * ta * ta
		if x < C.CL or x > C.CR:
			break
		for a in w.wasps:
			if absf(a.cy - y) > 80.0:
				continue
			var xa: float = clampf(a.x + a.sp * maxf(0.0, t - maxf(a.pausa, 0.0)), a.x0, a.x1)
			if Vector2(xa - x, a.cy - y).length() < C.R + 8.0 + 14.0:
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
	# jefe: franja roja en mi árbol
	for a in w.avisos_r:
		if absf(a.x - m.x) < 20.0 and a.t < 0.6:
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
		var peligro := _peligro_aqui()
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
