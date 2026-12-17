extends Node3D
## Une todo: simulación, vista 3D, marcador, sonido, guardado y controles.
## Un toque = saltar. Mantener = agarrarse a la liana. Soltar = salir disparado.
##
## Opciones para pruebas (después de "--"):
##   --nivel=N      empieza directamente en el nivel N
##   --bot          juega solo (jugador automático)
##   --capturas=DIR guarda una captura cada --cada=S segundos
##   --salir=S      cierra el juego a los S segundos
##   --tienda[=mejoras|disfraces]  abre la tienda

const GUARDADO := "user://mono3d.json"

var sim: Sim
var vista: Vista
var hud: Hud
var son: Sonido
var bot: BotIA
var estado := "menu"           # menu, juego, caida, victoria, pausa
var guardado := {"estrellas": {}, "monedas": 0, "prog": 0, "libre": false, "record": 0,
	"mejoras": {}, "pieles": ["clasico"], "gorros": ["nada"], "piel": "clasico", "gorro": "nada"}   # prog: índice en C.ORDEN
var lento := 0.0               # cámara lenta al caer
var nivel := 1
var args := {}
var _t_cap := 0.0
var _n_cap := 0
var _t_total := 0.0


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		var kv: PackedStringArray = a.trim_prefix("--").split("=")
		args[kv[0]] = kv[1] if kv.size() > 1 else "1"
	_cargar()
	vista = Vista.new()
	add_child(vista)
	son = Sonido.new()
	add_child(son)
	hud = Hud.new()
	add_child(hud)
	hud.jugar.connect(empezar)
	hud.infinito.connect(func(): empezar(C.INF))
	hud.tienda.connect(_tienda)
	hud.comprar.connect(_comprar)
	hud.seguir.connect(_seguir)
	hud.repetir.connect(func(): empezar(nivel))
	hud.menu.connect(_menu)
	hud.pausa.connect(_pausa)
	hud.libre.connect(func(si: bool):
		guardado.libre = si
		_guardar()
		_menu())
	sim = Sim.new()
	sim.ev.connect(_evento)
	_premios()
	vista.mono.vestir(str(guardado.piel), str(guardado.gorro))
	if args.has("nivel"):
		empezar(int(args.nivel))
	else:
		_menu()
		if args.has("tienda"):
			hud.pestana = "disfraces" if args.tienda == "disfraces" else "mejoras"
			_tienda()


func _menu() -> void:
	son.tocar("boton")
	estado = "menu"
	vista.tienda = false
	# de fondo se ve la etapa siguiente, con Tico esperando
	nivel = _siguiente()
	sim.empezar(nivel)
	vista.construir(sim.w)
	hud.pantalla_menu(guardado.estrellas, int(guardado.prog), int(guardado.monedas), nivel, bool(guardado.get("libre", false)), int(guardado.get("record", 0)))
	son.musica_on(false)


## La primera etapa abierta que aún no se ha ganado (o la última abierta)
func _siguiente() -> int:
	var prog := mini(int(guardado.prog), C.ORDEN.size() - 1)
	for i in prog + 1:
		if int(guardado.estrellas.get(str(C.ORDEN[i]), 0)) == 0:
			return C.ORDEN[i]
	return C.ORDEN[prog]


