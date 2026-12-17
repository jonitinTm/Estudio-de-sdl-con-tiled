class_name Vista
extends Node3D
## Todo lo que se ve: la selva en 3D, Tico, Gruñón, bichos, monedas, cámara y efectos.
## Lee el estado de la simulación (Sim) y lo dibuja; no cambia nada del juego.

const TRONCO_R := 0.85
## Ambiente de cada mundo: mundo 1 de día; mundo 2, la selva profunda al atardecer
const TEMAS := [
	{"cielo": ["#0f7fe0", "#9fe4ff", "#b8ecc0", "#2d6b3a"], "niebla": ["#8fd0e8", "#e8d890"], "sol": ["#fff4d8", "#ffe0a0"],
		"roca": "#9a6440", "hierba": "#4fb836", "sol_e": 1.75, "amb": 0.7, "abierto": true, "niebla_d": 0.005,
		"sol_rot": Vector3(-38, -32, 0), "hojas": ["#3f9a32", "#57b83a", "#2f7d2a", "#74c947"],
		"capas": [["#3a2414", "#1f6a26"], ["#2c3f2a", "#2a7a3a"], ["#36584a", "#468a5e"]], "polen": "#fff7a8", "flores": false},
	{"cielo": ["#2b1f5c", "#ff9a5a", "#d08a6a", "#3a2a40"], "niebla": ["#6f5a80", "#d98a66"], "sol": ["#ffc08a", "#ff8a5a"],
		"sol_rot": Vector3(-22, -50, 0), "hojas": ["#2a7a5a", "#3d9a62", "#1f5f48", "#57b070"],
		"capas": [["#2a1a12", "#1d5a3a"], ["#2a2a3a", "#2f6a50"], ["#40384f", "#5a6f7a"]], "polen": "#c8ff6a", "flores": true},
	# mundo 3: la noche, con luna llena, luciérnagas y setas que brillan en azul
	{"cielo": ["#070b2a", "#2c3c86", "#1c2a52", "#0a1222"], "niebla": ["#1c2a44", "#2a3460"], "sol": ["#dce4ff", "#e8ecff"],
		"sol_rot": Vector3(-40, 25, 0), "hojas": ["#2f8a5a", "#3fa06a", "#24704e", "#5ab87a"],
		"capas": [["#1c1626", "#1d4a3a"], ["#1a2240", "#22484a"], ["#222c50", "#30466a"]], "polen": "#e4ff5a", "flores": true,
		"brillo": "#5ae0ff", "luna": true, "sol_e": 1.25, "amb": 0.6},
	# el volcán de Ascuas: cielo rojo y naranja, ceniza y brasas que suben
	{"cielo": ["#3a0e1a", "#ff7a3a", "#c0502a", "#2a0e0a"], "niebla": ["#8a3a2a", "#ffa05a"], "sol": ["#ffb070", "#ffd08a"],
		"sol_rot": Vector3(-30, 30, 0), "hojas": ["#4a8a2a", "#6aa83a", "#3a6a24", "#8ab84a"],
		"capas": [["#2a1210", "#3a2a1a"], ["#3a1a16", "#5a3a22"], ["#5a2a22", "#8a4a2a"]], "polen": "#ffa040", "flores": false,
		"sol_e": 1.4, "amb": 0.6, "brasas": true},
]
var HOJAS: Array = []
var tema: Dictionary = TEMAS[0]

var cam: Camera3D
var sol: DirectionalLight3D
var env: Environment
var mono: Mono3D
var gorila: Gorila3D
var jaguar: Jaguar3D
var buho: Buho3D
var luna: Node3D
var perseguidor: Node3D
var tienda := false          # en la tienda la cámara enseña a Tico de cerca
var amigos := false          # contra el dragón, los tres amigos ayudan desde abajo
var bichos: Bichos3D
var jefe: Jefe3D
var arriba := 0.0          # altura (m) del borde de arriba de la pantalla
var nivel: Node3D           # todo lo del nivel actual (se borra al cambiar)
var capa: Node3D            # trozo de selva que se está construyendo (en el infinito, uno por tramo nuevo)
var bloques: Array = []     # trozos construidos {n, y1} (el infinito borra los de abajo)
var hecho_top := 0.0        # hasta dónde está construida la selva (px)
var fondo_top := 0.0        # hasta dónde llega el fondo (m)
var fondos: Array = []      # trozos de fondo {n, y1} (m)
var vista_pod := {"coins": 0, "wasps": 0}
var zona := -1              # infinito: zona de altura dibujada
var sin_copa: Array = []    # infinito: troncos que llegaban arriba del todo (quizá siguen) [s, g]
var _rng := RandomNumberGenerator.new()
var fondo: Node3D
var monedas: Array = []      # MeshInstance3D por moneda (mismo índice que w.coins)
var avispas: Array = []
var setas: Array = []
var lianas: Array = []       # {nodo, anillo, h}
var banderas: Array = []
var avisos: Array = []       # anillos rojos de la ayuda automática
var carteles: Array = []
var polen: CPUParticles3D
var burbujas: CPUParticles3D
var cam_y := 0.0
var cam_x := 0.0
var zoom := 1.0
var temblor := 0.0
var t := 0.0
var _malla_moneda: CylinderMesh
var _mat_moneda: StandardMaterial3D


func _ready() -> void:
	_entorno()
	mono = Mono3D.new()
	add_child(mono)
	gorila = Gorila3D.new()
	add_child(gorila)
	jaguar = Jaguar3D.new()
	add_child(jaguar)
	buho = Buho3D.new()
	add_child(buho)
	perseguidor = gorila
	bichos = Bichos3D.new()
	add_child(bichos)
	jefe = Jefe3D.new()
	add_child(jefe)
	_malla_moneda = CylinderMesh.new()
	_malla_moneda.top_radius = 0.25
	_malla_moneda.bottom_radius = 0.25
	_malla_moneda.height = 0.07
	_malla_moneda.radial_segments = 16
	_mat_moneda = Arte.mat(Color("#ffc928"), 0.3, 0.35, 0.6)


