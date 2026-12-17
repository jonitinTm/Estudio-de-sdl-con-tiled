class_name Mono3D
extends Node3D
## Tico en 3D, hecho con piezas redondas. Se anima por código según lo que hace en la simulación.
## Se puede vestir con las pieles y gorros de la tienda, y lleva el casco de coco y la burbuja.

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
var mat_piel: StandardMaterial3D
var mat_osc: StandardMaterial3D
var mat_cara: StandardMaterial3D
var pelo: Array = []
var orejas: Array = []        # se mueven un poco con los saltos          # pelos de punta (se esconden con gorro)
var gorro: Node3D
var casco: Node3D
var burbuja: Node3D
var arcoiris := false
var _t := 0.0


func _ready() -> void:
	cuerpo = Node3D.new()
	add_child(cuerpo)
	# tronco y barriga: más alto y estilizado (forma de pera)
	var t := Arte.esfera(0.24, PIEL, cuerpo, Vector3(0, -0.06, 0))
	t.scale = Vector3(0.95, 1.4, 0.88)
	var pecho := Arte.esfera(0.2, PIEL, cuerpo, Vector3(0, 0.12, -0.01))
	pecho.scale = Vector3(1.0, 0.9, 0.9)
	var b := Arte.esfera(0.16, CARA, cuerpo, Vector3(0, -0.08, 0.12))
	b.scale = Vector3(0.95, 1.45, 0.7)
	# cabeza: algo más arriba, con cuello
	cabeza = Node3D.new()
	cabeza.position = Vector3(0, 0.45, 0.02)
	cuerpo.add_child(cabeza)
	var crane := Arte.esfera(0.24, PIEL, cabeza)
	crane.scale = Vector3(1.0, 1.05, 1.0)
	var cara := Arte.esfera(0.17, CARA, cabeza, Vector3(0, -0.07, 0.13))
	cara.scale = Vector3(1.15, 0.9, 0.75)
	# antifaz de la cara en forma de corazón: dos lóbulos sobre los ojos
	for sx in [-1.0, 1.0]:
		var lob := Arte.esfera(0.1, CARA, cabeza, Vector3(sx * 0.075, 0.06, 0.15))
		lob.scale = Vector3(1.0, 1.1, 0.6)
	for sx in [-1.0, 1.0]:
		# orejas grandes de taza, hacia fuera y un poco inclinadas
		var piv := Node3D.new()
		piv.position = Vector3(sx * 0.22, 0.08, 0.0)
		piv.rotation.z = -sx * 0.25
		cabeza.add_child(piv)
		var oreja := Arte.esfera(0.16, PIEL, piv, Vector3(sx * 0.14, 0, 0), 16)
		oreja.scale = Vector3(0.85, 1.0, 0.42)
		var dentro := Arte.esfera(0.11, Color("#ff9e9e"), oreja, Vector3(0, -0.01, 0.13), 14)
		dentro.scale = Vector3(1, 1, 0.4)
		orejas.append(piv)
		# ojos grandes y brillantes, con dos puntos de luz
		var ojo := Arte.esfera(0.082, Color.WHITE, cabeza, Vector3(sx * 0.082, 0.065, 0.205), 16)
		ojo.material_override = _mat_ojo(Color.WHITE)
		ojo.scale = Vector3(0.82, 1.18, 0.6)
		var iris := Arte.esfera(0.052, Color("#5a3416"), ojo, Vector3(sx * 0.004, -0.008, 0.055), 14)
		iris.material_override = _mat_ojo(Color("#6a3a16"))
		iris.scale = Vector3(1, 1, 0.6)
		var pupila := Arte.esfera(0.032, Color("#120804"), iris, Vector3(0, 0, 0.025), 10)
		Arte.esfera(0.016, Color.WHITE, pupila, Vector3(0.014, 0.018, 0.022), 8)
		Arte.esfera(0.008, Color.WHITE, pupila, Vector3(-0.012, -0.014, 0.022), 6)
		ojos.append(ojo)
		var ceja := Arte.capsula(0.012, 0.09, PIEL_OSC, cabeza, Vector3(sx * 0.085, 0.19, 0.21))
		ceja.rotation = Vector3(0, 0, PI / 2 + sx * 0.25)
		var mejilla := Arte.esfera(0.035, Color("#ff9a8a", 0.8), cabeza, Vector3(sx * 0.14, -0.07, 0.2))
		mejilla.scale = Vector3(1, 0.6, 0.5)
	Arte.esfera(0.02, Color("#3a1d0c"), cabeza, Vector3(-0.022, -0.045, 0.27))
	Arte.esfera(0.02, Color("#3a1d0c"), cabeza, Vector3(0.022, -0.045, 0.27))
	boca = Arte.esfera(0.05, Color("#7a2318"), cabeza, Vector3(0, -0.12, 0.235))
	boca.scale = Vector3(1.2, 0.35, 0.4)
	# mechón rizado: va de la coronilla hacia la frente
	for i in 5:
		var u := float(i) / 4.0
		var p := Arte.esfera(0.06 - u * 0.025, PIEL_OSC, cabeza, Vector3(sin(u * 2.2) * 0.05, 0.24 + sin(u * PI) * 0.06, -0.06 + u * 0.2))
		p.scale = Vector3(0.8, 1.0, 1.1)
		pelo.append(p)
	# mechones de las mejillas (pelo que sale por los lados de la cara)
	for sx in [-1.0, 1.0]:
		for k in 2:
			var m := Arte.esfera(0.05, PIEL, cabeza, Vector3(sx * (0.19 + k * 0.015), -0.08 - k * 0.06, 0.08), 10)
			m.scale = Vector3(1.1, 0.75, 0.8)
	# párpados de pelo (dan expresión) y dientecito
	for sx in [-1.0, 1.0]:
		var pa := Arte.esfera(0.072, PIEL, cabeza, Vector3(sx * 0.082, 0.125, 0.19), 12)
		pa.scale = Vector3(1.0, 0.28, 0.65)
		pa.rotation.z = -sx * 0.12
	var diente := Arte.esfera(0.018, Color.WHITE, boca, Vector3(0.01, 0.35, 0.45), 6)
	diente.scale = Vector3(1.2, 1.8, 0.6)
	# pañuelo de aventurero al cuello, con nudo y pico
	var tm := TorusMesh.new()
	tm.inner_radius = 0.12
	tm.outer_radius = 0.19
	tm.rings = 24
	tm.ring_segments = 10
	var panuelo := Arte.malla(tm, Arte.mat(Color("#ff5a3a"), 0.7), cuerpo, Vector3(0, 0.24, 0.0))
	panuelo.scale = Vector3(1.05, 0.8, 1.0)
	var nudo := Arte.esfera(0.045, Color("#e8452a"), cuerpo, Vector3(0.08, 0.23, 0.17), 10)
	nudo.scale = Vector3(1.2, 1.0, 0.8)
	var pico := Arte.cilindro(0.0, 0.11, 0.15, Color("#ff5a3a"), cuerpo, Vector3(0.0, 0.14, 0.17), 3)
	pico.rotation.x = PI
	pico.scale = Vector3(1.0, 1.0, 0.35)
	for k in 3:
		Arte.esfera(0.012, Color("#fff2d0"), pico, Vector3((k - 1) * 0.03, 0.02, 0.03), 6)
	# bandolera con bolsita de plátanos
	var bolsa := Arte.esfera(0.075, Color("#c98a4a"), cuerpo, Vector3(-0.22, -0.22, 0.06), 12)
	bolsa.scale = Vector3(1.0, 0.9, 0.7)
	var solapa := Arte.esfera(0.06, Color("#8a5428"), bolsa, Vector3(0, 0.04, 0.04), 10)
	solapa.scale = Vector3(1.2, 0.5, 0.8)
	var pl := Arte.capsula(0.018, 0.1, Color("#ffe14d"), bolsa, Vector3(0.02, 0.09, 0.0))
	pl.rotation.z = -0.4
	# brazos y piernas: un pivote en el hombro/cadera y la pieza colgando
	brazo_i = _miembro(Vector3(-0.2, 0.16, 0), 0.05, 0.38, PIEL, CARA)
	brazo_d = _miembro(Vector3(0.2, 0.16, 0), 0.05, 0.38, PIEL, CARA)
	pierna_i = _miembro(Vector3(-0.11, -0.3, 0), 0.058, 0.32, PIEL, CARA)
	pierna_d = _miembro(Vector3(0.11, -0.3, 0), 0.058, 0.32, PIEL, CARA)
	# cola (8 bolas, cada vez más finas)
	for i in 12:
		var r := 0.045 - i * 0.0018 if i < 11 else 0.06
		var col := PIEL_OSC if (i % 3 == 2 or i == 11) else PIEL
		var c := Arte.esfera(r, col, null, Vector3.ZERO, 10)
		c.top_level = true
		add_child(c)
		cola.append(c)
	# cada parte de pelo y cara lleva su propio material: así se cambia de piel sin tocar nada más
	mat_piel = Arte.mat(PIEL).duplicate()
	mat_osc = Arte.mat(PIEL_OSC).duplicate()
	mat_cara = Arte.mat(CARA).duplicate()
	# acabado de juguete: algo de brillo y un borde de luz que lo separa del fondo
	for mt in [mat_piel, mat_osc, mat_cara]:
		mt.roughness = 0.55
		mt.rim_enabled = true
		mt.rim = 0.45
		mt.rim_tint = 0.35
	_reasignar(self, Arte.mat(PIEL), Arte.mat(PIEL_OSC), Arte.mat(CARA))
	_suavizar(self)
	casco = _casco()
	burbuja = _burbuja()
	scale = Vector3.ONE * 1.3


