class_name Arte
## Materiales y piezas 3D hechas por código (no hace falta ningún archivo de arte).
## Estilo: juguete brillante, colores planos y saturados, contornos suaves.

static var _mats := {}
static var _corteza: StandardMaterial3D
static var _corteza_lejos: StandardMaterial3D


static func mat(col: Color, rough := 0.75, emis := 0.0, metal := 0.0) -> StandardMaterial3D:
	var k := "%s|%.2f|%.2f|%.2f" % [col.to_html(), rough, emis, metal]
	if _mats.has(k):
		return _mats[k]
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = metal
	if col.a < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if emis > 0.0:
		m.emission_enabled = true
		m.emission = col
		m.emission_energy_multiplier = emis
	_mats[k] = m
	return m


static func sin_luz(col: Color) -> StandardMaterial3D:
	var k := "U" + col.to_html()
	if _mats.has(k):
		return _mats[k]
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = col
	if col.a < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mats[k] = m
	return m


## Corteza: textura con vetas verticales y nudos, generada al arrancar.
static func corteza() -> StandardMaterial3D:
	if _corteza:
		return _corteza
	var img := Image.create(64, 256, false, Image.FORMAT_RGB8)
	var n := FastNoiseLite.new()
	n.seed = 7
	n.frequency = 0.05
	var oscuro := Color("#2e1709")
	var medio := Color("#5a3217")
	var claro := Color("#8c5a2c")
	for y in 256:
		for x in 64:
			# vetas: ruido estirado en vertical, y que se repite de lado a lado
			var a := float(x) / 64.0 * TAU
			var v := n.get_noise_3d(cos(a) * 18.0, sin(a) * 18.0, y * 0.12)
			var f := n.get_noise_2d(x * 3.0, y * 0.4) * 0.5
			var t := clampf(v * 1.4 + f + 0.5, 0.0, 1.0)
			var c := oscuro.lerp(medio, smoothstep(0.0, 0.55, t)).lerp(claro, smoothstep(0.6, 1.0, t))
			img.set_pixel(x, y, c)
	img.generate_mipmaps()
	var tex := ImageTexture.create_from_image(img)
	_corteza = StandardMaterial3D.new()
	_corteza.albedo_texture = tex
	_corteza.roughness = 0.9
	_corteza.uv1_scale = Vector3(1.0, 1.0, 1.0)
	return _corteza


## Mismo dibujo, para los árboles de fondo (más claro: la bruma de la selva)
static func corteza_lejos(tinte: Color) -> StandardMaterial3D:
	var m := corteza().duplicate() as StandardMaterial3D
	m.albedo_color = tinte
	return m


static func malla(mesh: Mesh, m: Material, padre: Node3D = null, pos := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = m
	mi.position = pos
	if padre:
		padre.add_child(mi)
	return mi


static func esfera(r: float, col: Color, padre: Node3D = null, pos := Vector3.ZERO, seg := 16) -> MeshInstance3D:
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2.0
	s.radial_segments = seg
	s.rings = seg / 2
	return malla(s, mat(col), padre, pos)


static func capsula(r: float, h: float, col: Color, padre: Node3D = null, pos := Vector3.ZERO) -> MeshInstance3D:
	var s := CapsuleMesh.new()
	s.radius = r
	s.height = h
	s.radial_segments = 12
	s.rings = 4
	return malla(s, mat(col), padre, pos)


static func cilindro(rt: float, rb: float, h: float, col_o_mat, padre: Node3D = null, pos := Vector3.ZERO, seg := 12) -> MeshInstance3D:
	var s := CylinderMesh.new()
	s.top_radius = rt
	s.bottom_radius = rb
	s.height = h
	s.radial_segments = seg
	s.rings = 1
	var m: Material = col_o_mat if col_o_mat is Material else mat(col_o_mat)
	return malla(s, m, padre, pos)


## Copa de hojas: varias bolas verdes apelotonadas
static func copa(padre: Node3D, pos: Vector3, tam: float, rng: RandomNumberGenerator, tonos: Array) -> void:
	var n := 5 + rng.randi() % 3
	for i in n:
		var a := rng.randf() * TAU
		var d := rng.randf() * tam * 0.6
		var p := pos + Vector3(cos(a) * d, rng.randf_range(-0.3, 0.5) * tam, sin(a) * d * 0.6)
		var b := esfera(tam * rng.randf_range(0.45, 0.75), tonos[i % tonos.size()], padre, p, 12)
		b.scale = Vector3(1.0, 0.8, 1.0)


## Etiqueta de texto en el mundo (carteles, +1, ¡RÁPIDO!...)
static func letrero(txt: String, col := Color.WHITE, tam := 64) -> Label3D:
	var l := Label3D.new()
	l.text = txt
	l.modulate = col
	l.outline_modulate = Color(0.1, 0.05, 0.0, 1)
	l.font_size = tam
	l.outline_size = maxi(8, tam / 5)
	l.pixel_size = 0.01
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.render_priority = 10
	l.outline_render_priority = 9
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.double_sided = true
	return l


## Partículas de un solo disparo (polvo, chispas, confeti)
static func chispas(padre: Node3D, pos: Vector3, n: int, cols: Array, vel := 4.0, vida := 0.6, tam := 0.12, grav := -9.0) -> void:
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.emitting = false
	p.amount = n
	p.lifetime = vida
	p.explosiveness = 1.0
	p.direction = Vector3.UP
	p.spread = 180.0
	p.initial_velocity_min = vel * 0.4
	p.initial_velocity_max = vel
	p.gravity = Vector3(0, grav, 0)
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.0
	var curva := Curve.new()
	curva.add_point(Vector2(0, 1))
	curva.add_point(Vector2(1, 0))
	p.scale_amount_curve = curva
	var g := Gradient.new()
	g.set_color(0, cols[0])
	g.set_color(1, cols[cols.size() - 1])
	p.color_ramp = g
	var s := SphereMesh.new()
	s.radius = tam
	s.height = tam * 2.0
	s.radial_segments = 6
	s.rings = 3
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	s.material = m
	p.mesh = s
	p.position = pos
	padre.add_child(p)
	p.emitting = true
	p.finished.connect(p.queue_free)