func _entorno() -> void:
	var we := WorldEnvironment.new()
	env = Environment.new()
	var cielo := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color("#1479a6")
	sm.sky_horizon_color = Color("#8fd3b0")
	sm.ground_horizon_color = Color("#8fcf9a")
	sm.ground_bottom_color = Color("#2d6b3a")
	sm.sun_angle_max = 20.0
	cielo.sky_material = sm
	env.sky = cielo
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.55
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.05
	env.fog_enabled = true
	env.fog_light_color = Color("#5fa585")
	env.fog_density = 0.011
	env.fog_sky_affect = 0.2
	env.glow_enabled = true
	env.glow_intensity = 0.6
	env.glow_bloom = 0.05
	we.environment = env
	add_child(we)
	sol = DirectionalLight3D.new()
	sol.light_color = Color("#fff1cf")
	sol.light_energy = 1.5
	sol.rotation_degrees = Vector3(-38, -32, 0)
	sol.shadow_enabled = true
	sol.directional_shadow_max_distance = 24.0
	sol.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	add_child(sol)
	cam = Camera3D.new()
	cam.keep_aspect = Camera3D.KEEP_WIDTH
	cam.fov = 51.0
	cam.near = 0.1
	cam.far = 120.0
	add_child(cam)
	# polen y luciérnagas alrededor de la cámara
	polen = CPUParticles3D.new()
	polen.amount = 46
	polen.lifetime = 7.0
	polen.preprocess = 7.0
	polen.local_coords = false
	polen.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	polen.emission_box_extents = Vector3(6, 9, 3)
	polen.direction = Vector3(0.3, 1, 0)
	polen.spread = 40.0
	polen.gravity = Vector3.ZERO
	polen.initial_velocity_min = 0.1
	polen.initial_velocity_max = 0.4
	var pm := SphereMesh.new()
	pm.radius = 0.03
	pm.height = 0.06
	pm.radial_segments = 4
	pm.rings = 2
	var pmat := StandardMaterial3D.new()
	pmat.albedo_color = Color("#fff7a8")
	pmat.emission_enabled = true
	pmat.emission = Color("#fff7a8")
	pmat.emission_energy_multiplier = 2.5
	pm.material = pmat
	polen.mesh = pm
	polen.position = Vector3(0, 0, -1)
	cam.add_child(polen)
	# burbujas grandes que suben despacio por detrás del juego
	burbujas = CPUParticles3D.new()
	burbujas.amount = 9
	burbujas.lifetime = 14.0
	burbujas.preprocess = 14.0
	burbujas.local_coords = false
	burbujas.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	burbujas.emission_box_extents = Vector3(9, 10, 2.5)
	burbujas.direction = Vector3(0, 1, 0)
	burbujas.spread = 15.0
	burbujas.gravity = Vector3.ZERO
	burbujas.initial_velocity_min = 0.25
	burbujas.initial_velocity_max = 0.6
	burbujas.scale_amount_min = 0.6
	burbujas.scale_amount_max = 1.4
	var bm := SphereMesh.new()
	bm.radius = 0.45
	bm.height = 0.9
	bm.radial_segments = 16
	bm.rings = 8
	var bmat := StandardMaterial3D.new()
	bmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	bmat.albedo_color = Color(0.75, 0.9, 1.0, 0.18)
	bmat.roughness = 0.05
	bmat.metallic_specular = 1.0
	bmat.rim_enabled = true
	bmat.rim = 1.0
	bmat.rim_tint = 0.0
	bm.material = bmat
	burbujas.mesh = bm
	burbujas.position = Vector3(0, 0, -6.0)
	cam.add_child(burbujas)
	# luna llena (solo de noche): va con la cámara, muy al fondo
	luna = Node3D.new()
	luna.position = Vector3(3.0, 7.0, -40.0)
	cam.add_child(luna)
	var lm := Arte.esfera(4.0, Color("#fff6d8"), luna, Vector3.ZERO, 24)
	lm.material_override = Arte.mat(Color("#fff6d8"), 1.0, 2.2)
	for k in 3:
		var cr := Arte.esfera(0.8 + k * 0.3, Color("#e6dcb8"), luna, Vector3(-1.2 + k * 1.3, 0.8 - k * 0.9, 3.5), 12)
		cr.material_override = Arte.mat(Color("#ece2c0"), 1.0, 1.6)
		cr.scale = Vector3(1, 1, 0.2)
	var halo := Arte.esfera(7.0, Color(0.85, 0.9, 1.0, 0.12), luna, Vector3(0, 0, -1), 20)
	halo.material_override = Arte.sin_luz(Color(0.85, 0.9, 1.0, 0.12))
	luna.visible = false


# ================= construir un nivel =================
func construir(w: Mundo) -> void:
	if nivel:
		nivel.queue_free()
	for f in fondos:
		f.n.queue_free()
	fondos.clear()
	nivel = Node3D.new()
	add_child(nivel)
	monedas.clear()
	avispas.clear()
	setas.clear()
	lianas.clear()
	banderas.clear()
	avisos.clear()
	carteles.clear()
	bloques.clear()
	sin_copa.clear()
	vista_pod = {"coins": 0, "wasps": 0}
	_rng.seed = w.lvl * 31 + 5
	zona = C.zona_inf(0.0) if w.inf else -1
	_tema(zona if w.inf else C.tema_de(w.lvl))
	var bi: String = C.MUNDOS[zona].bicho if w.inf else C.bicho(w.lvl)
	perseguidor = jaguar if bi == "jaguar" else (buho if bi == "buho" else gorila)
	amigos = C.es_jefe(w.lvl) and C.JEFES[w.lvl].get("dragon", false)
	gorila.visible = amigos or perseguidor == gorila
	jaguar.visible = amigos or perseguidor == jaguar
	buho.visible = amigos or perseguidor == buho
	bichos.construir(w)
	jefe.construir(w)
	hecho_top = -INF
	_ampliar(w)
	if not w.inf:
		_meta(w.finish)
	for i in 6:
		var an := _anillo(0.42, Color(1, 0.2, 0.2, 0.75))
		an.visible = false
		nivel.add_child(an)
		avisos.append(an)
	fondo_top = -20.0
	if w.inf:
		_ampliar_fondo(30.0)
	else:
		_ampliar_fondo(w.top * C.K + 20.0)
	cam_y = 3.0
	cam_x = 0.0
	zoom = 1.0


## Construye lo que haya entre hecho_top y w.top (todo el nivel de golpe, o un trozo nuevo en el infinito)
func _ampliar(w: Mundo) -> void:
	var ya := hecho_top
	var yb := w.top
	if yb <= ya:
		return
	capa = Node3D.new()
	nivel.add_child(capa)
	bloques.append({"n": capa, "y1": yb})
	# troncos que acababan justo arriba del trozo anterior y no han seguido: ahora llevan su copa
	for p in sin_copa:
		if p[1].y1 <= ya + 0.5:
			_copa_tronco(p[0], p[1].y1, true, Arte.corteza(), _rng)
	sin_copa.clear()
	for s in ["L", "R"]:
		for g in w.walls[s]:
			if g.y1 <= ya:
				continue
			# en el infinito los troncos se hacen a trozos: el que sigue arriba no lleva copa todavía
			var a: float = maxf(g.y0, ya)
			var b: float = minf(g.y1, yb)
			if b - a > 1.0:
				var arriba: bool = g.y1 < yb or not w.inf
				_tronco(s, a, b, w, _rng, g.y0 >= ya, arriba)
				if not arriba:
					sin_copa.append([s, g])
		for th in w.thorns[s]:
			if th[0] >= ya:
				_pinchos(s, th[0], th[1], _rng)
	for i in range(monedas.size(), w.coins.size()):
		var c: Dictionary = w.coins[i]
		var mi := Arte.malla(_malla_moneda, _mat_moneda, capa, C.p3(c.x, c.y, 0.15))
		mi.rotation.x = PI / 2
		mi.rotation.z = float(i) * 0.7
		monedas.append(mi)
	for h in w.hooks:
		if h.y >= ya:
			_liana(h, _rng)
	for se in w.setas:
		if se.y >= ya:
			_seta(se)
	for i in range(avispas.size(), w.wasps.size()):
		var a: Dictionary = w.wasps[i]
		var n := _murcielago() if a.get("k", "") == "bat" else _avispa()
		n.scale = Vector3.ONE * 1.5
		capa.add_child(n)
		avispas.append(n)
	for c in w.cps:
		if c.y >= ya:
			_bandera(c)
	for tx in w.texts:
		if tx.y < ya:
			continue
		var l := Arte.letrero(tx.s, Color("#fff6c2"), 52)
		l.position = C.p3(C.W / 2.0, tx.y, 1.2)
		l.pixel_size = 0.0085
		l.billboard = BaseMaterial3D.BILLBOARD_DISABLED
		capa.add_child(l)
		carteles.append(l)
	if ya > -INF:
		bichos.ampliar(w, ya)
	hecho_top = yb


