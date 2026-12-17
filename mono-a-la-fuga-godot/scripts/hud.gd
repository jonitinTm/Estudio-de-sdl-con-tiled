class_name Hud
extends CanvasLayer
## Marcador, barra de progreso, carteles y pantallas (menú, caída, victoria, pausa).
## Todo con letras grandes y botones enormes: se juega con el dedo en un iPad.

signal jugar(nivel: int)
signal seguir
signal repetir
signal menu
signal pausa(si: bool)
signal libre(si: bool)
signal infinito
signal tienda
signal comprar(tipo: String, id: String)   # tipo: mejora, piel, gorro

const AMARILLO := Color("#ffd23f")
const MARRON := Color("#3a1d0c")
const VERDE := Color("#2f7d2a")

var raiz: Control
var juego: Control
var lbl_monedas: Label
var lbl_nivel: Label
var barra: Barra
var cartel: Label
var subcartel: Label
var capa: Control            # pantalla encima del juego (menú, caída, victoria)
var tema: Theme
var btn_pausa: Button
var jefe_fila: HBoxContainer
var lbl_jefe: Label
var corazones: Corazones
var pestana := "mejoras"     # pestaña abierta en la tienda
var _scroll_tienda := 0


# ---------- piezas dibujadas ----------
class Moneda extends Control:
	func _draw() -> void:
		var c := size / 2.0
		var r := minf(size.x, size.y) / 2.0
		draw_circle(c, r, Color("#b8860b"))
		draw_circle(c, r * 0.86, Color("#ffc928"))
		draw_circle(c + Vector2(-r * 0.25, -r * 0.25), r * 0.28, Color("#fff3a6"))


class Estrellas extends Control:
	var n := 0
	var total := 3
	func _draw() -> void:
		var r := size.y / 2.0
		var paso := size.x / total
		for i in total:
			var c := Vector2(paso * (i + 0.5), r)
			var pts := PackedVector2Array()
			for k in 10:
				var a := -PI / 2.0 + k * PI / 5.0
				var rr := r if k % 2 == 0 else r * 0.45
				pts.append(c + Vector2(cos(a), sin(a)) * rr)
			draw_colored_polygon(pts, Color("#ffd23f") if i < n else Color(1, 1, 1, 0.25))
			var borde := pts.duplicate()
			borde.append(pts[0])
			draw_polyline(borde, MARRON if i < n else Color(1, 1, 1, 0.4), 3.0, true)


## Vida del jefe: un corazón por golpe que le falta
class Corazones extends Control:
	var n := 3
	var total := 3
	func _draw() -> void:
		var r := size.y * 0.27
		var paso := size.x / maxf(total, 1)
		for i in total:
			var c := Vector2(paso * (i + 0.5), size.y * 0.42)
			var col := Color("#ff3b5b") if i < n else Color("#4a3f52")
			var pts := PackedVector2Array([c + Vector2(-r * 1.95, 0), c + Vector2(0, r * 2.3), c + Vector2(r * 1.95, 0)])
			draw_circle(c + Vector2(-r, 0), r * 1.05, MARRON)
			draw_circle(c + Vector2(r, 0), r * 1.05, MARRON)
			draw_circle(c + Vector2(-r, 0), r, col)
			draw_circle(c + Vector2(r, 0), r, col)
			draw_colored_polygon(PackedVector2Array([pts[0] + Vector2(-2, 0), pts[1] + Vector2(0, 3), pts[2] + Vector2(2, 0)]), MARRON)
			draw_circle(c + Vector2(-r, 0), r, col)
			draw_circle(c + Vector2(r, 0), r, col)
			draw_colored_polygon(pts, col)
			if i < n:
				draw_circle(c + Vector2(-r * 1.2, -r * 0.3), r * 0.3, Color(1, 1, 1, 0.6))


