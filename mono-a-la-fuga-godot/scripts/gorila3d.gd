class_name Gorila3D
extends Node3D
## Gruñón: el gorila que trepa detrás de Tico. Grande, gruñón y con los ojos rojos.

const PELO := Color("#231a20")
const PELO_CLARO := Color("#5a4b55")
const PIEL := Color("#5c4a55")

var cuerpo: Node3D
var cabeza: Node3D
var brazo_i: Node3D
var brazo_d: Node3D
var boca: MeshInstance3D
var luz: OmniLight3D
var estrellas: Node3D       # jefe: estrellitas de mareo
var roca_mano: MeshInstance3D
var vapor: CPUParticles3D   # jefe: humo de enfado por las orejas
var _t := 0.0


func _ready() -> void:
	cuerpo = Node3D.new()
	add_child(cuerpo)
	var torso := Arte.esfera(1.25, PELO, cuerpo, Vector3(0, -0.4, 0), 20)
	torso.scale = Vector3(1.25, 1.0, 0.85)
	var pecho := Arte.esfera(0.8, PIEL, cuerpo, Vector3(0, -0.25, 0.65), 16)
	pecho.scale = Vector3(1.2, 0.85, 0.5)
	for sx in [-1.0, 1.0]:
		var hombro := Arte.esfera(0.7, PELO, cuerpo, Vector3(sx * 1.25, 0.35, 0.0), 14)
		hombro.scale = Vector3(1.0, 0.85, 0.9)
	cabeza = Node3D.new()
	cabeza.position = Vector3(0, 0.75, 0.35)
	cuerpo.add_child(cabeza)
	var cr := Arte.esfera(0.75, PELO, cabeza, Vector3.ZERO, 18)
	cr.scale = Vector3(1.05, 0.95, 0.95)
	var cresta := Arte.esfera(0.45, PELO, cabeza, Vector3(0, 0.55, -0.1), 12)
	cresta.scale = Vector3(0.9, 0.8, 0.9)
	var cara := Arte.esfera(0.52, PIEL, cabeza, Vector3(0, -0.12, 0.42), 16)
	cara.scale = Vector3(1.2, 0.95, 0.65)
	var ceja := Arte.capsula(0.13, 1.05, Color("#2a2228"), cabeza, Vector3(0, 0.2, 0.68))
	ceja.rotation.z = PI / 2
	for sx in [-1.0, 1.0]:
		var ojo := Arte.esfera(0.1, Color("#ff3a2a"), cabeza, Vector3(sx * 0.24, 0.05, 0.78), 10)
		ojo.material_override = Arte.mat(Color("#ff3a2a"), 0.3, 3.0)
		Arte.esfera(0.045, Color("#2a0505"), ojo, Vector3(0, 0, 0.07), 8)
		var nariz := Arte.esfera(0.08, Color("#2a2228"), cabeza, Vector3(sx * 0.09, -0.12, 0.92), 8)
		nariz.scale = Vector3(1, 0.7, 0.6)
		var oreja := Arte.esfera(0.16, PIEL, cabeza, Vector3(sx * 0.74, 0.0, 0.0), 8)
		oreja.scale = Vector3(0.5, 1, 0.8)
	boca = Arte.esfera(0.28, Color("#4a0f14"), cabeza, Vector3(0, -0.38, 0.75), 12)
	boca.scale = Vector3(1.2, 0.2, 0.4)
	for sx in [-1.0, 1.0]:
		var diente := Arte.cilindro(0.0, 0.05, 0.14, Color("#fff6e0"), boca, Vector3(sx * 0.13, 0.1, 0.25), 6)
		diente.rotation.x = PI
	brazo_i = _brazo(-1.0)
	brazo_d = _brazo(1.0)
	luz = OmniLight3D.new()
	luz.light_color = Color("#ff4a3a")
	luz.light_energy = 0.8
	luz.omni_range = 6.0
	luz.position = Vector3(0, 1.4, 2.0)
	add_child(luz)
	estrellas = Node3D.new()
	estrellas.position = Vector3(0, 0.95, 0)
	cabeza.add_child(estrellas)
	for i in 4:
		var e := Arte.esfera(0.13, Color("#ffd23f"), estrellas, Vector3(cos(i * TAU / 4.0) * 0.8, 0, sin(i * TAU / 4.0) * 0.8), 8)
		e.material_override = Arte.mat(Color("#ffd23f"), 0.3, 3.0)
	estrellas.visible = false
	roca_mano = Arte.esfera(0.42, Color("#9a9ab0"), brazo_d, Vector3(0, 2.3, 0.1), 10)
	roca_mano.visible = false
	vapor = CPUParticles3D.new()
	vapor.amount = 16
	vapor.lifetime = 0.8
	vapor.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	vapor.emission_sphere_radius = 0.1
	vapor.direction = Vector3.UP
	vapor.spread = 25.0
	vapor.initial_velocity_min = 1.5
	vapor.initial_velocity_max = 2.5
	vapor.gravity = Vector3.ZERO
	var vm := SphereMesh.new()
	vm.radius = 0.12
	vm.height = 0.24
	vm.radial_segments = 6
	vm.rings = 3
	vm.material = Arte.sin_luz(Color(1, 1, 1, 0.6))
	vapor.mesh = vm
	var curva := Curve.new()
	curva.add_point(Vector2(0, 0.6))
	curva.add_point(Vector2(1, 1.6))
	vapor.scale_amount_curve = curva
	vapor.position = Vector3(0, 0.5, 0)
	vapor.emitting = false
	cabeza.add_child(vapor)