## Infinito: construye lo nuevo, borra lo de abajo y cambia de ambiente cada 400 m
func _infinito(sim: Sim) -> void:
	var w := sim.w
	_ampliar(w)
	if cam_y + 40.0 > fondo_top:
		_ampliar_fondo(fondo_top + 30.0)
	for k in ["coins", "wasps"]:
		var lista: Array = monedas if k == "coins" else avispas
		while vista_pod[k] < w.podados[k] and lista.size() > 0:
			lista.pop_front()
			vista_pod[k] += 1
	# se borra a la vez que la simulación: así monedas y avispas siguen en el mismo orden
	var lim: float = w.lim_podado
	while bloques.size() > 1 and bloques[0].y1 < lim:
		bloques.pop_front().n.free()
	while fondos.size() > 1 and fondos[0].y1 < lim * C.K - 25.0:
		fondos.pop_front().n.queue_free()
	carteles = carteles.filter(func(n): return is_instance_valid(n))
	lianas = lianas.filter(func(l): return is_instance_valid(l.n))
	setas = setas.filter(func(e): return is_instance_valid(e.n))
	bichos.podar(lim)
	if sim.run.zona != zona:
		zona = sim.run.zona
		_tema(zona)
		var bi: String = C.MUNDOS[zona].bicho
		perseguidor = jaguar if bi == "jaguar" else (buho if bi == "buho" else gorila)
		gorila.visible = perseguidor == gorila
		jaguar.visible = perseguidor == jaguar
		buho.visible = perseguidor == buho


func _tema(i: int) -> void:
	tema = TEMAS[i]
	HOJAS = tema.hojas.map(func(c): return Color(c))
	var sm := env.sky.sky_material as ProceduralSkyMaterial
	sm.sky_top_color = Color(tema.cielo[0])
	sm.sky_horizon_color = Color(tema.cielo[1])
	sm.ground_horizon_color = Color(tema.cielo[2])
	sm.ground_bottom_color = Color(tema.cielo[3])
	sol.rotation_degrees = tema.sol_rot
	sol.light_color = Color(tema.sol[0])
	env.fog_light_color = Color(tema.niebla[0])
	(polen.mesh.material as StandardMaterial3D).albedo_color = Color(tema.polen)
	(polen.mesh.material as StandardMaterial3D).emission = Color(tema.polen)
	polen.amount = 46 if i == 0 else (110 if tema.get("brasas", false) else 70)
	polen.initial_velocity_min = 0.8 if tema.get("brasas", false) else 0.1
	polen.initial_velocity_max = 1.8 if tema.get("brasas", false) else 0.4
	sol.light_energy = tema.get("sol_e", 1.5)
	env.ambient_light_energy = tema.get("amb", 0.55)
	luna.visible = tema.get("luna", false)
	env.fog_density = tema.get("niebla_d", 0.011)
	burbujas.emitting = not tema.get("brasas", false)
	burbujas.visible = burbujas.emitting


func _x_tronco(s: String) -> float:
	# el borde del tronco coincide con la pared del juego (WALL)
	return (C.WALL - TRONCO_R / C.K) if s == "L" else (C.W - C.WALL + TRONCO_R / C.K)


func _tronco(s: String, y0: float, y1: float, w: Mundo, rng: RandomNumberGenerator, abajo := true, arriba := true) -> void:
	var a := maxf(y0, -900.0)
	var h := (y1 - a) * C.K
	var m := Arte.corteza().duplicate() as StandardMaterial3D
	m.uv1_scale = Vector3(2.0, maxf(1.0, h / 7.0), 1.0)
	var x := _x_tronco(s)
	# un trozo que sigue arriba (infinito) no se estrecha: así no hay escalón con el siguiente
	var tr := Arte.cilindro(TRONCO_R * 0.92 if arriba else TRONCO_R, TRONCO_R, h, m, capa, C.p3(x, (a + y1) / 2.0, 0.0), 18)
	tr.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	var dx := -1.0 if s == "L" else 1.0
	if arriba:
		_copa_tronco(s, y1, y1 < w.top - 950.0, m, rng)
	# tronco que empieza en el aire: termina redondeado, con raíces colgando
	if y0 > -800.0 and abajo:
		var b := Arte.esfera(TRONCO_R, Color("#6b4022"), capa, C.p3(x, y0, 0.0), 14)
		b.material_override = m
		b.scale = Vector3(1, 0.55, 1)
		for i in 3:
			var raiz := Arte.cilindro(0.02, 0.07, 1.1, Color("#5a3519"), capa, C.p3(x, y0, 0) + Vector3(rng.randf_range(-0.5, 0.5), -0.6, rng.randf_range(0.0, 0.5)), 5)
			raiz.rotation.z = rng.randf_range(-0.3, 0.3)
	# ramitas con hojas por detrás (adorno)
	var y := a + 160.0
	while y < y1 - 120.0:
		if rng.randf() < 0.55:
			var p := C.p3(x, y, 0) + Vector3(dx * 0.5, 0, -0.65)
			var rama := Arte.cilindro(0.05, 0.1, 1.2, Color("#6b4022"), capa, p + Vector3(dx * 0.45, 0.2, 0), 6)
			rama.rotation.z = -dx * 1.0
			var hoja := Arte.esfera(0.35, HOJAS[rng.randi() % 4], capa, p + Vector3(dx * 1.0, 0.55, 0), 10)
			hoja.scale = Vector3(1.3, 0.7, 1.0)
		y += rng.randf_range(140.0, 260.0)


## Remate redondeado del tronco y copa (hacia fuera y hacia atrás, para no tapar el juego)
func _copa_tronco(s: String, y1: float, pequena: bool, m: Material, rng: RandomNumberGenerator) -> void:
	var x := _x_tronco(s)
	var dx := -1.0 if s == "L" else 1.0
	var tapa := Arte.esfera(TRONCO_R * 0.92, Color.WHITE, capa, C.p3(x, y1, 0.0), 14)
	tapa.material_override = m
	tapa.scale = Vector3(1, 0.45, 1)
	if pequena:
		Arte.copa(capa, C.p3(x, y1, 0) + Vector3(dx * 0.4, 0.5, -0.7), 1.3, rng, HOJAS)
	else:
		Arte.copa(capa, C.p3(x, y1, 0) + Vector3(dx * 0.4, 0.4, -0.6), 1.6, rng, HOJAS)


func _pinchos(s: String, a: float, b: float, rng: RandomNumberGenerator) -> void:
	var x := _x_tronco(s)
	var cen := C.p3(x, 0, 0)
	var dx := 1.0 if s == "L" else -1.0
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.0
	mesh.bottom_radius = 0.1
	mesh.height = 0.42
	mesh.radial_segments = 6
	var mat := Arte.mat(Color("#ff2d1f"), 0.4, 0.6)
	# franja de corteza roja oscura: avisa de lejos
	var franja := Arte.cilindro(TRONCO_R + 0.02, TRONCO_R + 0.02, (b - a) * C.K + 0.3, Color("#7a1f18"), capa, C.p3(x, (a + b) / 2.0, 0), 18)
	franja.material_override = Arte.mat(Color("#6e1410"), 0.9)
	var y := a
	var i := 0
	while y <= b:
		for z in [-0.45, -0.1, 0.25, 0.55]:
			var zz: float = z + (0.08 if i % 2 else -0.08)
			var sx := sqrt(maxf(0.0, TRONCO_R * TRONCO_R - zz * zz))
			var dir := Vector3(dx * sx, 0.0, zz).normalized()
			var p := Vector3(cen.x + dx * sx, y * C.K, zz) + dir * 0.18
			var mi := Arte.malla(mesh, mat, capa, p)
			mi.basis = Basis(Quaternion(Vector3.UP, dir))
		y += 16.0
		i += 1