class Barra extends Control:
	var prog := 0.0
	var gor := 0.0
	var banderas: Array = []     # [fracción, cogida]
	func _draw() -> void:
		var h := size.y
		var rect := Rect2(Vector2(h / 2.0, h * 0.25), Vector2(size.x - h, h * 0.5))
		draw_rect(Rect2(rect.position - Vector2(3, 3), rect.size + Vector2(6, 6)), Color(0, 0, 0, 0.35), true)
		draw_rect(rect, Color(1, 1, 1, 0.25), true)
		draw_rect(Rect2(rect.position, Vector2(rect.size.x * prog, rect.size.y)), Color("#7cf08c"), true)
		for b in banderas:
			var x: float = rect.position.x + rect.size.x * b[0]
			draw_line(Vector2(x, 0), Vector2(x, h), Color.WHITE, 3.0)
			draw_rect(Rect2(Vector2(x, 0), Vector2(h * 0.45, h * 0.3)), Color("#5be36a") if b[1] else Color("#ff9f1c"), true)
		var xg := rect.position.x + rect.size.x * clampf(gor, 0.0, 1.0)
		draw_circle(Vector2(xg, h / 2.0), h * 0.32, Color("#3b3138"))
		draw_circle(Vector2(xg + 3, h / 2.0 - 2), h * 0.08, Color("#ff3a2a"))
		draw_circle(Vector2(xg - 3, h / 2.0 - 2), h * 0.08, Color("#ff3a2a"))
		var xm := rect.position.x + rect.size.x * prog
		draw_circle(Vector2(xm, h / 2.0), h * 0.4, Color("#8a4f24"))
		draw_circle(Vector2(xm, h / 2.0 + 2), h * 0.26, Color("#f2c58e"))
		draw_line(Vector2(rect.end.x, 0), Vector2(rect.end.x, h), Color("#ffd23f"), 5.0)


func _ready() -> void:
	tema = _tema()
	raiz = Control.new()
	raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.theme = tema
	add_child(raiz)
	# --- marcador de juego ---
	juego = Control.new()
	juego.set_anchors_preset(Control.PRESET_FULL_RECT)
	juego.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(juego)
	var arriba := MarginContainer.new()
	arriba.set_anchors_preset(Control.PRESET_TOP_WIDE)
	arriba.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for k in ["left", "right"]:
		arriba.add_theme_constant_override("margin_" + k, 24)
	arriba.add_theme_constant_override("margin_top", 28)
	juego.add_child(arriba)
	var col := VBoxContainer.new()
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	arriba.add_child(col)
	var fila := HBoxContainer.new()
	fila.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fila.add_theme_constant_override("separation", 12)
	col.add_child(fila)
	var mon := Moneda.new()
	mon.custom_minimum_size = Vector2(54, 54)
	mon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fila.add_child(mon)
	lbl_monedas = _label("0", 52)
	fila.add_child(lbl_monedas)
	var hueco := Control.new()
	hueco.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hueco.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fila.add_child(hueco)
	lbl_nivel = _label("", 30)
	lbl_nivel.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	fila.add_child(lbl_nivel)
	btn_pausa = _boton("II", Color("#ffffff"), 40)
	btn_pausa.custom_minimum_size = Vector2(84, 84)
	btn_pausa.pressed.connect(func(): pausa.emit(true))
	fila.add_child(btn_pausa)
	barra = Barra.new()
	barra.custom_minimum_size = Vector2(0, 40)
	barra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(barra)
	jefe_fila = HBoxContainer.new()
	jefe_fila.alignment = BoxContainer.ALIGNMENT_CENTER
	jefe_fila.add_theme_constant_override("separation", 16)
	jefe_fila.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(jefe_fila)
	lbl_jefe = _label("", 40)
	lbl_jefe.add_theme_color_override("font_color", Color("#ff9aa5"))
	jefe_fila.add_child(lbl_jefe)
	corazones = Corazones.new()
	corazones.custom_minimum_size = Vector2(190, 60)
	corazones.mouse_filter = Control.MOUSE_FILTER_IGNORE
	jefe_fila.add_child(corazones)
	jefe_fila.visible = false
	cartel = _label("", 84)
	cartel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	cartel.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cartel.position = Vector2(-400, 250)
	cartel.size = Vector2(800, 120)
	cartel.pivot_offset = Vector2(400, 60)
	juego.add_child(cartel)
	subcartel = _label("", 40)
	subcartel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	subcartel.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subcartel.position = Vector2(-400, 360)
	subcartel.size = Vector2(800, 60)
	juego.add_child(subcartel)
	juego.visible = false


