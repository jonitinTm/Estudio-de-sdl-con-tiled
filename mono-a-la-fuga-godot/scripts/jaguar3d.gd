class_name Jaguar3D
extends Node3D
## Manchas, el jaguar del mundo 2: ágil, con manchas y ojos verdes que brillan en la penumbra.

const PELO := Color("#e8932e")
const CLARO := Color("#ffe2b0")
const MANCHA := Color("#3a210f")

var cuerpo: Node3D
var cabeza: Node3D
var pata_i: Node3D
var pata_d: Node3D
var boca: MeshInstance3D
var cola: Array = []
var luz: OmniLight3D
var adornos: AdornosJefe
var _t := 0.0


func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	cuerpo = Node3D.new()
	add_child(cuerpo)
	var torso := Arte.esfera(1.0, PELO, cuerpo, Vector3(0, -0.6, 0), 20)
	torso.scale = Vector3(1.0, 1.35, 0.8)
	var panza := Arte.esfera(0.62, CLARO, cuerpo, Vector3(0, -0.6, 0.48), 14)
	panza.scale = Vector3(1.0, 1.4, 0.5)
	# manchas (rosetas) repartidas por delante del cuerpo
	for i in 22:
		var a := rng.randf_range(-1.3, 1.3)
		var h := rng.randf_range(-1.6, 0.6)
		var p := Vector3(sin(a) * 1.0, h - 0.6, cos(a) * 0.8)
		if absf(a) < 0.5 and h > -1.4:
			continue   # la panza va lisa
		var mm := Arte.esfera(rng.randf_range(0.09, 0.14), MANCHA, cuerpo, p, 6)
		mm.scale = Vector3(1, 1, 0.35)
		mm.look_at_from_position(p, p * 2.0, Vector3.UP)
	cabeza = Node3D.new()
	cabeza.position = Vector3(0, 0.75, 0.2)
	cuerpo.add_child(cabeza)
	var cr := Arte.esfera(0.62, PELO, cabeza, Vector3.ZERO, 18)
	cr.scale = Vector3(1.15, 0.95, 1.0)
	var hocico := Arte.esfera(0.34, CLARO, cabeza, Vector3(0, -0.2, 0.48), 14)
	hocico.scale = Vector3(1.25, 0.8, 0.75)
	var nariz := Arte.esfera(0.1, Color("#c2565e"), cabeza, Vector3(0, -0.06, 0.78), 8)
	nariz.scale = Vector3(1.3, 0.8, 0.8)
	for sx in [-1.0, 1.0]:
		var oreja := Arte.cilindro(0.0, 0.22, 0.32, PELO, cabeza, Vector3(sx * 0.42, 0.55, 0.0), 8)
		oreja.rotation.z = -sx * 0.4
		Arte.cilindro(0.0, 0.12, 0.2, Color("#ffb8a8"), oreja, Vector3(0, -0.02, 0.08), 6)
		var ojo := Arte.esfera(0.13, Color("#c8ff4a"), cabeza, Vector3(sx * 0.24, 0.12, 0.5), 10)
		ojo.material_override = Arte.mat(Color("#c8ff4a"), 0.3, 2.5)
		ojo.scale = Vector3(1.0, 0.8, 0.6)
		var pupila := Arte.esfera(0.06, Color("#111111"), ojo, Vector3(0, 0, 0.09), 6)
		pupila.scale = Vector3(0.45, 1.3, 1)
		for k in 3:
			var bigote := Arte.cilindro(0.008, 0.008, 0.55, Color("#fff8e8"), cabeza, Vector3(sx * 0.5, -0.22 + k * 0.05, 0.62), 4)
			bigote.rotation.z = PI / 2 + sx * (0.12 - k * 0.12)
		for k in 3:
			var mf := Arte.esfera(0.06, MANCHA, cabeza, Vector3(sx * (0.15 + k * 0.12), 0.42 - k * 0.04, 0.38), 6)
			mf.scale = Vector3(1, 1, 0.4)
	boca = Arte.esfera(0.2, Color("#5a1420"), cabeza, Vector3(0, -0.38, 0.6), 10)
	boca.scale = Vector3(1.2, 0.15, 0.5)
	for sx in [-1.0, 1.0]:
		var colmillo := Arte.cilindro(0.0, 0.045, 0.16, Color("#fffaf0"), boca, Vector3(sx * 0.1, 0.05, 0.25), 6)
		colmillo.rotation.x = PI
	pata_i = _pata(-1.0)
	pata_d = _pata(1.0)
	for k in 10:
		var b := Arte.esfera(0.16 - k * 0.008, PELO if k % 3 != 2 else MANCHA, self, Vector3.ZERO, 8)
		cola.append(b)
	luz = OmniLight3D.new()
	luz.light_color = Color("#c8ff4a")
	luz.light_energy = 0.4
	luz.omni_range = 5.0
	luz.position = Vector3(0, 1.4, 2.0)
	add_child(luz)
	adornos = AdornosJefe.poner(self, cabeza, pata_d, Vector3(0, 1.85, 0.1), false)
	adornos.mueve_mano = true