func _liana(h: Dictionary, rng: RandomNumberGenerator) -> void:
	var n := Node3D.new()
	capa.add_child(n)
	var abajo := C.p3(h.x, h.y, 0.1)
	var arriba := abajo + Vector3(rng.randf_range(-0.4, 0.4), 15.0, -0.4)
	var medio := (abajo + arriba) * 0.5 + Vector3(rng.randf_range(-0.6, 0.6), 0, 0)
	var prev := abajo
	var segs := 14
	var mat := Arte.mat(Color("#5e8f2a"))
	for i in range(1, segs + 1):
		var u := float(i) / segs
		var p := abajo.lerp(medio, u).lerp(medio.lerp(arriba, u), u)
		var largo := prev.distance_to(p)
		var c := Arte.cilindro(0.06, 0.07, largo, mat, n, (prev + p) * 0.5, 6)
		c.basis = Basis(Quaternion(Vector3.UP, (p - prev).normalized()))
		if i % 2 == 0:
			var hoja := Arte.esfera(0.16, HOJAS[i % 4], n, p + Vector3(0.12 if i % 4 else -0.12, 0, 0.05), 8)
			hoja.scale = Vector3(1.4, 0.5, 0.8)
		prev = p
	var nudo := Arte.esfera(0.16, Color("#8bc34a"), n, abajo, 10)
	nudo.material_override = Arte.mat(Color("#9ad14f"), 0.5, 0.3)
	var anillo := _anillo(0.42, Color(1.0, 0.92, 0.4, 0.9))
	anillo.position = abajo
	anillo.visible = false
	capa.add_child(anillo)
	lianas.append({"n": n, "anillo": anillo, "h": h})


func _anillo(r: float, col: Color) -> MeshInstance3D:
	var tm := TorusMesh.new()
	tm.inner_radius = r - 0.05
	tm.outer_radius = r
	tm.rings = 24
	tm.ring_segments = 6
	var mi := Arte.malla(tm, Arte.sin_luz(col))
	mi.rotation.x = PI / 2
	return mi


func _seta(se: Dictionary) -> void:
	var n := Node3D.new()
	var dx := 1.0 if se.s == "L" else -1.0
	n.position = C.p3(C.WALL if se.s == "L" else C.W - C.WALL, se.y - 14.0, 0.25)
	capa.add_child(n)
	var tallo := Arte.cilindro(0.11, 0.14, 0.35, Color("#f3e6c8"), n, Vector3(dx * 0.1, 0, 0), 8)
	tallo.rotation.z = -dx * PI / 2
	var som := Node3D.new()
	som.position = Vector3(dx * 0.3, 0.05, 0)
	n.add_child(som)
	var cap := SphereMesh.new()
	cap.radius = 0.6
	cap.height = 0.6
	cap.is_hemisphere = true
	cap.radial_segments = 16
	cap.rings = 8
	var mc := Arte.malla(cap, Arte.mat(Color("#ff3b4e"), 0.4, 0.45), som)
	mc.scale = Vector3(1, 0.8, 1)
	for i in 6:
		var a := i * TAU / 6.0
		var pos := Vector3(cos(a) * 0.36, 0.22, sin(a) * 0.36)
		var punto := Arte.esfera(0.08, Color("#fffaf0"), som, pos, 6)
		punto.scale = Vector3(1, 0.4, 1)
	var cima := Arte.esfera(0.1, Color("#fffaf0"), som, Vector3(0, 0.46, 0), 6)
	cima.scale = Vector3(1, 0.4, 1)
	setas.append({"n": som, "se": se})


func _avispa() -> Node3D:
	var n := Node3D.new()
	var cuerpo := Arte.esfera(0.2, Color("#ffc61a"), n)
	cuerpo.scale = Vector3(1.35, 1.0, 1.0)
	for x in [-0.08, 0.08]:
		var raya := Arte.cilindro(0.195, 0.195, 0.06, Color("#2b1d10"), n, Vector3(x - 0.04, 0, 0), 12)
		raya.rotation.z = PI / 2
		raya.scale = Vector3(1, 1, 1)
	Arte.esfera(0.13, Color("#2b1d10"), n, Vector3(0.28, 0.03, 0))
	for z in [-0.06, 0.06]:
		Arte.esfera(0.045, Color.WHITE, n, Vector3(0.36, 0.07, z + 0.03))
	var aguijon := Arte.cilindro(0.0, 0.05, 0.16, Color("#2b1d10"), n, Vector3(-0.33, 0, 0), 6)
	aguijon.rotation.z = PI / 2
	var alas := []
	for z in [-1.0, 1.0]:
		var piv := Node3D.new()
		piv.position = Vector3(0.02, 0.16, z * 0.05)
		n.add_child(piv)
		var ala := Arte.esfera(0.17, Color(0.9, 0.97, 1.0, 0.55), piv, Vector3(-0.05, 0.1, z * 0.12), 8)
		ala.scale = Vector3(1.0, 0.25, 0.55)
		alas.append(piv)
	n.set_meta("alas", alas)
	return n


## Murciélago morado de ojos amarillos y alas de piel
func _murcielago() -> Node3D:
	var n := Node3D.new()
	n.set_meta("bat", true)
	var cuerpo := Arte.esfera(0.2, Color("#7a5ab8"), n, Vector3.ZERO, 12)
	cuerpo.scale = Vector3(1, 1.05, 0.9)
	for sx in [-1.0, 1.0]:
		var oreja := Arte.cilindro(0.0, 0.08, 0.18, Color("#7a5ab8"), n, Vector3(sx * 0.1, 0.22, 0), 6)
		oreja.rotation.z = -sx * 0.3
		var ojo := Arte.esfera(0.055, Color("#ffe14a"), n, Vector3(sx * 0.075, 0.04, 0.17), 8)
		ojo.material_override = Arte.mat(Color("#ffe14a"), 0.3, 2.0)
		Arte.esfera(0.025, Color("#1a1020"), ojo, Vector3(0, 0, 0.04), 6)
		var colmillo := Arte.cilindro(0.0, 0.02, 0.06, Color.WHITE, n, Vector3(sx * 0.03, -0.09, 0.17), 4)
		colmillo.rotation.x = PI
	var alas := []
	for sx in [-1.0, 1.0]:
		var piv := Node3D.new()
		piv.position = Vector3(sx * 0.15, 0.03, 0)
		n.add_child(piv)
		for k in 3:
			var p := Arte.esfera(0.17 - k * 0.025, Color("#3a2a5a"), piv, Vector3(sx * (0.12 + k * 0.15), 0.02 - k * 0.03, 0), 8)
			p.scale = Vector3(1.2, 0.7, 0.15)
		alas.append(piv)
	n.set_meta("alas", alas)
	return n


func _bandera(c: Dictionary) -> void:
	var n := Node3D.new()
	n.position = C.p3(C.WALL - 6.0, c.y + 40.0, 0.75)
	capa.add_child(n)
	Arte.cilindro(0.04, 0.04, 1.3, Color("#e9e2d0"), n, Vector3(0, 0.3, 0), 6)
	var tela := Arte.esfera(0.3, Color("#ff9f1c"), n, Vector3(0.3, 0.75, 0), 10)
	tela.scale = Vector3(1.0, 0.55, 0.08)
	banderas.append({"n": n, "tela": tela, "c": c})