func _tema() -> Theme:
	var t := Theme.new()
	t.default_font_size = 40
	var caja := func(col: Color, borde: Color, radio: int) -> StyleBoxFlat:
		var s := StyleBoxFlat.new()
		s.bg_color = col
		s.border_color = borde
		s.set_border_width_all(6)
		s.set_corner_radius_all(radio)
		s.set_content_margin_all(18)
		s.shadow_color = Color(0, 0, 0, 0.3)
		s.shadow_size = 6
		s.shadow_offset = Vector2(0, 6)
		return s
	t.set_stylebox("normal", "Button", caja.call(AMARILLO, MARRON, 34))
	t.set_stylebox("hover", "Button", caja.call(AMARILLO.lightened(0.15), MARRON, 34))
	t.set_stylebox("pressed", "Button", caja.call(AMARILLO.darkened(0.15), MARRON, 34))
	t.set_stylebox("disabled", "Button", caja.call(Color(0.6, 0.6, 0.6, 0.6), Color(0.3, 0.3, 0.3), 34))
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	t.set_color("font_color", "Button", MARRON)
	t.set_color("font_hover_color", "Button", MARRON)
	t.set_color("font_pressed_color", "Button", MARRON)
	t.set_color("font_disabled_color", "Button", Color(0.2, 0.2, 0.2))
	t.set_stylebox("panel", "PanelContainer", caja.call(Color(0.13, 0.3, 0.16, 0.92), Color("#a6f26e"), 40))
	t.set_color("font_color", "Label", Color.WHITE)
	t.set_color("font_outline_color", "Label", MARRON)
	t.set_constant("outline_size", "Label", 14)
	return t


func _label(txt: String, tam: int) -> Label:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", tam)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _boton(txt: String, col := AMARILLO, tam := 48) -> Button:
	var b := Button.new()
	b.text = txt
	b.add_theme_font_size_override("font_size", tam)
	if col != AMARILLO:
		for k in ["normal", "hover", "pressed"]:
			var s := (tema.get_stylebox(k, "Button") as StyleBoxFlat).duplicate() as StyleBoxFlat
			s.bg_color = col if k == "normal" else (col.lightened(0.15) if k == "hover" else col.darkened(0.15))
			b.add_theme_stylebox_override(k, s)
	return b


# ---------- marcador ----------
func en_juego(si: bool, nombre := "") -> void:
	juego.visible = si
	if nombre != "":
		lbl_nivel.text = nombre


func actualizar(sim: Sim) -> void:
	lbl_monedas.text = str(sim.run.coins)
	# modo infinito: no hay meta, se cuentan los metros
	barra.visible = not sim.run.inf
	if sim.run.inf:
		lbl_nivel.text = "%d m" % sim.metros()
		jefe_fila.visible = false
		return
	var fin: float = sim.w.finish
	barra.prog = clampf(sim.run.max / fin, 0.0, 1.0)
	barra.gor = clampf(sim.gor.y / fin, 0.0, 1.0)
	barra.banderas = sim.w.cps.map(func(c): return [c.y / fin, c.got])
	barra.queue_redraw()
	jefe_fila.visible = sim.run.jefe
	if sim.run.jefe:
		lbl_jefe.text = C.JEFES[sim.run.lvl].n
		if corazones.n != sim.gor.hp or corazones.total != sim.gor.hpmax:
			corazones.n = maxi(0, sim.gor.hp)
			corazones.total = sim.gor.hpmax
			corazones.queue_redraw()
			corazones.pivot_offset = corazones.size / 2.0
			corazones.scale = Vector2(1.4, 1.4)
			create_tween().tween_property(corazones, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK)