## Más segmentos en las bolas grandes: contornos más redondos y suaves
func _suavizar(n: Node) -> void:
	for c in n.get_children():
		if c is MeshInstance3D and c.mesh is SphereMesh:
			var sm := c.mesh as SphereMesh
			if sm.radius >= 0.06:
				sm.radial_segments = 28
				sm.rings = 14
		_suavizar(c)


func _reasignar(n: Node, mp: Material, mo: Material, mc: Material) -> void:
	for c in n.get_children():
		if c is MeshInstance3D:
			if c.material_override == mp:
				c.material_override = mat_piel
			elif c.material_override == mo:
				c.material_override = mat_osc
			elif c.material_override == mc:
				c.material_override = mat_cara
		_reasignar(c, mp, mo, mc)


## Pone una piel y un gorro de la tienda (por id)
func vestir(piel_id: String, gorro_id: String) -> void:
	var p: Dictionary = C.PIELES[0]
	for x in C.PIELES:
		if x.id == piel_id:
			p = x
	arcoiris = p.id == "arcoiris"
	if not arcoiris:
		mat_piel.albedo_color = Color(p.pel[1])
		mat_osc.albedo_color = Color(p.pel[2])
	mat_cara.albedo_color = Color(p.get("cara", CARA.to_html()))
	if gorro:
		gorro.queue_free()
		gorro = null
	if gorro_id != "nada" and gorro_id != "":
		gorro = _gorro(gorro_id)
	for q in pelo:
		q.visible = gorro == null or gorro_id in ["flor", "gafas", "manchas"]