func _meta(y: float) -> void:
	var n := Node3D.new()
	n.position = C.p3(C.W / 2.0, y + 60.0, 0.3)
	capa.add_child(n)
	# cuerda con banderines de colores de árbol a árbol
	var cuerda := Arte.cilindro(0.025, 0.025, 7.6, Color("#e9e2d0"), n, Vector3(0, 0.9, 0), 6)
	cuerda.rotation.z = PI / 2
	var cols := [Color("#ff5a6a"), Color("#ffd23f"), Color("#4fc3f7"), Color("#7cf08c"), Color("#ff7ad9")]
	for i in 15:
		var b := Arte.cilindro(0.0, 0.17, 0.36, cols[i % 5], n, Vector3(-3.5 + i * 0.5, 0.72, 0), 3)
		b.rotation.x = PI
	var l := Arte.letrero("¡META!", Color("#ffd23f"), 120)
	l.position = Vector3(0, 2.2, 0.3)
	l.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	n.add_child(l)
	# racimo de plátanos de premio
	for i in 7:
		var a := i * 0.5 - 1.5
		var pl := Arte.capsula(0.12, 0.6, Color("#ffe14d"), n, Vector3(sin(a) * 0.35, 3.6 - absf(a) * 0.1, 0.2 + cos(a) * 0.1))
		pl.rotation.z = a * 0.6
		pl.material_override = Arte.mat(Color("#ffe14d"), 0.4, 0.3)


# ================= fondo de selva =================
## Fondo de selva desde fondo_top hasta alto (m). En el infinito se va añadiendo por trozos.
func _ampliar_fondo(alto: float) -> void:
	var rng := _rng
	var desde := fondo_top
	fondo = Node3D.new()
	add_child(fondo)
	fondos.append({"n": fondo, "y1": alto})
	fondo_top = alto
	var capas := [
		{"z": -3.6, "sep": 2.2, "r": Vector2(0.3, 0.55), "tronco": Color(tema.capas[0][0]), "hoja": Color(tema.capas[0][1]), "ancho": 9.0},
		{"z": -10.0, "sep": 2.6, "r": Vector2(0.5, 0.9), "tronco": Color(tema.capas[1][0]), "hoja": Color(tema.capas[1][1]), "ancho": 16.0},
		{"z": -24.0, "sep": 3.2, "r": Vector2(0.9, 1.6), "tronco": Color(tema.capas[2][0]), "hoja": Color(tema.capas[2][1]), "ancho": 30.0},
	]
	# de día el fondo es más abierto: menos árboles detrás, para que se vean las islas y el cielo
	var abierto: bool = tema.get("abierto", false)
	for cp in capas:
		var troncos := []
		var copas := []
		var y := desde
		while y < alto:
			var x := rng.randf_range(-cp.ancho, cp.ancho)
			# la capa cercana deja libre el centro (allí se juega)
			if cp.z > -5.0 and absf(x) < 3.2:
				x = signf(x if x != 0.0 else 1.0) * rng.randf_range(4.4, cp.ancho)
			var r := rng.randf_range(cp.r.x, cp.r.y)
			var h := rng.randf_range(9.0, 22.0)
			troncos.append(Transform3D(Basis().scaled(Vector3(r, h, r)), Vector3(x, y + h / 2.0, cp.z + rng.randf_range(-1.0, 1.0))))
			for k in 4:
				var s := rng.randf_range(1.2, 2.4) * (1.0 + absf(cp.z) / 14.0)
				copas.append(Transform3D(Basis().scaled(Vector3(s * 1.3, s * 0.8, s)), Vector3(x + rng.randf_range(-1.5, 1.5) * s, y + h + rng.randf_range(-1.0, 1.0), cp.z + rng.randf_range(-1.0, 1.0))))
			y += cp.sep * rng.randf_range(0.5, 1.2) * ((1.6 if cp.z > -5.0 else 1.9) if abierto else 1.0)
		fondo.add_child(_multi(CylinderMesh.new(), troncos, cp.tronco))
		var esf := SphereMesh.new()
		esf.radial_segments = 10
		esf.rings = 6
		fondo.add_child(_multi(esf, copas, cp.hoja))
	# lianas colgando en la capa cercana
	var lianas_f := []
	var y2 := desde
	while y2 < alto:
		var x := rng.randf_range(4.2, 8.5) * (1.0 if rng.randf() < 0.5 else -1.0)
		lianas_f.append(Transform3D(Basis().scaled(Vector3(0.05, rng.randf_range(4.0, 9.0), 0.05)), Vector3(x, y2, -2.2)))
		y2 += rng.randf_range(2.0, 5.0)
	fondo.add_child(_multi(CylinderMesh.new(), lianas_f, Color("#4f7f2a")))
	# selva profunda: flores y setas que brillan en la penumbra
	if tema.flores:
		var brillos := []
		var y4 := desde
		while y4 < alto:
			var x := rng.randf_range(3.6, 9.0) * (1.0 if rng.randf() < 0.5 else -1.0)
			var s := rng.randf_range(0.12, 0.3)
			brillos.append(Transform3D(Basis().scaled(Vector3(s, s, s)), Vector3(x, y4, rng.randf_range(-4.5, -1.5))))
			y4 += rng.randf_range(0.6, 1.6)
		var bm := SphereMesh.new()
		bm.radial_segments = 8
		bm.rings = 4
		var col_b := Color(tema.get("brillo", "#ff7ad9"))
		var mib := _multi(bm, brillos, col_b)
		var mat := StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo = true
		mat.emission_enabled = true
		mat.emission = col_b
		mat.emission_energy_multiplier = 2.0
		mib.material_override = mat
		fondo.add_child(mib)
	_decorados(desde, alto, rng)
	# rayos de sol entre las hojas
	var rayo := QuadMesh.new()
	rayo.size = Vector2(2.2, 30.0)
	var mr := StandardMaterial3D.new()
	mr.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mr.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mr.albedo_color = Color(1.0, 0.95, 0.6, 0.09)
	mr.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mr.cull_mode = BaseMaterial3D.CULL_DISABLED
	var y3 := desde + 5.0
	while y3 < alto:
		var q := Arte.malla(rayo, mr, fondo, Vector3(rng.randf_range(-6, 6), y3, -6.5))
		q.rotation.z = -0.45
		y3 += rng.randf_range(10.0, 18.0)