func anunciar(txt: String, col := AMARILLO, sub := "") -> void:
	cartel.text = txt
	cartel.add_theme_color_override("font_color", col)
	subcartel.text = sub
	cartel.scale = Vector2(0.3, 0.3)
	cartel.modulate.a = 1.0
	subcartel.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_property(cartel, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(1.1)
	tw.set_parallel(true)
	tw.tween_property(cartel, "modulate:a", 0.0, 0.35)
	tw.tween_property(subcartel, "modulate:a", 0.0, 0.35)


# ---------- pantallas ----------
func _pantalla() -> VBoxContainer:
	cerrar()
	capa = Control.new()
	capa.set_anchors_preset(Control.PRESET_FULL_RECT)
	raiz.add_child(capa)
	var fondo := ColorRect.new()
	fondo.color = Color(0.02, 0.08, 0.04, 0.45)
	fondo.set_anchors_preset(Control.PRESET_FULL_RECT)
	capa.add_child(fondo)
	var centro := CenterContainer.new()
	centro.set_anchors_preset(Control.PRESET_FULL_RECT)
	capa.add_child(centro)
	var panel := PanelContainer.new()
	centro.add_child(panel)
	var caja := VBoxContainer.new()
	caja.add_theme_constant_override("separation", 22)
	caja.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(caja)
	panel.scale = Vector2(0.85, 0.85)
	panel.modulate.a = 0.0
	panel.pivot_offset = Vector2(300, 300)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(panel, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(panel, "modulate:a", 1.0, 0.2)
	return caja


func cerrar() -> void:
	if capa:
		capa.queue_free()
		capa = null


func _centrado(l: Label) -> Label:
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


## prog: hasta qué etapa de C.ORDEN se puede jugar; sig: la etapa que toca;
## modo_libre: se puede elegir cualquier nivel
func pantalla_menu(estrellas: Dictionary, prog: int, monedas: int, sig: int, modo_libre := false, record := -1) -> void:
	en_juego(false)
	var caja := _pantalla()
	caja.add_theme_constant_override("separation", 14)
	caja.add_child(_centrado(_label("MONO A LA FUGA", 54)))
	var sub := _centrado(_label("Monedas: %d" % monedas + ("    Récord: %d m" % record if record > 0 else ""), 28))
	sub.add_theme_color_override("font_color", Color("#fff6c2"))
	caja.add_child(sub)
	if modo_libre:
		prog = C.ORDEN.size() - 1
	var abierto := func(n: int) -> bool: return C.ORDEN.find(n) <= prog
	# los mundos van en una lista que se desliza con el dedo
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(500, 620)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.scroll_deadzone = 12
	caja.add_child(scroll)
	var lista := VBoxContainer.new()
	lista.add_theme_constant_override("separation", 12)
	lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(lista)
	var foco: Control = null
	for mi in C.MUNDOS.size():
		var md: Dictionary = C.MUNDOS[mi]
		var tit := _centrado(_label(md.n, 32))
		tit.add_theme_color_override("font_color", Color("#ffd23f") if abierto.call(md.desde) else Color(1, 1, 1, 0.5))
		lista.add_child(tit)
		var rejilla := GridContainer.new()
		rejilla.columns = 4
		rejilla.add_theme_constant_override("h_separation", 14)
		rejilla.add_theme_constant_override("v_separation", 10)
		rejilla.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		lista.add_child(rejilla)
		for n in range(md.desde, md.hasta + 1):
			var v := VBoxContainer.new()
			v.add_theme_constant_override("separation", 2)
			var si: bool = abierto.call(n)
			var b := _boton(str(n), AMARILLO if si else Color(0.55, 0.55, 0.55), 46)
			b.custom_minimum_size = Vector2(110, 86)
			b.disabled = not si
			b.mouse_filter = Control.MOUSE_FILTER_PASS   # deja deslizar la lista con el dedo
			b.pressed.connect(func(): jugar.emit(n))
			v.add_child(b)
			var e := Estrellas.new()
			e.n = estrellas.get(str(n), 0)
			e.custom_minimum_size = Vector2(110, 28)
			v.add_child(e)
			rejilla.add_child(v)
			if n == sig:
				foco = v
		# el jefe de este mundo, al final de su rejilla
		for k in C.JEFES:
			if C.JEFES[k].mundo != mi:
				continue
			var si: bool = abierto.call(k)
			var hecho: bool = int(estrellas.get(str(k), 0)) > 0
			var bj := _boton(("JEFE FINAL: " if C.JEFES[k].get("dragon", false) else "JEFE: ") + C.JEFES[k].n.to_upper() + ("  ¡K.O.!" if hecho else ""), Color("#ff8a9a") if si else Color(0.55, 0.55, 0.55), 38)
			bj.custom_minimum_size = Vector2(0, 86)
			bj.disabled = not si
			bj.mouse_filter = Control.MOUSE_FILTER_PASS
			bj.pressed.connect(func(): jugar.emit(k))
			lista.add_child(bj)
			if k == sig:
				foco = bj
	if foco:
		var f := foco
		get_tree().process_frame.connect(func(): if is_instance_valid(f): scroll.ensure_control_visible(f), CONNECT_ONE_SHOT)
	# modo libre: abre todos los niveles para elegir el que quieras
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 14)
	fila.alignment = BoxContainer.ALIGNMENT_CENTER
	caja.add_child(fila)
	var bl := _boton("Libre: " + ("SÍ" if modo_libre else "NO"), Color("#9fd8ff") if modo_libre else Color("#ffffff"), 30)
	bl.pressed.connect(func(): libre.emit(not modo_libre))
	fila.add_child(bl)
	# modo infinito: se abre al pasar el nivel 1 (o con el modo libre)
	var inf_ok: bool = modo_libre or int(estrellas.get("1", 0)) > 0
	var bi := _boton("INFINITO", Color("#c9a0ff") if inf_ok else Color(0.55, 0.55, 0.55), 28)
	bi.disabled = not inf_ok
	bi.tooltip_text = "" if inf_ok else "Pasa el nivel 1"
	bi.pressed.connect(func(): infinito.emit())
	fila.add_child(bi)
	var bt := _boton("TIENDA", Color("#ffb05a"), 28)
	bt.pressed.connect(func(): tienda.emit())
	fila.add_child(bt)
	var b2 := _boton("¡A JUGAR! (%s)" % C.nombre_etapa(sig).to_lower(), Color("#7cf08c"), 46)
	b2.custom_minimum_size = Vector2(0, 110)
	b2.pressed.connect(func(): jugar.emit(sig))
	caja.add_child(b2)


## vida: contra un jefe ya golpeado, los golpes que le quedan (-1 si no)
func pantalla_caida(causa: String, hay_bandera: bool, nivel: int, vida := -1) -> void:
	var caja := _pantalla()
	var txt: String = C.PERS[C.bicho(nivel)].pilla if causa == "gorila" else C.CAUSAS.get(causa, "¡Ay!")
	if causa == "roca" and C.es_jefe(nivel):
		txt = C.JEFES[nivel].golpe
	caja.add_child(_centrado(_label(txt, 52)))
	if vida > 0:
		hay_bandera = true
	var lema := " (desde la bandera)" if hay_bandera else ""
	if vida > 0:
		lema = " (le quedan %d)" % vida
	var b := _boton("¡OTRA VEZ!" + lema, Color("#7cf08c"), 46)
	b.custom_minimum_size = Vector2(560, 130)
	b.pressed.connect(func(): seguir.emit())
	caja.add_child(b)
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 18)
	fila.alignment = BoxContainer.ALIGNMENT_CENTER
	caja.add_child(fila)
	if hay_bandera:
		var b2 := _boton("Desde el principio", AMARILLO, 32)
		b2.pressed.connect(func(): repetir.emit())
		fila.add_child(b2)
	var b3 := _boton("Menú", Color("#ffffff"), 32)
	b3.pressed.connect(func(): menu.emit())
	fila.add_child(b3)