func _brazo(sx: float) -> Node3D:
	var piv := Node3D.new()
	piv.position = Vector3(sx * 1.45, 0.4, 0.15)
	cuerpo.add_child(piv)
	var b := Arte.capsula(0.38, 2.0, PELO, piv, Vector3(0, 0.85, 0))
	b.scale = Vector3(1, 1, 0.9)
	var mano := Arte.esfera(0.42, PIEL, piv, Vector3(0, 1.9, 0.05), 12)
	mano.scale = Vector3(1.0, 0.85, 0.8)
	for i in 3:
		var dedo := Arte.capsula(0.09, 0.3, PIEL, mano, Vector3((i - 1) * 0.2, 0.35, 0.1))
		dedo.rotation.x = -0.3
	return piv


## y_px: altura de Gruñón; mono_y: altura de Tico; rugir: 0..1
func actualizar(y_px: float, mono: Dictionary, rugir: float, comiendo: bool, dt: float) -> void:
	_t += dt
	var dist: float = mono.y - y_px
	var cerca := clampf(1.0 - (dist - 60.0) / 220.0, 0.0, 1.0)
	position = C.p3(C.W / 2.0, y_px - 120.0, -0.4)
	# trepa: los brazos suben por turnos y, cuando Tico está cerca, intenta agarrarlo
	var fase := _t * 7.0
	var obj := clampf((float(mono.x) - C.W / 2.0) / 150.0, -1.0, 1.0)
	brazo_i.rotation.z = lerpf(0.55 + sin(fase) * 0.35, 0.15 + maxf(0.0, -obj) * 0.25, cerca)
	brazo_d.rotation.z = lerpf(-0.55 + sin(fase + PI) * 0.35, -0.15 - maxf(0.0, obj) * 0.25, cerca)
	brazo_i.rotation.x = -0.3 * cerca
	brazo_d.rotation.x = -0.3 * cerca
	cuerpo.position.y = sin(fase * 2.0) * 0.08
	cuerpo.rotation.z = sin(fase) * 0.05
	cabeza.rotation.x = -0.25 - cerca * 0.15
	cabeza.rotation.y = obj * 0.25
	var abre := maxf(rugir, 0.6 if comiendo else 0.0)
	boca.scale = Vector3(1.2 + abre * 0.2, 0.2 + abre * 1.0, 0.4)
	if rugir > 0.0:
		cabeza.position.x = sin(_t * 60.0) * 0.05 * rugir
	luz.light_energy = 0.3 + cerca * 1.2 + rugir * 1.0


## Jefe: mareo tras un golpe, fase de enfado (0..2), brazo de lanzar y K.O.
func jefe(activo: bool, mareo: float, fase: int, lanza: float, ko: bool, dt: float) -> void:
	estrellas.visible = activo and (mareo > 0.0 or ko)
	roca_mano.visible = activo and lanza > 0.0 and not ko
	vapor.emitting = activo and fase >= 1 and not ko and mareo <= 0.0
	if not activo:
		rotation = Vector3.ZERO
		return
	if estrellas.visible:
		estrellas.rotation.y += dt * 6.0
		cabeza.rotation.z = sin(_t * 9.0) * 0.25
		cuerpo.rotation.z = sin(_t * 5.0) * 0.12
	else:
		cabeza.rotation.z = 0.0
	if roca_mano.visible:
		# brazo derecho arriba con la roca, listo para tirar
		brazo_d.rotation.z = -0.15 + sin(_t * 20.0) * 0.06
		brazo_d.rotation.x = -0.7
	if ko:
		rotation.z += dt * 5.0
		boca.scale = Vector3(1.0, 0.5, 0.4)
	else:
		rotation.z = 0.0
	# cuanto más enfadado, más brillan sus ojos
	luz.light_energy += fase * 0.8