## Decorados del fondo: islas de selva flotando con cascadas y casitas, y banderines de colores
## colgados de postes de bambú. Van detrás del juego, con los colores del ambiente.
func _decorados(desde: float, alto: float, rng: RandomNumberGenerator) -> void:
	var roca := Color(tema.get("roca", tema.capas[2][1]))
	var hierba := Color(tema.get("hierba", tema.hojas[3]))
	var noche: bool = tema.get("luna", false)
	# islas flotantes, una cada 14-22 m, alternando lados
	var y := desde + rng.randf_range(3.0, 8.0)
	var lado := 1.0 if rng.randf() < 0.5 else -1.0
	while y < alto:
		# más cerca y a los lados, por delante de la capa de árboles del medio: se ven bien
		_isla(Vector3(lado * rng.randf_range(2.6, 4.6), y, rng.randf_range(-8.8, -7.8)), rng.randf_range(2.2, 3.0), roca, hierba, rng)
		lado = -lado
		y += rng.randf_range(9.0, 14.0)
	# banderines entre postes de bambú, en la capa cercana del fondo (a los lados del juego)
	var tri := CylinderMesh.new()
	tri.top_radius = 0.0
	tri.bottom_radius = 0.34
	tri.height = 0.6
	tri.radial_segments = 3
	tri.rings = 1
	var tris := []
	var cols := []
	var paleta := [Color("#ff5a6a"), Color("#ffd23f"), Color("#4fc3f7"), Color("#7cf08c"), Color("#ff7ad9"), Color("#ff9f1c")]
	var y2 := desde + rng.randf_range(2.0, 6.0)
	while y2 < alto:
		var sx := 1.0 if rng.randf() < 0.5 else -1.0
		var z := rng.randf_range(-9.0, -7.5)
		var xa := sx * rng.randf_range(5.5, 7.5)
		var xb := -sx * rng.randf_range(1.0, 7.0)
		var ya := y2 + rng.randf_range(-0.5, 0.5)
		var yb := y2 + rng.randf_range(-1.0, 1.5)
		for px in [[xa, ya], [xb, yb]]:
			var poste := Arte.cilindro(0.12, 0.14, 4.0, Color("#3fa04a"), fondo, Vector3(px[0], px[1] - 1.6, z), 8)
			poste.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			for k in 3:
				Arte.cilindro(0.15, 0.15, 0.08, Color("#d8b04a"), fondo, Vector3(px[0], px[1] - 3.0 + k * 1.2, z), 8)
		# cuerda en curva y banderines colgando
		var a := Vector3(xa, ya + 0.35, z)
		var b := Vector3(xb, yb + 0.35, z)
		var n := 11
		var prev := a
		for i in range(1, n + 1):
			var u := float(i) / n
			var p := a.lerp(b, u) + Vector3(0, -sin(u * PI) * 1.4, 0)
			var cu := Arte.cilindro(0.035, 0.035, prev.distance_to(p), Color("#e9dcc0"), fondo, (prev + p) * 0.5, 4)
			cu.basis = Basis(Quaternion(Vector3.UP, (p - prev).normalized()))
			if i < n:
				tris.append(Transform3D(Basis(Vector3.FORWARD, PI).rotated(Vector3.UP, rng.randf_range(-0.3, 0.3)), p + Vector3(0, -0.32, 0)))
				cols.append(paleta[(i + int(y2)) % paleta.size()])
			prev = p
		y2 += rng.randf_range(7.0, 11.0)
	if tris.size() > 0:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = tri
		mm.instance_count = tris.size()
		for i in tris.size():
			mm.set_instance_transform(i, tris[i])
			mm.set_instance_color(i, cols[i].darkened(0.35) if noche else cols[i])
		var m := StandardMaterial3D.new()
		m.vertex_color_use_as_albedo = true
		m.roughness = 0.9
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.material_override = m
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		fondo.add_child(mi)


## Isla de selva flotando: roca en cono hacia abajo, hierba arriba, árboles, a veces una casita y una cascada
func _isla(p: Vector3, r: float, roca: Color, hierba: Color, rng: RandomNumberGenerator) -> void:
	var n := Node3D.new()
	n.position = p
	fondo.add_child(n)
	var cono := Arte.cilindro(r, r * 0.15, r * 1.6, roca, n, Vector3(0, -r * 0.8, 0), 9)
	cono.rotation.y = rng.randf() * TAU
	for k in 3:
		var bloque := Arte.esfera(r * rng.randf_range(0.35, 0.55), roca.darkened(rng.randf_range(0.0, 0.15)), n,
			Vector3(rng.randf_range(-r, r) * 0.6, -r * rng.randf_range(0.3, 1.0), rng.randf_range(-0.3, 0.6) * r), 8)
		bloque.scale = Vector3(1, 0.8, 1)
	var cesped := Arte.cilindro(r * 1.05, r, 0.35, hierba, n, Vector3(0, 0.15, 0), 12)
	cesped.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var bulto := Arte.esfera(r * 0.7, hierba.lerp(Color("#7cc84a"), 0.4), n, Vector3(rng.randf_range(-0.4, 0.4) * r, 0.3, 0), 10)
	bulto.scale = Vector3(1.3, 0.45, 1.0)
	for k in rng.randi_range(1, 3):
		var x := rng.randf_range(-0.7, 0.7) * r
		var h := rng.randf_range(1.2, 2.4)
		Arte.cilindro(0.12, 0.18, h, Color(tema.capas[1][0]).lightened(0.2), n, Vector3(x, 0.3 + h / 2.0, 0), 6)
		Arte.copa(n, Vector3(x, 0.4 + h, 0), rng.randf_range(0.9, 1.4), rng, HOJAS)
	# casita de madera con tejado rojo
	if rng.randf() < 0.45:
		var cx := rng.randf_range(-0.5, 0.5) * r
		var caja := BoxMesh.new()
		caja.size = Vector3(1.0, 0.8, 0.9)
		Arte.malla(caja, Arte.mat(Color("#c98a4a")), n, Vector3(cx, 0.75, 0.3))
		var tejado := Arte.cilindro(0.0, 0.85, 0.6, Color("#e2483a"), n, Vector3(cx, 1.45, 0.3), 4)
		tejado.rotation.y = PI / 4
	# cascada: una cortina de agua clara que cae del borde y se pierde abajo
	if rng.randf() < 0.6:
		var q := QuadMesh.new()
		q.size = Vector2(0.9, 9.0)
		var ma := StandardMaterial3D.new()
		ma.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		ma.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		ma.albedo_color = Color(0.75, 0.92, 1.0, 0.55)
		ma.cull_mode = BaseMaterial3D.CULL_DISABLED
		var ag := Arte.malla(q, ma, n, Vector3(r * 0.6 * (1.0 if p.x < 0 else -1.0), -4.3, r * 0.75))
		ag.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var espuma := Arte.esfera(0.5, Color(1, 1, 1, 0.6), n, ag.position + Vector3(0, 4.4, 0), 8)
		espuma.material_override = Arte.sin_luz(Color(1, 1, 1, 0.6))
		espuma.scale = Vector3(1.2, 0.4, 0.6)


func _multi(mesh: Mesh, ts: Array, col: Color) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = mesh
	mm.instance_count = ts.size()
	for i in ts.size():
		mm.set_instance_transform(i, ts[i])
		var v := randf_range(-0.06, 0.06)
		mm.set_instance_color(i, Color(col.r + v, col.g + v, col.b + v * 0.5))
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.roughness = 1.0
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