# ---------- tienda ----------
## g: la partida guardada (monedas, mejoras, pieles, gorros, piel, gorro, estrellas, record)
func pantalla_tienda(g: Dictionary) -> void:
	cerrar()
	capa = Control.new()
	capa.set_anchors_preset(Control.PRESET_FULL_RECT)
	raiz.add_child(capa)
	# arriba queda a la vista Tico en 3D, probándose lo que elijas
	var panel := PanelContainer.new()
	panel.anchor_left = 0.0
	panel.anchor_right = 1.0
	panel.anchor_top = 0.38
	panel.anchor_bottom = 1.0
	panel.offset_left = 14
	panel.offset_right = -14
	panel.offset_bottom = -14
	capa.add_child(panel)
	var caja := VBoxContainer.new()
	caja.add_theme_constant_override("separation", 12)
	panel.add_child(caja)
	var cab := HBoxContainer.new()
	cab.add_theme_constant_override("separation", 10)
	caja.add_child(cab)
	cab.add_child(_label("TIENDA", 50))
	var hueco := Control.new()
	hueco.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cab.add_child(hueco)
	var mon := Moneda.new()
	mon.custom_minimum_size = Vector2(44, 44)
	mon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	cab.add_child(mon)
	cab.add_child(_label(str(int(g.monedas)), 44))
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 12)
	caja.add_child(tabs)
	for k in [["mejoras", "Mejoras"], ["disfraces", "Disfraces"]]:
		var b := _boton(k[1], AMARILLO if pestana == k[0] else Color(1, 1, 1, 0.55), 32)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func():
			pestana = k[0]
			pantalla_tienda(g))
		tabs.add_child(b)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.scroll_deadzone = 12
	caja.add_child(scroll)
	var lista := VBoxContainer.new()
	lista.add_theme_constant_override("separation", 14)
	lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(lista)
	if pestana == "mejoras":
		_lista_mejoras(lista, g)
	else:
		_lista_disfraces(lista, g)
	# al comprar, la lista se queda donde estaba
	var pos := _scroll_tienda
	get_tree().process_frame.connect(func(): if is_instance_valid(scroll): scroll.scroll_vertical = pos, CONNECT_ONE_SHOT)
	scroll.get_v_scroll_bar().value_changed.connect(func(v): _scroll_tienda = int(v))
	var bv := _boton("Volver", Color("#ffffff"), 34)
	bv.pressed.connect(func():
		_scroll_tienda = 0
		menu.emit())
	caja.add_child(bv)


