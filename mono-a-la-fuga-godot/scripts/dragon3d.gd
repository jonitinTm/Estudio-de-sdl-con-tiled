class_name Dragon3D
extends Node3D
## Ascuas, el dragón del volcán: rojo, con barriga amarilla, alas rosas, cuernos y cresta.
## Cuando carga fuego le brilla la boca; al recibir un golpe tiembla y se marea;
## con el K.O. se desinfla hasta quedarse en un dragoncito.

const ROJO := Color("#e8405a")
const ROJO_OSC := Color("#9a1a34")
const BARRIGA := Color("#ffd86a")

var cuerpo: Node3D
var cabeza: Node3D
var ala_i: Node3D
var ala_d: Node3D
var boca: MeshInstance3D
var brillo_boca: MeshInstance3D
var ojos: Array = []
var estrellas: Node3D
var cola: Array = []
var luz: OmniLight3D
var humo: CPUParticles3D
var _t := 0.0


func _ready() -> void:
	cuerpo = Node3D.new()
	add_child(cuerpo)
	var torso := Arte.esfera(1.15, ROJO, cuerpo, Vector3(0, -0.4, 0), 20)
	torso.scale = Vector3(1.0, 0.95, 0.85)
	var barriga := Arte.esfera(0.75, BARRIGA, cuerpo, Vector3(0, -0.55, 0.55), 16)
	barriga.scale = Vector3(0.95, 1.0, 0.5)
	for k in 4:
		var raya := Arte.cilindro(0.5 - absf(k - 1.5) * 0.08, 0.5 - absf(k - 1.5) * 0.08, 0.04, Color("#e0a830"), cuerpo, Vector3(0, -0.15 - k * 0.25, 0.86), 14)
		raya.rotation.x = PI / 2
		raya.scale = Vector3(1, 1, 0.25)
	for sx in [-1.0, 1.0]:
		var pata := Arte.esfera(0.3, ROJO, cuerpo, Vector3(sx * 0.55, -1.4, 0.3), 10)
		for k in 3:
			var una := Arte.cilindro(0.0, 0.05, 0.14, Color("#fff2d0"), pata, Vector3((k - 1) * 0.12, -0.2, 0.2), 5)
			una.rotation.x = PI + 0.5
	# cabeza
	cabeza = Node3D.new()
	cabeza.position = Vector3(0, 1.0, 0.25)
	cuerpo.add_child(cabeza)
	Arte.esfera(0.85, ROJO, cabeza, Vector3.ZERO, 18)
	var hocico := Arte.esfera(0.55, Color("#ff8a8a"), cabeza, Vector3(0, -0.35, 0.6), 14)
	hocico.scale = Vector3(1.05, 0.7, 0.8)
	for sx in [-1.0, 1.0]:
		Arte.esfera(0.07, Color("#5a0a18"), hocico, Vector3(sx * 0.18, 0.12, 0.48), 6)
		# cuernos curvos
		var cuerno := Arte.cilindro(0.0, 0.16, 0.75, Color("#fff2d0"), cabeza, Vector3(sx * 0.5, 0.75, -0.1), 8)
		cuerno.rotation.z = -sx * 0.6
		cuerno.rotation.x = -0.3
		var ojo := Arte.esfera(0.22, Color("#fffbd0"), cabeza, Vector3(sx * 0.33, 0.18, 0.66), 12)
		ojo.material_override = Arte.mat(Color("#ffe060"), 0.3, 1.5)
		var pupila := Arte.esfera(0.1, Color("#1a0a0a"), ojo, Vector3(0, 0, 0.16), 8)
		pupila.scale = Vector3(0.35, 1.0, 0.5)
		ojos.append(ojo)
		var ceja := Arte.capsula(0.06, 0.4, ROJO_OSC, cabeza, Vector3(sx * 0.33, 0.45, 0.72))
		ceja.rotation.z = PI / 2 - sx * 0.4
	# cresta de pinchos amarillos
	for k in 3:
		var p := Arte.cilindro(0.0, 0.15, 0.4, Color("#ffd23f"), cabeza, Vector3((k - 1) * 0.3, 0.85 - absf(k - 1) * 0.1, -0.2), 6)
		p.rotation.z = -(k - 1) * 0.3
	boca = Arte.esfera(0.35, Color("#7a1f2b"), cabeza, Vector3(0, -0.55, 0.78), 12)
	boca.scale = Vector3(1.0, 0.25, 0.4)
	for sx in [-1.0, 1.0]:
		var diente := Arte.cilindro(0.0, 0.05, 0.12, Color.WHITE, boca, Vector3(sx * 0.18, 0.3, 0.3), 5)
		diente.rotation.x = PI
	brillo_boca = Arte.esfera(0.6, Color(1.0, 0.7, 0.2, 0.5), cabeza, Vector3(0, -0.55, 0.9), 14)
	brillo_boca.material_override = Arte.mat(Color("#ffb020"), 0.3, 4.0)
	brillo_boca.visible = false
	ala_i = _ala(-1.0)
	ala_d = _ala(1.0)
	# cola con punta amarilla
	for k in 8:
		var u := float(k) / 8.0
		cola.append(Arte.esfera(0.32 - u * 0.2, ROJO, cuerpo, Vector3.ZERO, 10))
	var punta := Arte.cilindro(0.0, 0.25, 0.45, Color("#ffd23f"), cola[-1], Vector3(0, -0.3, 0), 6)
	punta.rotation.x = PI
	estrellas = Node3D.new()
	estrellas.position = Vector3(0, 1.2, 0)
	cabeza.add_child(estrellas)
	for i in 5:
		var e := Arte.esfera(0.15, Color("#ffd23f"), estrellas, Vector3(cos(i * TAU / 5.0) * 1.0, 0, sin(i * TAU / 5.0) * 1.0), 8)
		e.material_override = Arte.mat(Color("#ffd23f"), 0.3, 3.0)
	estrellas.visible = false
	humo = CPUParticles3D.new()
	humo.amount = 10
	humo.lifetime = 1.0
	humo.direction = Vector3.UP
	humo.spread = 20.0
	humo.initial_velocity_min = 0.6
	humo.initial_velocity_max = 1.2
	humo.gravity = Vector3(0, 0.5, 0)
	var hm := SphereMesh.new()
	hm.radius = 0.1
	hm.height = 0.2
	hm.radial_segments = 6
	hm.rings = 3
	hm.material = Arte.sin_luz(Color(0.4, 0.35, 0.35, 0.45))
	humo.mesh = hm
	humo.position = Vector3(0, 0.0, 0.5)
	hocico.add_child(humo)
	luz = OmniLight3D.new()
	luz.light_color = Color("#ff8a3a")
	luz.light_energy = 1.5
	luz.omni_range = 9.0
	luz.position = Vector3(0, -0.5, 2.5)
	add_child(luz)


