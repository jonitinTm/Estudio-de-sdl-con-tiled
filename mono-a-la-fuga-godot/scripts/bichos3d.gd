class_name Bichos3D
extends Node3D
## Los peligros y la flor del mundo 2 en 3D: flor cañón, serpientes, cocos, arañas y tucanes.
## Cada uno avisa antes de atacar (la especificación pide 1,0-1,6 s de aviso).

var flores: Array = []        # {n, cabeza, puntos, cartel, f}
var serpientes: Array = []    # {n, bolas, cabeza, alerta, franja, sn}
var aranas: Array = []        # {n, hilo, patas, a}
var tucanes: Array = []       # {n, alas, flecha, b}
var cocos: Array = []         # pool de cocos
var marcas: Array = []        # pool de avisos de coco
var t := 0.0


func construir(w: Mundo) -> void:
	for c in get_children():
		c.queue_free()
	flores.clear()
	serpientes.clear()
	aranas.clear()
	tucanes.clear()
	cocos.clear()
	marcas.clear()
	for f in w.flores:
		_flor(f)
	for sn in w.snakes:
		_serpiente(sn)
	for a in w.spiders:
		_arana(a)
	for b in w.birds:
		_tucan(b)
	if w.zones.size() > 0:
		for i in 8:
			cocos.append(_coco())
		for i in 4:
			marcas.append(_marca())


# ---------------- flor cañón ----------------
func _flor(f: Dictionary) -> void:
	var n := Node3D.new()
	n.position = C.p3(f.x, f.y, 0.1)
	add_child(n)
	# tallo que baja hasta perderse en la selva, con hojas grandes
	var tallo := Arte.cilindro(0.1, 0.16, 6.0, Color("#3f8f3a"), n, Vector3(0, -3.2, -0.2), 8)
	tallo.rotation.z = 0.04
	for k in 3:
		var hoja := Arte.esfera(0.55, Color("#4fae45"), n, Vector3((0.6 if k % 2 == 0 else -0.6), -1.2 - k * 1.4, -0.2), 10)
		hoja.scale = Vector3(1.4, 0.25, 0.7)
		hoja.rotation.z = 0.5 if k % 2 == 0 else -0.5
	var cabeza := Node3D.new()
	n.add_child(cabeza)
	# pétalos en corona alrededor de la boca
	for k in 8:
		var a := k * TAU / 8.0
		var p := Arte.esfera(0.36, Color("#ff5fa8") if k % 2 == 0 else Color("#ff8fc4"), cabeza, Vector3(cos(a) * 0.48, 0.05, sin(a) * 0.48), 10)
		p.scale = Vector3(1.0, 0.28, 0.65)
		p.rotation.y = -a
		p.rotation.z = 0.35
	var copa := SphereMesh.new()
	copa.radius = 0.42
	copa.height = 0.6
	copa.radial_segments = 14
	copa.rings = 7
	var c := Arte.malla(copa, Arte.mat(Color("#e0307a"), 0.5, 0.15), cabeza, Vector3(0, 0.05, 0))
	c.scale = Vector3(1, 0.9, 1)
	var boca := Arte.esfera(0.26, Color("#5a0f2a"), cabeza, Vector3(0, 0.25, 0), 10)
	boca.scale = Vector3(1, 0.35, 1)
	for k in 5:
		var a := k * TAU / 5.0
		Arte.esfera(0.05, Color("#ffe14d"), cabeza, Vector3(cos(a) * 0.32, 0.3, sin(a) * 0.32), 6)
	# mira: puntos que dibujan el disparo (rojos; verdes cuando apunta bien)
	var puntos := []
	for k in 9:
		var pt := Arte.esfera(0.075, Color.WHITE, n, Vector3.ZERO, 6)
		pt.visible = false
		puntos.append(pt)
	var cartel := Arte.letrero("", Color.WHITE, 60)
	cartel.position = Vector3(0, 1.4, 0.8)
	cartel.pixel_size = 0.008
	n.add_child(cartel)
	flores.append({"n": n, "cabeza": cabeza, "puntos": puntos, "cartel": cartel, "f": f})