func _lista_mejoras(lista: VBoxContainer, g: Dictionary) -> void:
	for mj in C.MEJORAS:
		var l: int = int(g.mejoras.get(mj.id, 0))
		var lleno: bool = l >= mj.max
		var c := C.coste(mj, l)
		var fila := HBoxContainer.new()
		fila.add_theme_constant_override("separation", 10)
		lista.add_child(fila)
		var txt := VBoxContainer.new()
		txt.add_theme_constant_override("separation", 0)
		txt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fila.add_child(txt)
		txt.add_child(_label("%s  %d/%d" % [mj.n, l, mj.max], 30))
		var d := _label(mj.d, 21)
		d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		d.add_theme_color_override("font_color", Color("#fff6c2"))
		d.add_theme_constant_override("outline_size", 8)
		txt.add_child(d)
		var ef := _label(C.efecto(mj.id, l) + ("  (máximo)" if lleno else "  ➜  " + C.efecto(mj.id, l + 1)), 23)
		ef.add_theme_color_override("font_color", Color("#9fffb0"))
		ef.add_theme_constant_override("outline_size", 8)
		txt.add_child(ef)
		var b := _boton("MÁX" if lleno else str(c), Color("#9fffb0") if lleno else AMARILLO, 32)
		b.custom_minimum_size = Vector2(150, 90)
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		b.disabled = lleno or int(g.monedas) < c
		if not lleno:
			b.icon = _icono_moneda()
		var id: String = mj.id
		b.pressed.connect(func(): comprar.emit("mejora", id))
		fila.add_child(b)
		if not lleno and int(g.monedas) < c:
			var f := _label("Te faltan %d" % (c - int(g.monedas)), 20)
			f.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			f.add_theme_constant_override("outline_size", 8)
			lista.add_child(f)


