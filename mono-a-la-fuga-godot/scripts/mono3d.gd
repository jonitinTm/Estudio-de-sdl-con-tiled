class_name Mono3D
extends Node3D
## Tico en 3D, hecho con piezas redondas. Se anima por código según lo que hace en la simulación.

const PIEL := Color("#8a4f24")
const PIEL_OSC := Color("#5e3214")
const CARA := Color("#f2c58e")

var cuerpo: Node3D
var cabeza: Node3D
var brazo_i: Node3D
var brazo_d: Node3D
var pierna_i: Node3D
var pierna_d: Node3D
var ojos: Array = []
var boca: MeshInstance3D
var cola: Array = []          # bolas de la cola (en coordenadas del mundo)
var sombra: MeshInstance3D
var _rot := 0.0
var _parpadeo := 2.0
var _giro := 0.0


func _ready() -> void:
	cuerpo = Node3D.new()
	add_child(cuerpo)
	# tronco y barriga
	var t := Arte.esfera(0.25, PIEL, cuerpo, Vector3(0, -0.02, 0))
	t.scale = Vector3(1.0, 1.15, 0.9)
	var b := Arte.esfera(0.17, CARA, cuerpo, Vector3(0, -0.04, 0.12))
	b.scale = Vector3(1.0, 1.15, 0.7)
	# cabeza
	cabeza = Node3D.new()
	cabeza.position = Vector3(0, 0.36, 0.02)
	cuerpo.add_child(cabeza)
	Arte.esfera(0.24, PIEL, cabeza)
	var cara := Arte.esfera(0.17, CARA, cabeza, Vector3(0, -0.05, 0.13))
	cara.scale = Vector3(1.25, 0.95, 0.75)
	var frente := Arte.esfera(0.12, CARA, cabeza, Vector3(0, 0.07, 0.15))
	frente.scale = Vector3(1.6, 0.8, 0.6)
	for sx in [-1.0, 1.0]:
		var oreja := Arte.esfera(0.1, PIEL, cabeza, Vector3(sx * 0.25, 0.04, -0.02))
		oreja.scale = Vector3(0.7, 1.0, 0.5)
		var dentro := Arte.esfera(0.065, CARA, oreja, Vector3(0, 0, 0.06))
		dentro.scale = Vector3(1, 1, 0.5)
		var ojo := Arte.esfera(0.062, Color.WHITE, cabeza, Vector3(sx * 0.085, 0.07, 0.22))
		ojo.scale = Vector3(0.85, 1.1, 0.6)
		var pupila := Arte.esfera(0.034, Color("#1d0f07"), ojo, Vector3(sx * 0.005, -0.005, 0.05))
		Arte.esfera(0.011, Color.WHITE, pupila, Vector3(0.012, 0.014, 0.025))
		ojos.append(ojo)
		var ceja := Arte.capsula(0.012, 0.09, PIEL_OSC, cabeza, Vector3(sx * 0.09, 0.15, 0.22))
		ceja.rotation = Vector3(0, 0, PI / 2 + sx * 0.25)
		var mejilla := Arte.esfera(0.03, Color("#ff9a8a", 0.8), cabeza, Vector3(sx * 0.13, -0.06, 0.2))
		mejilla.scale = Vector3(1, 0.6, 0.5)
	Arte.esfera(0.022, Color("#3a1d0c"), cabeza, Vector3(-0.025, -0.03, 0.26))
	Arte.esfera(0.022, Color("#3a1d0c"), cabeza, Vector3(0.025, -0.03, 0.26))
	boca = Arte.esfera(0.05, Color("#7a2318"), cabeza, Vector3(0, -0.1, 0.235))
	boca.scale = Vector3(1.2, 0.35, 0.4)
	# pelo de punta
	for i in 3:
		var p := Arte.esfera(0.05, PIEL_OSC, cabeza, Vector3((i - 1) * 0.06, 0.24, 0.02))
		p.scale = Vector3(0.6, 1.4, 0.6)
		p.rotation.z = (1 - i) * 0.4
	# brazos y piernas: un pivote en el hombro/cadera y la pieza colgando
	brazo_i = _miembro(Vector3(-0.2, 0.1, 0), 0.055, 0.3, PIEL, CARA)
	brazo_d = _miembro(Vector3(0.2, 0.1, 0), 0.055, 0.3, PIEL, CARA)
	pierna_i = _miembro(Vector3(-0.12, -0.22, 0), 0.065, 0.26, PIEL, CARA)
	pierna_d = _miembro(Vector3(0.12, -0.22, 0), 0.065, 0.26, PIEL, CARA)
	# cola (8 bolas, cada vez más finas)
	for i in 9:
		var r := 0.05 - i * 0.003
		var c := Arte.esfera(r, PIEL if i < 8 else PIEL_OSC, null, Vector3.ZERO, 8)
		c.top_level = true
		add_child(c)
		cola.append(c)
	# sombra suave sobre el tronco
	scale = Vector3.ONE * 1.3