func _actualizar_flores(sim: Sim) -> void:
	var m := sim.m
	for fl in flores:
		var f: Dictionary = fl.f
		var dentro: bool = is_same(m.flor, f)
		var cab: Node3D = fl.cabeza
		# la cabeza apunta hacia donde dispararía y se infla al tragar/disparar
		cab.rotation.z = -f.a if dentro else lerpf(cab.rotation.z, sin(t * 1.3 + f.x) * 0.15, 0.1)
		var sq: float = f.sq / 0.4
		cab.scale = Vector3(1.0 + sq * 0.35, 1.0 - sq * 0.25, 1.0 + sq * 0.35) * (1.12 if dentro else 1.0)
		var verde: bool = absf(f.a - Mundo.ang_flor(f)) < C.TOLFLOR
		var v := Mundo.tiro_flor(f)
		var sp := v.length()
		var vx := sin(f.a) * sp
		var vy := cos(f.a) * sp
		for k in fl.puntos.size():
			var pt: MeshInstance3D = fl.puntos[k]
			pt.visible = dentro
			if dentro:
				var tt: float = 0.05 + k * 0.045
				pt.position = Vector3(vx * tt * C.K, (vy * tt - C.G / 2.0 * tt * tt) * C.K, 0.3)
				pt.material_override = Arte.mat(Color("#5bff6a") if verde else Color("#ff4a5a"), 0.5, 1.5)
				var p := 1.0 + (sin(t * 12.0 - k) * 0.25 if verde else 0.0)
				pt.scale = Vector3.ONE * p
		var cartel: Label3D = fl.cartel
		cartel.visible = dentro
		if dentro:
			cartel.text = "¡TOCA!" if verde else "espera el verde..."
			cartel.modulate = Color("#5bff6a") if verde else Color.WHITE
			cartel.font_size = 84 if verde else 52


# ---------------- serpiente ----------------
func _serpiente(sn: Dictionary) -> void:
	var n := Node3D.new()
	add_child(n)
	var bolas := []
	for k in 12:
		var r := 0.15 - k * 0.006
		var b := Arte.esfera(r, Color("#3fbf4f") if k % 3 != 1 else Color("#f2d33a"), n, Vector3.ZERO, 8)
		bolas.append(b)
	var cabeza := Node3D.new()
	n.add_child(cabeza)
	var cr := Arte.esfera(0.2, Color("#36ad45"), cabeza, Vector3.ZERO, 12)
	cr.scale = Vector3(1.15, 0.85, 1.0)
	for sx in [-1.0, 1.0]:
		var ojo := Arte.esfera(0.07, Color.WHITE, cabeza, Vector3(sx * 0.09, 0.06, 0.14), 8)
		Arte.esfera(0.035, Color("#1a1a1a"), ojo, Vector3(0, -0.01, 0.05), 6)
	var lengua := Arte.capsula(0.015, 0.2, Color("#ff3355"), cabeza, Vector3(0, -0.2, 0.08))
	cabeza.set_meta("lengua", lengua)
	# franja roja en el tronco: hasta dónde baja la serpiente
	var franja := Arte.cilindro(0.9, 0.9, 210.0 * C.K, Color(1, 0.2, 0.2, 0.28), n, Vector3.ZERO, 18)
	franja.material_override = Arte.sin_luz(Color(1, 0.25, 0.2, 0.22))
	franja.visible = false
	var alerta := Arte.letrero("!", Color("#ff3a3a"), 110)
	alerta.pixel_size = 0.01
	alerta.visible = false
	n.add_child(alerta)
	serpientes.append({"n": n, "bolas": bolas, "cabeza": cabeza, "alerta": alerta, "franja": franja, "sn": sn})


func _actualizar_serpientes() -> void:
	for s in serpientes:
		var sn: Dictionary = s.sn
		var xt := (C.WALL - 42.5) if sn.s == "L" else (C.W - C.WALL + 42.5)
		var dx := 1.0 if sn.s == "L" else -1.0
		var cab: Node3D = s.cabeza
		var temblor: float = sin(t * 60.0) * 0.06 if sn.prep > 0.0 else 0.0
		# la cabeza asoma por el borde del tronco; el cuerpo sube enroscado
		var base := C.p3(xt, sn.y, 0.0)
		cab.position = base + Vector3(dx * 0.95 + temblor, 0, 0.35)
		cab.rotation.z = dx * 0.3
		for k in s.bolas.size():
			var a: float = 0.9 + sin(t * 4.0 + k * 0.7) * 0.25 - k * 0.32
			var p := base + Vector3(dx * cos(a) * 0.95, 0.2 + k * 0.17, sin(a) * 0.95)
			s.bolas[k].position = p
		var lengua: MeshInstance3D = cab.get_meta("lengua")
		lengua.visible = fmod(t * 2.0 + sn.top, 1.0) < 0.35
		s.alerta.visible = sn.prep > 0.0
		s.alerta.position = cab.position + Vector3(0, 0.7, 0.3)
		s.franja.visible = sn.on
		s.franja.position = C.p3(xt, sn.top - 95.0, 0.0)