func _gorro(id: String) -> Node3D:
	var g := Node3D.new()
	cabeza.add_child(g)
	match id:
		"flor":
			var cen := Vector3(0.15, 0.2, 0.08)
			for k in 5:
				var a := k * TAU / 5.0
				var pe := Arte.esfera(0.05, Color("#ff7ad9"), g, cen + Vector3(cos(a) * 0.06, sin(a) * 0.06, 0.02), 8)
				pe.scale = Vector3(1, 1, 0.4)
			Arte.esfera(0.035, Color("#ffd23f"), g, cen + Vector3(0, 0, 0.04), 8)
		"gorra":
			var c := Arte.esfera(0.24, Color("#ff3b4b"), g, Vector3(0, 0.15, -0.02), 16)
			c.scale = Vector3(1.02, 0.62, 1.02)
			var v := Arte.esfera(0.16, Color("#d62a3a"), g, Vector3(0, 0.17, 0.2), 12)
			v.scale = Vector3(1.1, 0.13, 0.9)
			Arte.esfera(0.04, Color.WHITE, g, Vector3(0, 0.3, -0.02), 8)
		"gafas":
			for sx in [-1.0, 1.0]:
				var l := Arte.esfera(0.075, Color("#151520"), g, Vector3(sx * 0.09, 0.07, 0.26), 12)
				l.scale = Vector3(1.1, 0.85, 0.35)
				l.material_override = Arte.mat(Color("#151520"), 0.15, 0.0, 0.4)
			var pu := Arte.capsula(0.012, 0.1, Color("#151520"), g, Vector3(0, 0.08, 0.27))
			pu.rotation.z = PI / 2
		"helice":
			var c := Arte.esfera(0.24, Color("#4fc3f7"), g, Vector3(0, 0.15, -0.02), 16)
			c.scale = Vector3(1.02, 0.62, 1.02)
			var raya := Arte.cilindro(0.235, 0.235, 0.035, Color("#ffd23f"), g, Vector3(0, 0.2, -0.02), 16)
			raya.scale = Vector3(1.0, 1, 1.0)
			Arte.cilindro(0.012, 0.012, 0.1, Color("#888888"), g, Vector3(0, 0.33, -0.02), 6)
			var he := Node3D.new()
			he.position = Vector3(0, 0.38, -0.02)
			g.add_child(he)
			for sx in [-1.0, 1.0]:
				var a := Arte.esfera(0.08, Color("#ff5a6a") if sx > 0 else Color("#7cf08c"), he, Vector3(sx * 0.08, 0, 0), 8)
				a.scale = Vector3(1.0, 0.15, 0.4)
			g.set_meta("gira", he)
		"corona":
			var oro := Arte.mat(Color("#ffd23f"), 0.25, 0.3, 0.6)
			var aro := Arte.cilindro(0.17, 0.17, 0.09, oro, g, Vector3(0, 0.25, 0), 16)
			aro.material_override = oro
			for k in 5:
				var a := k * TAU / 5.0
				var pi := Arte.cilindro(0.0, 0.04, 0.1, oro, g, Vector3(cos(a) * 0.15, 0.34, sin(a) * 0.15), 6)
				Arte.esfera(0.018, Color("#ff3b6a") if k % 2 == 0 else Color("#3ba0ff"), pi, Vector3(0, -0.03, 0.03), 6)
		"hojas":
			for k in 7:
				var a := k * TAU / 7.0
				var h := Arte.esfera(0.08, Color("#57b83a") if k % 2 == 0 else Color("#3f9a32"), g, Vector3(cos(a) * 0.2, 0.2, sin(a) * 0.2), 8)
				h.scale = Vector3(0.5, 1.2, 0.3)
				h.rotation.y = -a
				h.rotation.z = 0.4
		"manchas":
			var cinta := Arte.cilindro(0.245, 0.245, 0.07, Color("#ffd23f"), g, Vector3(0, 0.12, 0), 18)
			cinta.scale = Vector3(1, 1, 1)
			for k in 6:
				var a := k * TAU / 6.0 + 0.3
				Arte.esfera(0.025, Color("#3a2414"), g, Vector3(cos(a) * 0.25, 0.12, sin(a) * 0.25), 6)
		"plumas":
			for k in 3:
				var f := Arte.esfera(0.06, Color("#fff6e0") if k != 1 else Color("#c9a46a"), g, Vector3((k - 1) * 0.08, 0.36, -0.05), 8)
				f.scale = Vector3(0.6, 2.4, 0.3)
				f.rotation.z = (1 - k) * 0.35
	return g