func _miembro(pos: Vector3, r: float, largo: float, col: Color, mano: Color) -> Node3D:
	var piv := Node3D.new()
	piv.position = pos
	cuerpo.add_child(piv)
	Arte.capsula(r, largo, col, piv, Vector3(0, -largo / 2.0 + r, 0))
	Arte.esfera(r * 1.25, mano, piv, Vector3(0, -largo + r * 0.8, 0.01))
	return piv


## Pone a Tico según el estado de la simulación
func actualizar(m: Dictionary, t: float, dt: float) -> void:
	var st: String = m.st
	position = C.p3(m.x, m.y, 0.15)
	var face: float = m.face
	var giro_obj := 0.0
	var roll := 0.0
	# pose: cuánto se separa cada brazo/pierna hacia fuera (positivo = hacia fuera y arriba)
	var bi := 0.3
	var bd := 0.3
	var pi_ := 0.15
	var pd := 0.15
	if st == "cling":
		var s := -1.0 if m.side == "L" else 1.0      # hacia dónde está el tronco
		giro_obj = -s * 0.75                          # mira hacia el otro árbol
		var a := sin(float(m.y) * 0.045)
		# el brazo y la pierna del lado del tronco se agarran por turnos
		var agarra := 2.2 + a * 0.5
		var pie := 0.9 - a * 0.4
		bi = agarra if s < 0 else 0.4 - a * 0.3
		bd = agarra if s > 0 else 0.4 + a * 0.3
		pi_ = pie if s < 0 else 0.2
		pd = pie if s > 0 else 0.2
		roll = s * 0.12
	elif st == "air":
		giro_obj = face * 0.5
		roll = clampf(-float(m.vx) / 2000.0, -0.3, 0.3)
		var sube: float = clampf(float(m.vy) / 800.0, -1.0, 1.0)
		bi = 2.4 + sube * 0.4
		bd = bi
		pi_ = 0.6
		pd = 0.6
		if m.flip > 0.0:
			roll -= face * TAU * (1.0 - float(m.flip) / 0.42)
	elif st == "swing" and m.hook != null:
		var dx: float = m.hook.x - m.x
		var dy: float = m.hook.y - m.y
		roll = -atan2(dx, dy)
		giro_obj = face * 0.4
		bi = 2.9
		bd = 2.9
		pi_ = 0.35 + sin(t * 8.0) * 0.1
		pd = 0.35 - sin(t * 8.0) * 0.1
	elif st == "dead":
		roll = m.drot
		bi = 2.6 + sin(t * 20.0) * 0.4
		bd = 2.6 - sin(t * 20.0) * 0.4
		pi_ = 0.8
		pd = 0.8
	_giro = lerp_angle(_giro, giro_obj, minf(1.0, dt * 12.0))
	if st == "air" and m.flip > 0.0 or st == "dead":
		_rot = roll
	else:
		_rot = lerp_angle(_rot, roll, minf(1.0, dt * 14.0))
	cuerpo.rotation = Vector3(0, _giro, _rot)
	cuerpo.scale = Vector3(m.sx, m.sy, m.sx)
	var k := minf(1.0, dt * 18.0)
	brazo_i.rotation.z = lerpf(brazo_i.rotation.z, -bi, k)
	brazo_d.rotation.z = lerpf(brazo_d.rotation.z, bd, k)
	pierna_i.rotation.z = lerpf(pierna_i.rotation.z, -pi_, k)
	pierna_d.rotation.z = lerpf(pierna_d.rotation.z, pd, k)
	# parpadeo y cara
	_parpadeo -= dt
	var ojo_y := 1.1
	if _parpadeo < 0.0:
		ojo_y = 0.15
		if _parpadeo < -0.12:
			_parpadeo = randf_range(1.8, 4.0)
	if st == "dead":
		ojo_y = 0.2
	for o in ojos:
		o.scale.y = ojo_y
	boca.scale = Vector3(1.2, 0.35 if st != "air" and st != "dead" else 0.9, 0.4)
	_cola(m, t)


func _cola(m: Dictionary, t: float) -> void:
	var base := cuerpo.global_transform * Vector3(0.0, -0.2, -0.18)
	if m.st == "swing" and m.hook != null:
		# la cola se agarra a la liana: una curva de Tico hasta el gancho
		var fin := C.p3(m.hook.x, m.hook.y, 0.15)
		var medio := (base + fin) * 0.5 + Vector3(0, 0, -0.25)
		for i in cola.size():
			var u := float(i) / float(cola.size() - 1)
			var p := base.lerp(medio, u).lerp(medio.lerp(fin, u), u)
			cola[i].global_position = p
			cola[i].scale = Vector3.ONE * 1.2
		return
	# cola suelta: espiral que se mueve con el viento
	var dir := -1.0 if m.st == "cling" and m.side == "R" else 1.0
	for i in cola.size():
		var u := float(i) / float(cola.size() - 1)
		var ang := u * 2.6 + sin(t * 3.0 + u * 2.0) * 0.35
		var rad := 0.12 + u * 0.32
		var p := base + Vector3(dir * sin(ang) * rad * 0.9, -cos(ang) * rad * 0.8 - u * 0.15 + u * u * 0.5, -0.08 - u * 0.1)
		cola[i].global_position = p
		cola[i].scale = Vector3.ONE
