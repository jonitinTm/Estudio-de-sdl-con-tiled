class_name AdornosJefe
extends Node3D
## Lo que lleva encima un perseguidor cuando es jefe: estrellitas de mareo, humo de enfado,
## el proyectil en la mano antes de tirarlo y la vuelta de campana del K.O.
## Lo usan Manchas y Doña Pluma (Gruñón tiene los suyos en gorila3d.gd).

var dueno: Node3D
var cabeza: Node3D
var mano: Node3D
var estrellas: Node3D
var proyectil: Node3D
var vapor: CPUParticles3D
var mueve_mano := true
var _t := 0.0


static func poner(dueno_: Node3D, cabeza_: Node3D, mano_: Node3D, punta: Vector3, pina: bool) -> AdornosJefe:
	var a := AdornosJefe.new()
	a.dueno = dueno_
	a.cabeza = cabeza_
	a.mano = mano_
	dueno_.add_child(a)
	a.estrellas = Node3D.new()
	a.estrellas.position = Vector3(0, 1.0, 0)
	cabeza_.add_child(a.estrellas)
	for i in 4:
		var e := Arte.esfera(0.13, Color("#ffd23f"), a.estrellas, Vector3(cos(i * TAU / 4.0) * 0.85, 0, sin(i * TAU / 4.0) * 0.85), 8)
		e.material_override = Arte.mat(Color("#ffd23f"), 0.3, 3.0)
	a.estrellas.visible = false
	a.proyectil = Node3D.new()
	a.proyectil.position = punta
	mano_.add_child(a.proyectil)
	if pina:
		var p := Arte.esfera(0.3, Color("#9a6232"), a.proyectil, Vector3.ZERO, 10)
		p.scale = Vector3(0.85, 1.25, 0.85)
		for k in 4:
			var esc := Arte.esfera(0.27 - k * 0.04, Color("#6a3e1c"), a.proyectil, Vector3(0, 0.25 - k * 0.18, 0.12), 8)
			esc.scale = Vector3(1.0, 0.35, 0.6)
	else:
		Arte.esfera(0.4, Color("#9a9ab0"), a.proyectil, Vector3.ZERO, 10)
	a.proyectil.visible = false
	a.vapor = CPUParticles3D.new()
	a.vapor.amount = 16
	a.vapor.lifetime = 0.8
	a.vapor.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	a.vapor.emission_sphere_radius = 0.1
	a.vapor.direction = Vector3.UP
	a.vapor.spread = 25.0
	a.vapor.initial_velocity_min = 1.5
	a.vapor.initial_velocity_max = 2.5
	a.vapor.gravity = Vector3.ZERO
	var vm := SphereMesh.new()
	vm.radius = 0.12
	vm.height = 0.24
	vm.radial_segments = 6
	vm.rings = 3
	vm.material = Arte.sin_luz(Color(1, 1, 1, 0.6))
	a.vapor.mesh = vm
	var curva := Curve.new()
	curva.add_point(Vector2(0, 0.6))
	curva.add_point(Vector2(1, 1.6))
	a.vapor.scale_amount_curve = curva
	a.vapor.position = Vector3(0, 0.7, 0)
	a.vapor.emitting = false
	cabeza_.add_child(a.vapor)
	return a


## Igual que Gorila3D.jefe: se llama después de actualizar al perseguidor.
func actualizar(activo: bool, mareo: float, fase: int, lanza: float, ko: bool, dt: float) -> void:
	_t += dt
	estrellas.visible = activo and (mareo > 0.0 or ko)
	proyectil.visible = activo and lanza > 0.0 and not ko
	vapor.emitting = activo and fase >= 1 and not ko and mareo <= 0.0
	if not activo:
		dueno.rotation = Vector3.ZERO
		return
	if estrellas.visible:
		estrellas.rotation.y += dt * 6.0
		cabeza.rotation.z = sin(_t * 9.0) * 0.25
	else:
		cabeza.rotation.z = 0.0
	if proyectil.visible and mueve_mano:
		mano.rotation.z = -0.15 + sin(_t * 20.0) * 0.06
		mano.rotation.x = -0.7
	elif mueve_mano:
		mano.rotation.x = 0.0
	if ko:
		dueno.rotation.z += dt * 5.0
	else:
		dueno.rotation.z = 0.0