func _lista_disfraces(lista: VBoxContainer, g: Dictionary) -> void:
	for sec in [["Pieles", C.PIELES, "piel", g.pieles, g.piel], ["Gorros", C.GORROS, "gorro", g.gorros, g.gorro]]:
		var tit := _label(sec[0], 32)
		tit.add_theme_color_override("font_color", AMARILLO)
		lista.add_child(tit)
		var rej := GridContainer.new()
		rej.columns = 3
		rej.add_theme_constant_override("h_separation", 10)
		rej.add_theme_constant_override("v_separation", 10)
		lista.add_child(rej)
		for x in sec[1]:
			var tiene: bool = (sec[3] as Array).has(x.id)
			var puesto: bool = sec[4] == x.id
			var estado := ""
			if puesto:
				estado = "PUESTO"
			elif tiene:
				estado = "Ponerlo"
			elif x.has("premio"):
				estado = C.PREMIOS[x.premio]
			else:
				estado = "%d monedas" % x.c
			var col := Color("#7cf08c") if puesto else (AMARILLO if tiene else Color(1, 1, 1, 0.8))
			if sec[2] == "piel" and x.pel.size() > 0:
				col = Color(x.pel[1]).lerp(Color.WHITE, 0.25)
			elif sec[2] == "piel":
				col = Color("#ff9ad8")
			var b := _boton(x.n + "\n" + estado, col, 21)
			b.custom_minimum_size = Vector2(190, 108)
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			if puesto:
				var st := (b.get_theme_stylebox("normal") as StyleBoxFlat).duplicate() as StyleBoxFlat
				st.border_color = Color("#2bff6a")
				st.set_border_width_all(9)
				b.add_theme_stylebox_override("normal", st)
			var oscuro := col.get_luminance() < 0.45
			if oscuro:
				for k in ["font_color", "font_hover_color", "font_pressed_color"]:
					b.add_theme_color_override(k, Color.WHITE)
			b.disabled = not tiene and (x.has("premio") or int(g.monedas) < int(x.get("c", 0)))
			var tipo: String = sec[2]
			var id: String = x.id
			b.pressed.connect(func(): comprar.emit(tipo, id))
			rej.add_child(b)


var _tex_moneda: ImageTexture
func _icono_moneda() -> ImageTexture:
	if _tex_moneda:
		return _tex_moneda
	var n := 34
	var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
	for y in n:
		for x in n:
			var d := Vector2(x - n / 2.0 + 0.5, y - n / 2.0 + 0.5).length()
			var col := Color(0, 0, 0, 0)
			if d < n / 2.0:
				col = Color("#b8860b")
			if d < n / 2.0 - 3.0:
				col = Color("#ffc928")
			if Vector2(x - n * 0.38, y - n * 0.38).length() < 4.0:
				col = Color("#fff3a6")
			img.set_pixel(x, y, col)
	_tex_moneda = ImageTexture.create_from_image(img)
	return _tex_moneda