func _casco() -> Node3D:
	var g := Node3D.new()
	cabeza.add_child(g)
	var c := Arte.esfera(0.27, Color("#7a4a22"), g, Vector3(0, 0.1, 0), 14)
	c.scale = Vector3(1.0, 0.7, 1.0)
	for k in 3:
		var a := k * TAU / 3.0
		Arte.esfera(0.03, Color("#3a2010"), g, Vector3(cos(a) * 0.08, 0.29, sin(a) * 0.08), 6)
	g.visible = false
	return g


## Burbuja que para un golpe (la de salida de la tienda o la de Doña Pluma)
func _burbuja() -> Node3D:
	var n := Node3D.new()
	add_child(n)
	var b := Arte.esfera(0.62, Color(0.6, 0.85, 1.0, 0.22), n, Vector3.ZERO, 20)
	b.material_override = Arte.sin_luz(Color(0.6, 0.85, 1.0, 0.22))
	var plumas := Node3D.new()
	n.add_child(plumas)
	for i in 6:
		var a := i * TAU / 6.0
		var p := Arte.esfera(0.1, Color("#fff6e0"), plumas, Vector3(cos(a) * 0.62, sin(a) * 0.62, 0.15), 8)
		p.scale = Vector3(0.5, 1.4, 0.3)
		p.rotation.z = a
	n.set_meta("plumas", plumas)
	n.visible = false
	return n


