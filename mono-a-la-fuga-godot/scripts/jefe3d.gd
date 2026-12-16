class_name Jefe3D
extends Node3D
## Lo que se ve en la pelea contra un jefe: cocos bomba, cocos lanzados, rocas y franjas rojas.
## La franja roja avisa del carril por el que subirá la roca.

var bombas: Array = []       # {n, chispa, b}
var tiros: Array = []        # pool de cocos volando
var rocas: Array = []        # pool de rocas {n, estela}
var avisos: Array = []       # pool de franjas {n, franja, marca}
var t := 0.0


func construir(w: Mundo) -> void:
	for c in get_children():
		c.queue_free()
	bombas.clear()
	tiros.clear()
	rocas.clear()
	avisos.clear()
	if not C.es_jefe(w.lvl):
		return
	for b in w.bombas:
		var n := _coco_bomba(true)
		n.position = C.p3(b.x, b.y, 0.35)
		bombas.append({"n": n, "b": b})
	for i in 4:
		var n := _coco_bomba(false)
		n.visible = false
		tiros.append(n)
	var pina: bool = C.JEFES[w.lvl].get("proyectil", "roca") == "pina"
	for i in 8:
		rocas.append(_pina() if pina else _roca())
	for i in 3:
		avisos.append(_aviso())


func _coco_bomba(cartel: bool) -> Node3D:
	var n := Node3D.new()
	add_child(n)
	var c := Arte.esfera(0.34, Color("#8a5428"), n, Vector3.ZERO, 16)
	c.material_override = Arte.mat(Color("#8a5428"), 0.6)
	for k in 3:
		var a := k * TAU / 3.0
		Arte.esfera(0.05, Color("#2e1a0c"), n, Vector3(cos(a) * 0.1, 0.1, 0.3 + sin(a) * 0.04), 6)
	var mecha := Arte.cilindro(0.025, 0.035, 0.3, Color("#3a2a1a"), n, Vector3(0.12, 0.4, 0), 6)
	mecha.rotation.z = -0.4
	var chispa := Arte.esfera(0.09, Color("#ffd23f"), n, Vector3(0.2, 0.56, 0), 8)
	chispa.material_override = Arte.mat(Color("#ffb020"), 0.3, 6.0)
	n.set_meta("chispa", chispa)
	# halo naranja que se ve de lejos
	var halo := Arte.esfera(0.62, Color(1.0, 0.55, 0.15, 0.22), n, Vector3.ZERO, 14)
	halo.material_override = Arte.sin_luz(Color(1.0, 0.55, 0.15, 0.22))
	if cartel:
		var l := Arte.letrero("¡COCO BOMBA!", Color("#ffb020"), 40)
		l.position = Vector3(0, -0.75, 0.2)
		n.add_child(l)
	return n


func _roca() -> Node3D:
	var n := Node3D.new()
	add_child(n)
	var r := Arte.esfera(0.36, Color("#9a9ab0"), n, Vector3.ZERO, 10)
	r.scale = Vector3(1.1, 0.9, 1.0)
	for k in 3:
		var a := k * 2.1
		var p := Arte.esfera(0.16, Color("#7a7a90"), n, Vector3(cos(a) * 0.26, sin(a) * 0.22, 0.12), 8)
		p.scale = Vector3(1, 0.7, 0.8)
	# estela: bolas que se desvanecen debajo
	for k in range(1, 5):
		var e := Arte.esfera(0.3 - k * 0.04, Color(0.8, 0.8, 0.9, 0.3 / k), n, Vector3(0, -k * 0.32, -0.05), 8)
		e.material_override = Arte.sin_luz(Color(0.8, 0.8, 0.9, 0.35 / k))
		e.set_meta("estela", true)
	n.visible = false
	return n