# ================= cada fotograma =================
func actualizar(sim: Sim, dt: float, en_juego: bool) -> void:
	t += dt
	var m := sim.m
	var w := sim.w
	if w.inf:
		_infinito(sim)
	if tienda:
		var mt := m.duplicate()
		mt.st = "tienda"
		mono.actualizar(mt, t, dt)
	else:
		mono.actualizar(m, t, dt)
	var ko: bool = sim.run.ko > 0.0 or (sim.run.jefe and sim.gor.hp <= 0)
	if amigos:
		# Gruñón, Manchas y Doña Pluma animan desde abajo, más pequeños
		var xs := [C.W / 2.0 - 150.0, C.W / 2.0, C.W / 2.0 + 150.0]
		var ps := [gorila, jaguar, buho]
		for i in 3:
			var p: Node3D = ps[i]
			p.jefe(false, 0.0, 0, 0.0, false, dt)
			p.actualizar(m.y, m, 0.0, false, dt)
			p.position = C.p3(xs[i], m.y - 240.0 + sin(t * 3.0 + i) * 8.0, -0.6)
			p.scale = Vector3.ONE * 0.55
	else:
		perseguidor.actualizar(sim.gor.y, m, sim.gor.roar, m.st == "dead" and sim.run.cause == "gorila", dt)
		for p in [gorila, jaguar, buho]:
			p.scale = Vector3.ONE
			p.jefe(sim.run.jefe and p == perseguidor, sim.gor.stun, sim.fase_jefe(), sim.gor.lanza, ko, dt)
	# monedas: giran y se esconden al cogerlas
	var cy_px := cam_y / C.K
	for i in monedas.size():
		var c: Dictionary = w.coins[i]
		var mi: MeshInstance3D = monedas[i]
		if not is_instance_valid(mi):
			continue
		var cerca := absf(c.y - cy_px) < 700.0
		mi.visible = cerca and not c.got
		if mi.visible:
			mi.rotation.z = t * 3.0 + i * 0.7
			if c.has("iman"):
				mi.position = C.p3(c.x, c.y, 0.15)
	# lianas: anillo amarillo cuando la cola llega
	for l in lianas:
		var h: Dictionary = l.h
		var llega: bool = m.st == "air" and Vector2(h.x - m.x, h.y - m.y).length() < sim.alcance(h)
		l.anillo.visible = llega
		if llega:
			var p := 1.0 + sin(t * 10.0) * 0.08
			l.anillo.scale = Vector3(p, p, p)
	for s in setas:
		var a: float = s.se.a
		var k := a / 0.35
		s.n.scale = Vector3(1.0 + k * 0.35, 1.0 - k * 0.45, 1.0 + k * 0.35)
	for i in avispas.size():
		var a: Dictionary = w.wasps[i]
		var n: Node3D = avispas[i]
		if not is_instance_valid(n):
			continue
		n.position = C.p3(a.x, a.cy, 0.2)
		if n.has_meta("bat"):
			n.rotation.z = cos(a.ph) * 0.3
			var fl := sin(t * 22.0)
			for al in n.get_meta("alas"):
				al.rotation.z = fl * 0.8 * (1.0 if al.position.x > 0 else -1.0)
			continue
		n.rotation.y = 0.0 if a.sp > 0.0 else PI
		n.rotation.z = sin(t * 6.0 + i) * 0.12
		for al in n.get_meta("alas"):
			al.rotation.x = sin(t * 60.0) * 0.6 * (1.0 if al.position.z > 0 else -1.0)
	for b in banderas:
		b.tela.material_override = Arte.mat(Color("#5be36a") if b.c.got else Color("#ff9f1c"))
		b.tela.rotation.y = sin(t * 4.0 + b.c.y) * 0.25
	# ayuda automática: anillos rojos en los peligros del tramo donde se muere mucho
	for an in avisos:
		an.visible = false
	var tr := sim.resaltar_tramo()
	if tr >= 0:
		var ch: Array = w.chunks[tr]
		var k := 0
		var pul := 1.0 + sin(t * 8.0) * 0.15
		for i in w.wasps.size():
			var a: Dictionary = w.wasps[i]
			if a.y >= ch[0] and a.y < ch[0] + ch[1] and k < avisos.size():
				avisos[k].visible = true
				avisos[k].position = C.p3(a.x, a.cy, 0.25)
				avisos[k].scale = Vector3.ONE * pul * 1.2
				k += 1
		for s in ["L", "R"]:
			for th in w.thorns[s]:
				if th[0] >= ch[0] and th[0] < ch[0] + ch[1] and k < avisos.size():
					avisos[k].visible = true
					avisos[k].position = C.p3(C.lane(s), (th[0] + th[1]) / 2.0, 0.3)
					avisos[k].scale = Vector3.ONE * pul * 1.6
					k += 1
	_camara(sim, dt, en_juego)
	bichos.actualizar(sim, dt, arriba)
	jefe.actualizar(sim, dt, cam_y, arriba)
	# al caer, la cámara se acerca: los carteles de ayuda se apartan para no tapar a Tico
	var vis := clampf((zoom - 0.75) / 0.2, 0.0, 1.0)
	for l in carteles:
		l.modulate.a = vis
		l.outline_modulate.a = vis


func _camara(sim: Sim, dt: float, en_juego: bool) -> void:
	var m := sim.m
	if tienda:
		# Tico de cerca, arriba de la pantalla (abajo está la tienda)
		var p := mono.position
		var obj := p + Vector3(0.0, -1.55, 3.4)
		cam.position = cam.position.lerp(obj, minf(1.0, dt * 6.0))
		cam.look_at(cam.position + Vector3(0, 0.05, -1), Vector3.UP)
		arriba = cam.position.y + 2.0
		return
	var vp := get_viewport().get_visible_rect().size
	var aspecto := vp.x / maxf(vp.y, 1.0)
	var dist := 8.6
	var medio_alto := dist * tan(deg_to_rad(cam.fov / 2.0)) / aspecto
	var muerto: bool = m.st == "dead"
	# contra un jefe la cámara se aleja y baja: se ve al jefe y sus rocas
	var zoom_obj := 0.62 if muerto else (1.3 if sim.run.jefe else 1.0)
	zoom = lerpf(zoom, zoom_obj, minf(1.0, dt * (3.0 if muerto else 2.0)))
	var obj_y: float = m.y * C.K + medio_alto * (-0.2 if sim.run.jefe else 0.32) * zoom
	if amigos:
		# contra el dragón, Tico abajo y Ascuas arriba
		zoom = lerpf(zoom, 0.62 if muerto else 1.35, minf(1.0, dt * 2.0))
		obj_y = m.y * C.K + 3.0
	if m.st == "air" and m.vy > 0.0:
		obj_y += 0.6
	if muerto:
		obj_y = m.y * C.K + 0.5
	# la cámara nunca deja a Tico fuera de la pantalla
	cam_y = lerpf(cam_y, obj_y, minf(1.0, dt * (4.0 if en_juego else 1.5)))
	cam_y = clampf(cam_y, m.y * C.K - medio_alto * 0.2, m.y * C.K + medio_alto * 0.75)
	var obj_x: float = (m.x - C.W / 2.0) * C.K * (0.6 if muerto else 0.12)
	cam_x = lerpf(cam_x, obj_x, minf(1.0, dt * 3.0))
	temblor = maxf(0.0, temblor - dt * 2.5)
	var tb := Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * temblor * 0.25
	cam.position = Vector3(cam_x, cam_y - 1.1 * zoom, dist * zoom) + tb
	arriba = cam_y + medio_alto * zoom
	cam.look_at(Vector3(cam_x * 0.6, cam_y, 0) + tb, Vector3.UP)
	# el sol y la sombra siguen a la cámara
	sol.position = Vector3(0, cam_y, 0)
	# al subir, la luz se hace más dorada (copa de los árboles)
	var prog := clampf(m.y / maxf(sim.w.finish, 1.0), 0.0, 1.0)
	env.fog_light_color = Color(tema.niebla[0]).lerp(Color(tema.niebla[1]), prog)
	sol.light_color = Color(tema.sol[0]).lerp(Color(tema.sol[1]), prog)