func _ala(sx: float) -> Node3D:
	var piv := Node3D.new()
	piv.position = Vector3(sx * 0.9, 0.3, -0.3)
	cuerpo.add_child(piv)
	# hueso del ala y membrana rosa en varios gajos
	var hueso := Arte.capsula(0.1, 2.4, ROJO_OSC, piv, Vector3(sx * 1.1, 0.6, 0))
	hueso.rotation.z = -sx * 1.05
	for k in 4:
		var g := Arte.esfera(0.75 - k * 0.1, Color("#ff7a9a"), piv, Vector3(sx * (0.6 + k * 0.5), 0.35 - k * 0.12, -0.05), 10)
		g.scale = Vector3(0.8, 1.2, 0.12)
	return piv


## d: el estado del dragón (run.dr); mareo y ko del combate
func actualizar(d: Dictionary, mareo: bool, ko: bool, dt: float) -> void:
	_t += dt
	position = C.p3(d.x, d.y, -0.6) + (Vector3(sin(_t * 80.0) * 0.08, 0, 0) if d.golpe > 0.0 else Vector3.ZERO)
	scale = Vector3.ONE * d.enc
	var aleteo := sin(_t * 9.0)
	ala_i.rotation.z = aleteo * 0.45 + 0.1
	ala_d.rotation.z = -aleteo * 0.45 - 0.1
	cuerpo.position.y = -aleteo * 0.12
	var carga: float = 0.0
	if d.carga > 0.0:
		carga = 1.0 - clampf(d.carga / 0.9, 0.0, 1.0)
	boca.scale = Vector3(1.0, 0.25 + carga * 0.8, 0.4)
	brillo_boca.visible = carga > 0.0 and not ko
	if brillo_boca.visible:
		brillo_boca.scale = Vector3.ONE * (0.6 + carga * 0.6 + sin(_t * 30.0) * 0.05)
	estrellas.visible = mareo or ko
	if estrellas.visible:
		estrellas.rotation.y += dt * 6.0
		cabeza.rotation.z = sin(_t * 9.0) * 0.2
	else:
		cabeza.rotation.z = 0.0
	cabeza.rotation.x = 0.3 + carga * 0.2
	for o in ojos:
		o.scale = Vector3(1, 0.3 if ko else 1.0, 1)
	for k in cola.size():
		var u := float(k) / cola.size()
		cola[k].position = Vector3(0.4 + u * 1.3 + sin(_t * 3.0 + u * 3.0) * 0.3 * u, -1.2 - u * 1.4 + u * u * 0.8, -0.4)
	humo.emitting = not ko
	luz.light_energy = 1.2 + carga * 2.5