func empezar(n: int) -> void:
	son.tocar("boton")
	nivel = n
	vista.tienda = false
	sim.mej = _mejoras()
	sim.empezar(n)
	vista.construir(sim.w)
	if args.has("bot"):
		bot = BotIA.new(sim)
	estado = "juego"
	lento = 0.0
	hud.cerrar()
	hud.en_juego(true, "0 m" if n == C.INF else ("¡Jefe!" if C.es_jefe(n) else "Nivel %d" % n))
	var md: Dictionary = C.MUNDOS[C.mundo_de(n)]
	if n == C.INF:
		var rec := int(guardado.get("record", 0))
		hud.anunciar("MODO INFINITO", Color("#c9a0ff"), "¡Sube todo lo que puedas!" + ("  Récord: %d m" % rec if rec > 0 else ""))
	elif C.es_jefe(n) and C.JEFES[n].get("dragon", false):
		hud.anunciar("¡JEFE FINAL: %s!" % C.JEFES[n].n.to_upper(), Color("#ff8a5a"), "Tus amigos te ayudan: ¡dale %d veces!" % C.JEFES[n].hp)
	elif C.es_jefe(n):
		hud.anunciar("¡JEFE: %s!" % C.JEFES[n].n.to_upper(), Color("#ff8a9a"), "Coge cocos bomba: ¡dale %d veces!" % C.JEFES[n].hp)
	elif n == md.desde:
		hud.anunciar(md.n.split(":")[0].to_upper(), Hud.AMARILLO, "¡Te persigue %s!" % C.PERS[md.bicho].n)
	else:
		hud.anunciar("NIVEL %d" % n, Hud.AMARILLO, C.LEVELS[n - 1].n)
	son.musica_on(true)


func _seguir() -> void:
	son.tocar("boton")
	sim.desde_bandera()
	estado = "juego"
	lento = 0.0
	hud.cerrar()
	hud.en_juego(true)
	hud.anunciar("¡SIGUE!", Color("#7dff8a"))
	son.musica_on(true)


func _pausa(si: bool) -> void:
	if si and estado == "juego":
		estado = "pausa"
		hud.pantalla_pausa()
		son.musica_on(false)
	elif not si and estado == "pausa":
		estado = "juego"
		hud.cerrar()
		son.musica_on(true)


# ---------- controles: un solo botón (toque, ratón o espacio) ----------
func _unhandled_input(e: InputEvent) -> void:
	if estado != "juego":
		return
	var pulsa := false
	var suelta := false
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		pulsa = e.pressed
		suelta = not e.pressed
	elif e is InputEventKey and not e.echo and e.keycode in [KEY_SPACE, KEY_UP, KEY_W]:
		pulsa = e.pressed
		suelta = not e.pressed
	if pulsa:
		sim.pulsar()
	elif suelta:
		sim.soltar_boton()


func _physics_process(dt: float) -> void:
	if estado == "juego" or estado == "caida" or estado == "victoria":
		var k := 1.0
		if lento > 0.0:
			lento -= dt
			k = 0.3
		if bot and estado == "juego":
			bot.decide(dt * k)
		sim.paso(dt * k)


func _process(dt: float) -> void:
	_t_total += dt
	vista.actualizar(sim, dt, estado == "juego")
	if estado == "juego":
		hud.actualizar(sim)
	_automatico(dt)