## Fin de una partida del modo infinito: altura, récord y monedas
func pantalla_fin_inf(txt: String, metros: int, record: int, nuevo: bool, monedas: int) -> void:
	var caja := _pantalla()
	caja.add_child(_centrado(_label("¡NUEVO RÉCORD!" if nuevo else txt, 56)))
	var alto := _centrado(_label("%d m" % metros, 110))
	alto.add_theme_color_override("font_color", AMARILLO)
	caja.add_child(alto)
	var rec := _centrado(_label("Récord: %d m" % record, 36))
	rec.add_theme_color_override("font_color", Color("#fff6c2"))
	caja.add_child(rec)
	caja.add_child(_centrado(_label("Monedas: +%d" % monedas, 30)))
	var b := _boton("¡OTRA VEZ!", Color("#7cf08c"), 46)
	b.custom_minimum_size = Vector2(560, 130)
	b.pressed.connect(func(): repetir.emit())
	caja.add_child(b)
	var b3 := _boton("Menú", Color("#ffffff"), 32)
	b3.pressed.connect(func(): menu.emit())
	var cen := CenterContainer.new()
	cen.add_child(b3)
	caja.add_child(cen)


## sig: la etapa siguiente (0 si no hay más)
func pantalla_victoria(nivel: int, estrellas: int, monedas: int, total: int, sig: int) -> void:
	var caja := _pantalla()
	var jefe := C.es_jefe(nivel)
	caja.add_child(_centrado(_label("¡%s K.O.!" % C.JEFES[nivel].n.to_upper() if jefe else "¡ESCAPASTE!", 72 if jefe else 80)))
	var e := Estrellas.new()
	e.n = estrellas
	e.custom_minimum_size = Vector2(420, 120)
	var cen := CenterContainer.new()
	cen.add_child(e)
	caja.add_child(cen)
	if jefe and C.JEFES[nivel].get("dragon", false):
		# final de la historia: Ascuas solo tenía frío
		var cuento := _centrado(_label("¡Era un dragoncito con frío!\nSolo quería calentarse.\nAhora todos sois amigos.", 36))
		cuento.add_theme_color_override("font_color", Color("#fff6c2"))
		caja.add_child(cuento)
		caja.add_child(_centrado(_label("Monedas: %d" % monedas, 30)))
	elif jefe:
		caja.add_child(_centrado(_label("Monedas: %d" % monedas, 36)))
		var nuevo := _centrado(_label("¡Se abre el mundo %d!" % (C.JEFES[nivel].mundo + 2), 34))
		nuevo.add_theme_color_override("font_color", Color("#fff6c2"))
		if C.JEFES[nivel].mundo + 1 < C.MUNDOS.size():
			caja.add_child(nuevo)
	else:
		caja.add_child(_centrado(_label("Monedas: %d / %d" % [monedas, total], 36)))
		var pistas := _centrado(_label("Estrellas: escapar, 70% de monedas y no caerse", 24))
		pistas.add_theme_color_override("font_color", Color("#fff6c2"))
		caja.add_child(pistas)
	if sig > 0:
		var b := _boton("¡A POR EL JEFE!" if C.es_jefe(sig) else "¡SIGUIENTE NIVEL!", Color("#ff8a9a") if C.es_jefe(sig) else Color("#7cf08c"), 48)
		b.custom_minimum_size = Vector2(560, 130)
		b.pressed.connect(func(): jugar.emit(sig))
		caja.add_child(b)
	else:
		caja.add_child(_centrado(_label("¡FIN! ¡Has salvado la selva!", 40)))
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 18)
	fila.alignment = BoxContainer.ALIGNMENT_CENTER
	caja.add_child(fila)
	var b2 := _boton("Repetir", AMARILLO, 34)
	b2.pressed.connect(func(): jugar.emit(nivel))
	fila.add_child(b2)
	var b3 := _boton("Menú", Color("#ffffff"), 34)
	b3.pressed.connect(func(): menu.emit())
	fila.add_child(b3)


func pantalla_pausa() -> void:
	var caja := _pantalla()
	caja.add_child(_centrado(_label("Pausa", 72)))
	var b := _boton("SEGUIR JUGANDO", Color("#7cf08c"), 46)
	b.custom_minimum_size = Vector2(520, 120)
	b.pressed.connect(func(): pausa.emit(false))
	caja.add_child(b)
	var b3 := _boton("Menú", Color("#ffffff"), 34)
	b3.pressed.connect(func(): menu.emit())
	caja.add_child(b3)