## Piña de Doña Pluma: escamas marrones y estela
func _pina() -> Node3D:
	var n := Node3D.new()
	add_child(n)
	var cuerpo := Node3D.new()
	n.add_child(cuerpo)
	var p := Arte.esfera(0.3, Color("#a86a36"), cuerpo, Vector3.ZERO, 10)
	p.scale = Vector3(0.85, 1.3, 0.85)
	for k in 5:
		var esc := Arte.esfera(0.27 - absf(k - 2) * 0.04, Color("#6a3e1c"), cuerpo, Vector3(0, 0.3 - k * 0.15, 0.14), 8)
		esc.scale = Vector3(1.0, 0.3, 0.6)
	for k in range(1, 5):
		var e := Arte.esfera(0.26 - k * 0.04, Color(0.85, 0.75, 0.6, 0.3 / k), n, Vector3(0, -k * 0.32, -0.05), 8)
		e.material_override = Arte.sin_luz(Color(0.85, 0.75, 0.6, 0.35 / k))
	n.visible = false
	return n


func _aviso() -> Node3D:
	var n := Node3D.new()
	add_child(n)
	var caja := BoxMesh.new()
	caja.size = Vector3(1.1, 1.0, 0.05)
	var f := Arte.malla(caja, Arte.sin_luz(Color(1.0, 0.2, 0.25, 0.25)), n)
	f.material_override = f.material_override.duplicate()
	n.set_meta("franja", f)
	var l := Arte.letrero("!", Color.WHITE, 120)
	var fondo := Arte.esfera(0.45, Color("#ff3b4b"), l, Vector3(0, 0, -0.05), 14)
	fondo.material_override = Arte.mat(Color("#ff3b4b"), 0.4, 1.5)
	fondo.scale = Vector3(1, 1, 0.3)
	n.add_child(l)
	n.set_meta("marca", l)
	n.visible = false
	return n


func actualizar(sim: Sim, dt: float, cam_y: float, arriba: float) -> void:
	if bombas.is_empty() and rocas.is_empty():
		return
	t += dt
	var w := sim.w
	var cerca_px := cam_y / C.K
	for b in bombas:
		var n: Node3D = b.n
		n.visible = not b.b.got and absf(b.b.y - cerca_px) < 800.0
		if n.visible:
			n.position.y = b.b.y * C.K + sin(t * 4.0 + b.b.y) * 0.08
			n.rotation.z = sin(t * 3.0 + b.b.x) * 0.2
			var ch: MeshInstance3D = n.get_meta("chispa")
			ch.scale = Vector3.ONE * (0.7 + randf() * 0.7)
	for i in tiros.size():
		var n: Node3D = tiros[i]
		n.visible = i < w.tiros.size()
		if n.visible:
			var tr: Dictionary = w.tiros[i]
			n.position = C.p3(tr.x, tr.y, 0.6)
			n.rotation.z += dt * 14.0
			var ch: MeshInstance3D = n.get_meta("chispa")
			ch.scale = Vector3.ONE * (0.8 + randf() * 1.0)
	for i in rocas.size():
		var n: Node3D = rocas[i]
		n.visible = i < w.rocas.size()
		if n.visible:
			var r: Dictionary = w.rocas[i]
			n.position = C.p3(r.x, r.y, 0.4)
			n.get_child(0).rotation.z = r.rot
	var bajo := cam_y - (arriba - cam_y)
	for i in avisos.size():
		var n: Node3D = avisos[i]
		n.visible = i < w.avisos_r.size()
		if not n.visible:
			continue
		var a: Dictionary = w.avisos_r[i]
		var alto := arriba - bajo + 2.0
		n.position = Vector3(C.p3(a.x, 0).x, (arriba + bajo) / 2.0, 0.5)
		var f: MeshInstance3D = n.get_meta("franja")
		f.scale = Vector3(1, alto, 1)
		# parpadea más rápido cuanto menos falta
		var urg := 1.0 - clampf(a.t / a.t0, 0.0, 1.0)
		var al := 0.16 + 0.16 * (0.5 + 0.5 * sin(t * (12.0 + urg * 30.0)))
		(f.material_override as StandardMaterial3D).albedo_color = Color(1.0, 0.2, 0.25, al)
		var mk: Label3D = n.get_meta("marca")
		mk.position = Vector3(0, -(arriba - bajo) / 2.0 + 1.4, 0.3)
		mk.scale = Vector3.ONE * (1.0 + urg * 0.4)