# ---------- lo que pasa en la partida ----------
func _evento(tipo: String, d: Dictionary) -> void:
	vista.efecto(tipo, d)
	match tipo:
		"salto":
			son.tocar("salto", 1.0 + minf(d.chain, 8) * 0.06)
		"aterriza":
			son.tocar("aterriza")
		"moneda":
			son.tocar("moneda", 1.0 + minf(d.combo, 12) * 0.04)
		"agarra":
			son.tocar("agarra")
		"suelta":
			son.tocar("suelta")
		"boing":
			son.tocar("boing")
		"ruge":
			son.tocar("ruge")
		"pop":
			son.tocar("pop", 1.2)
		"traga":
			son.tocar("traga")
		"dispara":
			son.tocar("dispara", 1.2 if d.perfecto else 1.0)
		"escupe":
			son.tocar("escupe")
		"sisea":
			son.tocar("sisea")
		"aviso_coco", "aviso_tucan":
			son.tocar("aviso")
		"coco_cae":
			son.tocar("coco")
		"tucan":
			son.tocar("tucan")
		"toma":
			son.tocar("toma")
		"bonk":
			son.tocar("bonk")
			lento = 0.25
			if d.hp > 0:
				var txt := "¡Le quedan %d!" % d.hp if d.hp > 1 else "¡Solo uno más!"
				hud.anunciar(["¡ZAS!", "¡BONK!", "¡TOING!"][d.hp % 3], Color("#ff9a2a"), txt + ("  ¡Se enfada!" if d.hp == 1 else ""))
		"ko":
			son.tocar("ko")
			lento = 0.6
			hud.anunciar("¡K.O.!", Hud.AMARILLO)
		"aviso_roca":
			son.tocar("aviso")
			son.tocar("ruge", 1.3)
		"roca":
			son.tocar("roca")
		"cazador":
			son.tocar("aviso")
		"fijado":
			son.tocar("fijado")
		"tapon":
			son.tocar("tapon")
		"carga":
			son.tocar("carga" if d.tipo == "llama" else "aviso")
		"llama":
			son.tocar("llama")
			vista.temblor = maxf(vista.temblor, 0.3)
		"bolas":
			son.tocar("bolas")
		"plop":
			son.tocar("plop")
			hud.anunciar("¡PLOP!", Color("#9ad8ff"), "¡La burbuja te salvó!")
		"casco":
			son.tocar("bonk", 1.7)
			hud.anunciar("¡CLONC!", Color("#ffb05a"), "El casco de coco te salvó" + (" (queda 1)" if d.quedan == 1 else ""))
		"ayuda":
			son.tocar("ayuda")
		"zona":
			son.tocar("ruge")
			hud.anunciar("¡Ahora te persigue %s!" % C.PERS[d.bicho].n, Hud.AMARILLO, ["De vuelta a la selva", "La selva profunda", "¡Se hace de noche!"][d.i])
		"metros":
			son.tocar("bandera")
			hud.anunciar("%d m" % d.m, Color("#7cf08c"), "¡MÁS RÁPIDO!")
		"fuera":
			son.tocar("bonk", 1.4)
			hud.anunciar("¡FUERA, CAZADOR!", Color("#7dff8a"), "+3 monedas")
		"bandera":
			son.tocar("bandera")
			hud.anunciar("¡BANDERA!", Color("#7dff8a"), "Si caes, sigues desde aquí")
		"muerte":
			son.tocar("muerte")
			son.musica_on(false)
			estado = "caida"
			lento = 1.2
			var causa: String = d.causa
			if sim.run.inf:
				_fin_infinito(causa)
				return
			get_tree().create_timer(1.3).timeout.connect(func():
				if estado == "caida":
					if bot:
						_seguir()
					else:
						var vida: int = sim.gor.hp if sim.run.jefe and sim.gor.hp < sim.gor.hpmax else -1
						hud.pantalla_caida(causa, sim.cp != null, nivel, vida))
		"gana":
			son.tocar("gana")
			estado = "victoria"
			var est := 3 if sim.run.jefe else sim.estrellas()
			var k := str(nivel)
			guardado.estrellas[k] = maxi(int(guardado.estrellas.get(k, 0)), est)
			guardado.monedas = int(guardado.monedas) + int(sim.run.coins)
			_anunciar_premios()
			var i := C.ORDEN.find(nivel)
			var sig: int = C.ORDEN[i + 1] if i + 1 < C.ORDEN.size() else 0
			guardado.prog = maxi(int(guardado.prog), mini(i + 1, C.ORDEN.size() - 1))
			guardado.prog_id = C.ORDEN[int(guardado.prog)]
			_guardar()
			if not sim.run.jefe:
				hud.anunciar("¡META!", Hud.AMARILLO)
			get_tree().create_timer(1.4).timeout.connect(func():
				if estado == "victoria":
					hud.pantalla_victoria(nivel, est, int(sim.run.coins), sim.w.total, sig))


## Modo infinito: al caer se acaba la partida. Se guardan las monedas y el récord de altura.
func _fin_infinito(causa: String) -> void:
	var metros := sim.metros()
	var rec := int(guardado.get("record", 0))
	var nuevo := metros > rec and metros > 0
	if nuevo:
		guardado.record = metros
	guardado.monedas = int(guardado.monedas) + int(sim.run.coins)
	_anunciar_premios()
	_guardar()
	var txt: String = C.PERS[C.MUNDOS[sim.run.zona].bicho].pilla if causa == "gorila" else C.CAUSAS.get(causa, "¡Ay!")
	var monedas: int = sim.run.coins
	get_tree().create_timer(1.3).timeout.connect(func():
		if estado == "caida":
			if bot:
				empezar(C.INF)
			else:
				hud.pantalla_fin_inf(txt, metros, int(guardado.record), nuevo, monedas))