# ================= efectos =================
func efecto(tipo: String, d: Dictionary) -> void:
	match tipo:
		"salto":
			var x: float = C.WALL + 4.0 if d.de == "L" else C.W - C.WALL - 4.0
			Arte.chispas(nivel, C.p3(x, d.y, 0.3), 8, [Color(1, 1, 1, 0.9), Color(1, 1, 1, 0)], 2.0, 0.4, 0.1, 0.0)
		"aterriza":
			var x: float = C.WALL + 4.0 if d.s == "L" else C.W - C.WALL - 4.0
			Arte.chispas(nivel, C.p3(x, d.y, 0.3), 10, [Color("#e8d8b0"), Color(0.9, 0.8, 0.6, 0)], 2.4, 0.45, 0.09, -2.0)
			if d.fuerte:
				temblor = maxf(temblor, 0.25)
		"moneda":
			Arte.chispas(nivel, C.p3(d.x, d.y, 0.3), 7, [Color("#fff3a6"), Color(1, 0.8, 0.2, 0)], 2.5, 0.35, 0.06, 0.0)
		"agarra":
			Arte.chispas(nivel, C.p3(d.x, d.y, 0.3), 10, [Color("#a6f26e"), Color(0.4, 0.9, 0.3, 0)], 3.0, 0.5, 0.07)
		"suelta":
			Arte.chispas(nivel, C.p3(d.x, d.y, 0.3), 6, [Color.WHITE, Color(1, 1, 1, 0)], 2.0, 0.3, 0.07, 0.0)
		"boing":
			Arte.chispas(nivel, C.p3(d.x, d.y, 0.3), 16, [Color("#ff7ad9"), Color(1, 0.4, 0.5, 0)], 4.0, 0.6, 0.09)
			temblor = maxf(temblor, 0.2)
		"muerte":
			Arte.chispas(nivel, C.p3(d.x, d.y, 0.3), 30, [Color("#94582a"), Color(0.6, 0.35, 0.15, 0)], 6.0, 1.0, 0.1)
			Arte.chispas(nivel, C.p3(d.x, d.y, 0.3), 16, [Color("#ffd23f"), Color(1, 0.8, 0.2, 0)], 5.0, 0.8, 0.08)
			temblor = 1.0
		"bandera":
			Arte.chispas(nivel, C.p3(C.W / 2.0, d.y + 30.0, 0.5), 30, [Color("#7dff8a"), Color("#fffb8a")], 5.0, 0.9, 0.09)
		"gana":
			for i in 3:
				Arte.chispas(nivel, cam.position + Vector3(-2.5 + i * 2.5, 3.0, -8.0), 40, [Color("#ff5a6a"), Color("#4fc3f7"), Color("#ffd23f")], 7.0, 2.0, 0.12, -6.0)
		"ruge":
			temblor = maxf(temblor, 0.6)
		"pop":
			flotar(d.s, C.p3(d.x, d.y, 0.8), d.c)
		"traga":
			Arte.chispas(nivel, C.p3(d.x, d.y, 0.4), 12, [Color("#ff8ad0"), Color(1, 0.5, 0.8, 0)], 3.0, 0.4, 0.08, 0.0)
		"dispara":
			Arte.chispas(nivel, C.p3(d.x, d.y, 0.4), 22, [Color("#ffd6f0"), Color("#ff5fa8")], 6.0, 0.6, 0.09)
			temblor = maxf(temblor, 0.3 if d.perfecto else 0.15)
		"escupe":
			Arte.chispas(nivel, C.p3(d.x, d.y, 0.4), 8, [Color("#a6f26e"), Color(0.6, 0.9, 0.4, 0)], 2.0, 0.4, 0.07)
		"tucan":
			temblor = maxf(temblor, 0.15)
		"toma":
			Arte.chispas(nivel, C.p3(d.x, d.y, 0.5), 16, [Color("#ffb020"), Color(1, 0.4, 0.1, 0)], 4.0, 0.5, 0.08)
			flotar("¡TOMA!", C.p3(d.x, d.y + 40.0, 0.9), Color("#ff9a2a"), 64)
		"bonk":
			var p := C.p3(d.x, d.y, 0.8)
			Arte.chispas(nivel, p, 36, [Color("#ffd23f"), Color(1, 0.6, 0.1, 0)], 7.0, 0.8, 0.12)
			Arte.chispas(nivel, p, 18, [Color("#ff5a20"), Color(0.6, 0.2, 0.1, 0)], 5.0, 0.7, 0.14)
			flotar(["¡ZAS!", "¡BONK!", "¡TOING!"][d.hp % 3], p + Vector3(0, 1.0, 0.4), Color("#ff9a2a"), 90)
			temblor = 0.8
		"ko":
			for i in 3:
				Arte.chispas(nivel, C.p3(d.x, d.y, 0.8) + Vector3(-1.5 + i * 1.5, 0, 0), 30, [Color("#ffd23f"), Color("#ff5a6a")], 6.0, 1.2, 0.12)
			temblor = 1.0
		"tapon":
			Arte.chispas(nivel, C.p3(d.x, d.y, 0.5), 10, [Color("#fff3a6"), Color(1, 1, 1, 0)], 3.0, 0.3, 0.06, 0.0)
		"fuera":
			Arte.chispas(nivel, C.p3(d.x, d.y, 0.5), 24, [Color("#c9a46a"), Color(0.8, 0.6, 0.3, 0)], 5.0, 0.6, 0.1)
			temblor = maxf(temblor, 0.3)
		"ayuda":
			var col: Color = {"Gruñón": Color("#ffb05a"), "Manchas": Color("#ffd23f"), "Doña Pluma": Color("#9ad8ff")}.get(d.quien, Color.WHITE)
			flotar("%s: %s" % [d.quien, d.txt], C.p3(C.W / 2.0, d.y + 60.0, 1.0), col, 44)
			if d.quien == "Manchas":
				Arte.chispas(nivel, C.p3(d.x, d.y + 150.0, 0.6), 30, [Color("#9ae8ff"), Color(0.6, 0.9, 1.0, 0)], 6.0, 0.8, 0.1)
			else:
				Arte.chispas(nivel, C.p3(d.x, d.y, 0.5), 14, [col, Color(col, 0.0)], 3.0, 0.6, 0.08, 0.0)
		"casco":
			Arte.chispas(nivel, C.p3(d.x, d.y + 20.0, 0.5), 20, [Color("#a8703a"), Color(0.5, 0.3, 0.1, 0)], 4.0, 0.6, 0.1)
		"plop":
			Arte.chispas(nivel, C.p3(d.get("x", 0.0), d.get("y", 0.0), 0.5), 24, [Color("#fff6e0"), Color(0.7, 0.9, 1.0, 0)], 4.0, 0.8, 0.1, -3.0)
		"llama":
			Arte.chispas(nivel, C.p3(d.x, cam_y / C.K, 0.6), 20, [Color("#ffe060"), Color(1, 0.3, 0.1, 0)], 5.0, 0.6, 0.12, 4.0)
		"bolas":
			Arte.chispas(nivel, C.p3(d.x, d.y - 30.0, 0.8), 18, [Color("#ffb020"), Color(1, 0.3, 0.1, 0)], 4.0, 0.5, 0.1, 0.0)
		"roca":
			Arte.chispas(nivel, C.p3(d.x, d.y, 0.4), 10, [Color("#c8c8d8"), Color(0.6, 0.6, 0.7, 0)], 3.0, 0.5, 0.1)
			temblor = maxf(temblor, 0.2)


func flotar(txt: String, pos: Vector3, col: Color, tam := 56) -> void:
	var l := Arte.letrero(txt, col, tam)
	l.position = pos
	l.pixel_size = 0.008
	add_child(l)
	var tw := create_tween()
	tw.set_parallel(true)
	l.scale = Vector3.ONE * 0.4
	tw.tween_property(l, "scale", Vector3.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(l, "position:y", pos.y + 1.2, 1.0)
	tw.tween_property(l, "modulate:a", 0.0, 0.35).set_delay(0.65)
	tw.tween_property(l, "outline_modulate:a", 0.0, 0.35).set_delay(0.65)
	tw.chain().tween_callback(l.queue_free)
