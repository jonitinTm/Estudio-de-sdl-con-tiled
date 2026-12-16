class_name Buho3D
extends Node3D
## Doña Pluma, la lechuza del mundo 3: vuela detrás de Tico batiendo las alas,
## con ojos enormes y amarillos que brillan en la noche y un gorro de dormir.

const PLUMA := Color("#8a6a9a")
const PLUMA_OSC := Color("#5a4370")
const PECHO := Color("#e8d6c0")

var cuerpo: Node3D
var cabeza: Node3D
var ala_i: Node3D
var ala_d: Node3D
var pico: MeshInstance3D
var parpados: Array = []
var luz: OmniLight3D
var adornos: AdornosJefe
var _t := 0.0


func _ready() -> void:
	cuerpo = Node3D.new()
	add_child(cuerpo)
	var torso := Arte.esfera(1.15, PLUMA, cuerpo, Vector3(0, -0.5, 0), 20)
	torso.scale = Vector3(1.0, 1.25, 0.85)
	var pecho := Arte.esfera(0.8, PECHO, cuerpo, Vector3(0, -0.6, 0.55), 16)
	pecho.scale = Vector3(1.0, 1.3, 0.45)
	# plumitas en V del pecho
	for f in 3:
		for c in 3:
			var p := Arte.esfera(0.08, Color("#b89a80"), cuerpo, Vector3((c - 1) * 0.3, -0.25 - f * 0.35, 0.92 - absf(c - 1) * 0.08), 6)
			p.scale = Vector3(1.4, 0.6, 0.5)
	cabeza = Node3D.new()
	cabeza.position = Vector3(0, 0.85, 0.15)
	cuerpo.add_child(cabeza)
	var cr := Arte.esfera(0.95, PLUMA, cabeza, Vector3.ZERO, 18)
	cr.scale = Vector3(1.15, 0.95, 0.9)
	# disco facial claro con dos ojos enormes
	for sx in [-1.0, 1.0]:
		var disco := Arte.esfera(0.42, PECHO, cabeza, Vector3(sx * 0.38, 0.0, 0.62), 14)
		disco.scale = Vector3(1, 1, 0.4)
		var ojo := Arte.esfera(0.27, Color("#ffd23f"), cabeza, Vector3(sx * 0.38, 0.02, 0.78), 14)
		ojo.material_override = Arte.mat(Color("#ffd23f"), 0.3, 2.5)
		Arte.esfera(0.13, Color("#1a1020"), ojo, Vector3(0, 0, 0.2), 10)
		Arte.esfera(0.04, Color.WHITE, ojo, Vector3(0.06, 0.07, 0.29), 6)
		var parp := Arte.esfera(0.29, PLUMA_OSC, cabeza, Vector3(sx * 0.38, 0.1, 0.77), 12)
		parp.scale = Vector3(1, 0.05, 0.6)
		parpados.append(parp)
		# penachos de las orejas
		var pen := Arte.cilindro(0.0, 0.2, 0.55, PLUMA_OSC, cabeza, Vector3(sx * 0.7, 0.85, 0.0), 6)
		pen.rotation.z = -sx * 0.45
	# ceño fruncido
	for sx in [-1.0, 1.0]:
		var ceja := Arte.capsula(0.06, 0.55, PLUMA_OSC, cabeza, Vector3(sx * 0.36, 0.36, 0.85))
		ceja.rotation.z = PI / 2 + sx * 0.35
	pico = Arte.cilindro(0.0, 0.14, 0.32, Color("#ffa53a"), cabeza, Vector3(0, -0.26, 0.92), 8)
	pico.rotation.x = PI + 0.5
	# gorro de dormir (la despertaste con el tambor)
	var gorro := Arte.cilindro(0.0, 0.62, 1.1, Color("#4fa3e8"), cabeza, Vector3(0.2, 0.95, -0.1), 12)
	gorro.rotation.z = -0.5
	Arte.esfera(0.65, Color("#e8f4ff"), cabeza, Vector3(0, 0.6, -0.1), 12).scale = Vector3(1, 0.25, 1)
	Arte.esfera(0.18, Color("#e8f4ff"), cabeza, Vector3(0.68, 1.36, -0.1), 8)
	ala_i = _ala(-1.0)
	ala_d = _ala(1.0)
	# patas con garras
	for sx in [-1.0, 1.0]:
		var pata := Arte.capsula(0.12, 0.5, Color("#ffa53a"), cuerpo, Vector3(sx * 0.4, -1.95, 0.25))
		for k in 3:
			var g := Arte.cilindro(0.0, 0.05, 0.2, Color("#3a2a20"), pata, Vector3((k - 1) * 0.1, -0.3, 0.08), 5)
			g.rotation.x = PI
	luz = OmniLight3D.new()
	luz.light_color = Color("#ffe07a")
	luz.light_energy = 0.8
	luz.omni_range = 6.0
	luz.position = Vector3(0, 1.4, 2.0)
	add_child(luz)
	adornos = AdornosJefe.poner(self, cabeza, ala_d, Vector3(1.75, -0.1, 0.25), true)
	adornos.mueve_mano = false


func _ala(sx: float) -> Node3D:
	var piv := Node3D.new()
	piv.position = Vector3(sx * 0.95, 0.1, -0.1)
	cuerpo.add_child(piv)
	for k in 4:
		var p := Arte.esfera(0.55 - k * 0.08, PLUMA_OSC if k % 2 else PLUMA, piv, Vector3(sx * (0.45 + k * 0.42), 0.05 - k * 0.12, 0), 10)
		p.scale = Vector3(1.3, 0.45, 0.6)
	return piv


func actualizar(y_px: float, mono: Dictionary, rugir: float, comiendo: bool, dt: float) -> void:
	_t += dt
	var dist: float = mono.y - y_px
	var cerca := clampf(1.0 - (dist - 60.0) / 220.0, 0.0, 1.0)
	position = C.p3(C.W / 2.0, y_px - 110.0, -0.4)
	var obj := clampf((float(mono.x) - C.W / 2.0) / 150.0, -1.0, 1.0)
	# vuela batiendo las alas; cerca de Tico abre las garras
	var aleteo := sin(_t * (9.0 + cerca * 4.0))
	ala_i.rotation.z = -aleteo * 0.7 - 0.1
	ala_d.rotation.z = aleteo * 0.7 + 0.1
	cuerpo.position.y = -aleteo * 0.15
	cuerpo.position.x = obj * 0.6
	cuerpo.rotation.z = -obj * 0.12
	cabeza.rotation.x = -0.25 - cerca * 0.1
	cabeza.rotation.y = obj * 0.35
	# parpadea de vez en cuando; muy abiertos al ulular
	var parp := 1.0 if fmod(_t, 3.1) < 0.12 else 0.05
	if rugir > 0.0 or comiendo:
		parp = 0.05
	for p in parpados:
		p.scale = Vector3(1, parp, 0.6)
	var abre := maxf(rugir, 0.6 if comiendo else 0.0)
	pico.scale = Vector3(1, 1, 1) * (1.0 + abre * 0.4)
	if rugir > 0.0:
		cabeza.position.x = sin(_t * 50.0) * 0.05 * rugir
	luz.light_energy = 0.4 + cerca * 1.4 + rugir


## Jefe: mareo, enfado, lanzar y K.O. (ver AdornosJefe)
func jefe(activo: bool, mareo: float, fase: int, lanza: float, ko: bool, dt: float) -> void:
	adornos.actualizar(activo, mareo, fase, lanza, ko, dt)
	if activo:
		luz.light_energy += fase * 0.6