# ---------- tienda ----------
func _mejoras() -> Dictionary:
	var d := {}
	for k in guardado.mejoras:
		d[k] = int(guardado.mejoras[k])
	return d


func _tienda() -> void:
	son.tocar("boton")
	estado = "tienda"
	vista.tienda = true
	hud.pantalla_tienda(guardado)


func _comprar(tipo: String, id: String) -> void:
	var mon := int(guardado.monedas)
	if tipo == "mejora":
		for mj in C.MEJORAS:
			if mj.id == id:
				var l := int(guardado.mejoras.get(id, 0))
				var c := C.coste(mj, l)
				if l < mj.max and mon >= c:
					guardado.monedas = mon - c
					guardado.mejoras[id] = l + 1
					son.tocar("bandera")
	else:
		var lista: Array = C.PIELES if tipo == "piel" else C.GORROS
		var tiene: Array = guardado.pieles if tipo == "piel" else guardado.gorros
		for x in lista:
			if x.id != id:
				continue
			if not tiene.has(id):
				if x.has("premio") or mon < int(x.c):
					return
				guardado.monedas = mon - int(x.c)
				tiene.append(id)
				son.tocar("bandera")
			else:
				son.tocar("boton")
			guardado[tipo] = id
		vista.mono.vestir(str(guardado.piel), str(guardado.gorro))
	_guardar()
	hud.pantalla_tienda(guardado)


## Disfraces de premio: vencer a los jefes y llegar alto en el infinito. Devuelve los nuevos.
func _premios() -> Array:
	var nuevos := []
	for sec in [[C.PIELES, guardado.pieles], [C.GORROS, guardado.gorros]]:
		for x in sec[0]:
			if not x.has("premio") or (sec[1] as Array).has(x.id):
				continue
			var ok := false
			if x.premio == "inf300":
				ok = int(guardado.get("record", 0)) >= 300
			else:
				ok = int(guardado.estrellas.get(x.premio, 0)) > 0
			if ok:
				sec[1].append(x.id)
				nuevos.append(x.n)
	return nuevos


func _anunciar_premios() -> void:
	var nuevos := _premios()
	if nuevos.size() > 0:
		get_tree().create_timer(0.5).timeout.connect(func():
			hud.anunciar("¡PREMIO!", Color("#ff9ad8"), "Nuevo disfraz: " + ", ".join(nuevos) + " (en la tienda)"))


# ---------- guardado ----------
func _cargar() -> void:
	if not FileAccess.file_exists(GUARDADO):
		return
	var f := FileAccess.open(GUARDADO, FileAccess.READ)
	var d = JSON.parse_string(f.get_as_text())
	if d is Dictionary:
		for k in d:
			guardado[k] = d[k]
	# partidas guardadas antes de los jefes: "hasta" era el último nivel abierto
	if not guardado.has("prog") or (guardado.has("hasta") and int(guardado.prog) == 0):
		guardado.prog = maxi(0, C.ORDEN.find(int(guardado.get("hasta", 1))))
	guardado.erase("hasta")
	# "prog_id" guarda la etapa (no su posición): así no cambia al meter jefes nuevos en el orden
	if guardado.has("prog_id"):
		guardado.prog = maxi(0, C.ORDEN.find(int(guardado.prog_id)))


func _guardar() -> void:
	var f := FileAccess.open(GUARDADO, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(guardado))


# ---------- capturas automáticas (para probar sin pantalla) ----------
func _automatico(dt: float) -> void:
	if args.has("capturas"):
		_t_cap += dt
		if _t_cap >= float(args.get("cada", "2")):
			_t_cap = 0.0
			var img := get_viewport().get_texture().get_image()
			img.save_png("%s/cap_%02d.png" % [args.capturas, _n_cap])
			_n_cap += 1
	if args.has("salir") and _t_total >= float(args.salir):
		get_tree().quit()
