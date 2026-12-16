class_name BotIA
extends RefCounted
## Jugador automático sencillo: sirve para las pruebas y para el modo demostración.

var s: Sim
var swing_t := 0.0
func _init(sim: Sim) -> void:
	s = sim
func decide(dt: float) -> void:
	var m := s.m
	var w := s.w
	if m.st == "cling":
		s.soltar_boton()
		var g = w.seg_at(m.side, m.y)
		var otro := C.otro(m.side)
		var fin: bool = g != null and m.y > g.y1 - 30.0
		var pincho := w.thorn_at(m.side, m.y + 50.0)
		if fin or pincho:
			# avispa cerca del cruce: espera (si aún se puede)
			for a in w.wasps:
				if absf(a.cy - (m.y + 110.0)) > 90.0 or pincho:
					continue
				# Tico pasa a la altura de la avispa en mitad del salto (~0,3 s)
				var t_mov := maxf(0.0, 0.3 - maxf(a.pausa, 0.0))
				var xa: float = clampf(a.x + a.sp * t_mov, a.x0, a.x1)
				if absf(xa - C.W / 2.0) < 60.0 or absf(a.x - C.W / 2.0) < 60.0:
					return
			# no saltar a un sitio con pinchos
			if w.thorn_at(otro, m.y + 120.0) and not pincho and not fin:
				return
			s.pulsar()
	elif m.st == "air":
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