func _pata(sx: float) -> Node3D:
	var piv := Node3D.new()
	piv.position = Vector3(sx * 0.85, 0.05, 0.2)
	cuerpo.add_child(piv)
	Arte.capsula(0.26, 1.6, PELO, piv, Vector3(0, 0.7, 0))
	var mano := Arte.esfera(0.3, CLARO, piv, Vector3(0, 1.5, 0.05), 10)
	mano.scale = Vector3(1.0, 0.8, 0.9)
	for i in 3:
		var una := Arte.cilindro(0.0, 0.05, 0.18, Color("#fffaf0"), mano, Vector3((i - 1) * 0.13, 0.32, 0.12), 5)
		una.rotation.x = -0.3
	for i in 3:
		var mm := Arte.esfera(0.08, MANCHA, piv, Vector3(0.0, 0.3 + i * 0.35, 0.24), 6)
		mm.scale = Vector3(1, 1, 0.4)
	return piv


func actualizar(y_px: float, mono: Dictionary, rugir: float, comiendo: bool, dt: float) -> void:
	_t += dt
	var dist: float = mono.y - y_px
	var cerca := clampf(1.0 - (dist - 60.0) / 220.0, 0.0, 1.0)
	position = C.p3(C.W / 2.0, y_px - 110.0, -0.4)
	var fase := _t * 8.0
	var obj := clampf((float(mono.x) - C.W / 2.0) / 150.0, -1.0, 1.0)
	# trepa a zarpazos; si Tico está cerca, le lanza la zarpa
	pata_i.rotation.z = lerpf(0.5 + sin(fase) * 0.4, 0.1 + maxf(0.0, -obj) * 0.3, cerca)
	pata_d.rotation.z = lerpf(-0.5 + sin(fase + PI) * 0.4, -0.1 - maxf(0.0, obj) * 0.3, cerca)
	cuerpo.position.y = sin(fase * 2.0) * 0.1
	cuerpo.rotation.z = sin(fase) * 0.07
	cabeza.rotation.x = -0.3 - cerca * 0.15
	cabeza.rotation.y = obj * 0.3
	var abre := maxf(rugir, 0.6 if comiendo else 0.0)
	boca.scale = Vector3(1.2, 0.15 + abre * 1.1, 0.5)
	for k in cola.size():
		var u := float(k) / cola.size()
		cola[k].position = Vector3(sin(_t * 3.0 + u * 3.0) * (0.3 + u * 1.2) - 0.6 - u * 0.4, -1.9 - u * 1.4 + u * u * 1.2, -0.3 - u * 0.2)
	luz.light_energy = 0.3 + cerca * 1.5 + rugir


## Jefe: mareo, enfado, lanzar y K.O. (ver AdornosJefe)
func jefe(activo: bool, mareo: float, fase: int, lanza: float, ko: bool, dt: float) -> void:
	adornos.actualizar(activo, mareo, fase, lanza, ko, dt)
	if activo:
		luz.light_energy += fase * 0.6