# ---------------- coco ----------------
func _coco() -> Node3D:
	var n := Node3D.new()
	var b := Arte.esfera(0.24, Color("#7a4a22"), n, Vector3.ZERO, 12)
	b.scale = Vector3(1, 1.1, 1)
	for k in 3:
		var a := k * TAU / 3.0
		Arte.esfera(0.04, Color("#2e1a0c"), n, Vector3(cos(a) * 0.08, 0.22, sin(a) * 0.08 + 0.05), 6)
	n.visible = false
	add_child(n)
	return n


func _marca() -> Node3D:
	var n := Node3D.new()
	var l := Arte.letrero("!", Color("#ff3a3a"), 120)
	l.pixel_size = 0.01
	n.add_child(l)
	var flecha := Arte.cilindro(0.0, 0.25, 0.45, Color("#ff3a3a"), n, Vector3(0, -0.75, 0), 8)
	flecha.material_override = Arte.mat(Color("#ff3a3a"), 0.4, 1.5)
	flecha.rotation.x = PI
	n.visible = false
	add_child(n)
	return n


func _actualizar_cocos(sim: Sim, arriba: float) -> void:
	var w := sim.w
	for i in cocos.size():
		var c: Node3D = cocos[i]
		c.visible = i < w.nuts.size()
		if c.visible:
			var n: Dictionary = w.nuts[i]
			c.position = C.p3(n.x, n.y, 0.3)
			c.rotation.z = n.rot
	for i in marcas.size():
		var mk: Node3D = marcas[i]
		mk.visible = i < w.warn.size() and fmod(t * 6.0, 1.0) < 0.7
		if i < w.warn.size():
			mk.position = Vector3(C.p3(w.warn[i].x, 0).x, arriba - 1.3, 0.8)


# ---------------- araña ----------------
func _arana(a: Dictionary) -> void:
	var n := Node3D.new()
	add_child(n)
	var cuerpo := Node3D.new()
	n.add_child(cuerpo)
	var abd := Arte.esfera(0.26, Color("#4a2a6a"), cuerpo, Vector3(0, 0.14, -0.05), 12)
	abd.scale = Vector3(1, 1.1, 0.9)
	Arte.esfera(0.06, Color("#ff5fa8"), cuerpo, Vector3(0, 0.2, 0.2), 6)
	Arte.esfera(0.17, Color("#2a1a3a"), cuerpo, Vector3(0, -0.14, 0.05), 10)
	for sx in [-1.0, 1.0]:
		var ojo := Arte.esfera(0.05, Color.WHITE, cuerpo, Vector3(sx * 0.07, -0.12, 0.19), 6)
		Arte.esfera(0.028, Color("#111111"), ojo, Vector3(0, -0.01, 0.03), 6)
	var patas := []
	for sx in [-1.0, 1.0]:
		for k in 4:
			var piv := Node3D.new()
			piv.position = Vector3(sx * 0.12, -0.05 + k * 0.06, 0.0)
			cuerpo.add_child(piv)
			var p := Arte.capsula(0.025, 0.5, Color("#2a1a3a"), piv, Vector3(sx * 0.22, 0.0, 0))
			p.rotation.z = PI / 2 - sx * 0.3
			piv.rotation.z = sx * (-0.5 + k * 0.33)
			patas.append(piv)
	var hilo := Arte.cilindro(0.012, 0.012, 1.0, Color(1, 1, 1, 0.7), n, Vector3.ZERO, 4)
	hilo.material_override = Arte.sin_luz(Color(1, 1, 1, 0.6))
	aranas.append({"n": n, "cuerpo": cuerpo, "hilo": hilo, "patas": patas, "a": a})


func _actualizar_aranas() -> void:
	for ar in aranas:
		var a: Dictionary = ar.a
		var p := C.p3(a.x, a.y, 0.3)
		ar.cuerpo.position = p
		ar.cuerpo.rotation.z = sin(t * 2.0 + a.ph) * 0.12
		var top := C.p3(a.x, a.y0 + a.amp + 600.0, 0.3)
		var largo := top.y - p.y
		ar.hilo.position = Vector3(p.x, p.y + largo / 2.0 + 0.2, p.z - 0.05)
		ar.hilo.scale = Vector3(1, largo, 1)
		for k in ar.patas.size():
			ar.patas[k].rotation.x = sin(t * 6.0 + k) * 0.25