func _mat_ojo(col: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = 0.08
	m.clearcoat_enabled = true
	m.clearcoat = 1.0
	m.clearcoat_roughness = 0.05
	return m


func _miembro(pos: Vector3, r: float, largo: float, col: Color, mano: Color) -> Node3D:
	var piv := Node3D.new()
	piv.position = pos
	cuerpo.add_child(piv)
	Arte.capsula(r, largo, col, piv, Vector3(0, -largo / 2.0 + r, 0))
	var fin := Vector3(0, -largo + r * 0.8, 0.01)
	var palma := Arte.esfera(r * 1.2, mano, piv, fin)
	palma.scale = Vector3(1.0, 0.9, 0.8)
	# tres dedos y el pulgar
	for k in 3:
		Arte.esfera(r * 0.42, mano, piv, fin + Vector3((k - 1) * r * 0.6, -r * 0.95, 0.03), 8)
	Arte.esfera(r * 0.42, mano, piv, fin + Vector3(r * 0.95, -r * 0.1, r * 0.4), 8)
	# muñequera de liana (en las piernas, tobillera)
	var tm := TorusMesh.new()
	tm.inner_radius = r * 0.95
	tm.outer_radius = r * 1.35
	tm.rings = 14
	tm.ring_segments = 6
	Arte.malla(tm, Arte.mat(Color("#5fb83a"), 0.7), piv, Vector3(0, -largo + r * 2.4, 0))
	Arte.esfera(r * 0.35, Color("#8be05a"), piv, Vector3(r * 1.2, -largo + r * 2.4, r * 0.4), 6)
	return piv


## Pone a Tico según el estado de la simulación
func actualizar(m: Dictionary, t: float, dt: float) -> void:
	var st: String = m.st
	_t += dt
	position = C.p3(m.x, m.y, 0.15)
	casco.visible = m.get("casco", 0) > 0
	if gorro:
		gorro.visible = not casco.visible
	burbuja.visible = m.get("burbuja", false) and st != "dead"
	if burbuja.visible:
		burbuja.scale = Vector3.ONE * (1.0 + sin(t * 5.0) * 0.04)
		(burbuja.get_meta("plumas") as Node3D).rotation.z += dt * 1.5
	if arcoiris:
		var h := fmod(_t * 0.33, 1.0)
		mat_piel.albedo_color = Color.from_hsv(h, 0.75, 0.95)
		mat_osc.albedo_color = Color.from_hsv(h, 0.8, 0.5)
	if gorro and gorro.has_meta("gira"):
		(gorro.get_meta("gira") as Node3D).rotation.y += dt * 14.0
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
	elif st == "tienda":
		# en la tienda Tico mira de frente y saluda
		giro_obj = 0.0
		roll = sin(t * 2.0) * 0.06
		bi = 0.5
		bd = 2.6 + sin(t * 8.0) * 0.35
		pi_ = 0.25
		pd = 0.25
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
	# las orejas rebotan al saltar y se mueven un poco al trepar
	var bote := 0.0
	if st == "air":
		bote = clampf(-float(m.vy) / 1500.0, -0.35, 0.35)
	elif st == "tienda" or st == "cling":
		bote = sin(t * 3.0) * 0.06
	for i in orejas.size():
		var sx := -1.0 if i == 0 else 1.0
		orejas[i].rotation.z = lerpf(orejas[i].rotation.z, -sx * (0.25 + bote), minf(1.0, dt * 10.0))
	# parpadeo y cara
	_parpadeo -= dt
	var ojo_y := 1.18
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
	var base := cuerpo.global_transform * Vector3(0.0, -0.3, -0.18)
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