# ---------------- tucán ----------------
func _tucan(b: Dictionary) -> void:
	var n := Node3D.new()
	add_child(n)
	var cuerpo := Arte.esfera(0.3, Color("#1c1c24"), n, Vector3.ZERO, 12)
	cuerpo.scale = Vector3(1.4, 0.9, 0.9)
	var pecho := Arte.esfera(0.2, Color("#fff2b0"), n, Vector3(0.2, 0.02, 0.12), 10)
	pecho.scale = Vector3(1, 1.1, 0.8)
	var cabeza := Arte.esfera(0.2, Color("#1c1c24"), n, Vector3(0.38, 0.12, 0), 10)
	Arte.esfera(0.075, Color("#4fc3f7"), cabeza, Vector3(0.06, 0.05, 0.14), 8)
	Arte.esfera(0.035, Color("#111111"), cabeza, Vector3(0.07, 0.05, 0.19), 6)
	# pico enorme naranja y amarillo
	var pico := Arte.cilindro(0.0, 0.14, 0.62, Color("#ff8a1a"), n, Vector3(0.82, 0.12, 0), 10)
	pico.rotation.z = -PI / 2
	pico.scale = Vector3(1, 1, 0.75)
	var punta := Arte.cilindro(0.0, 0.07, 0.2, Color("#e8302a"), n, Vector3(1.05, 0.12, 0), 8)
	punta.rotation.z = -PI / 2
	var cola := Arte.esfera(0.15, Color("#1c1c24"), n, Vector3(-0.48, -0.05, 0), 8)
	cola.scale = Vector3(1.6, 0.4, 0.8)
	var alas := []
	for z in [-1.0, 1.0]:
		var piv := Node3D.new()
		piv.position = Vector3(0, 0.15, z * 0.18)
		n.add_child(piv)
		var ala := Arte.esfera(0.3, Color("#24242e"), piv, Vector3(-0.05, 0, z * 0.22), 10)
		ala.scale = Vector3(1.0, 0.18, 0.9)
		alas.append(piv)
	# flecha roja de aviso en el borde por donde va a salir
	var flecha := Node3D.new()
	add_child(flecha)
	var palo := Arte.cilindro(0.09, 0.09, 0.6, Color("#ff3a3a"), flecha, Vector3(-0.3, 0, 0), 8)
	palo.rotation.z = PI / 2
	palo.material_override = Arte.mat(Color("#ff3a3a"), 0.4, 1.5)
	var cono := Arte.cilindro(0.0, 0.25, 0.4, Color("#ff3a3a"), flecha, Vector3(0.18, 0, 0), 8)
	cono.rotation.z = -PI / 2
	cono.material_override = Arte.mat(Color("#ff3a3a"), 0.4, 1.5)
	var l := Arte.letrero("!", Color("#ff3a3a"), 100)
	l.position = Vector3(0, 0.6, 0)
	flecha.add_child(l)
	flecha.visible = false
	n.visible = false
	n.scale = Vector3.ONE * 1.2
	tucanes.append({"n": n, "alas": alas, "flecha": flecha, "b": b})


func _actualizar_tucanes() -> void:
	for tc in tucanes:
		var b: Dictionary = tc.b
		tc.n.visible = b.st == 2
		if b.st == 2:
			tc.n.position = C.p3(b.x, b.y, 0.4)
			tc.n.rotation.y = 0.0 if b.dir > 0.0 else PI
			for k in tc.alas.size():
				tc.alas[k].rotation.x = sin(t * 30.0) * 0.8 * (1.0 if k == 0 else -1.0)
		tc.flecha.visible = b.st == 1 and fmod(t * 6.0, 1.0) < 0.7
		if b.st == 1:
			var x := C.CL - 8.0 if b.dir > 0.0 else C.CR + 8.0
			tc.flecha.position = C.p3(x, b.y, 0.9)
			tc.flecha.rotation.y = 0.0 if b.dir > 0.0 else PI


func actualizar(sim: Sim, dt: float, arriba: float) -> void:
	t += dt
	_actualizar_flores(sim)
	_actualizar_serpientes()
	_actualizar_cocos(sim, arriba)
	_actualizar_aranas()
	_actualizar_tucanes()
