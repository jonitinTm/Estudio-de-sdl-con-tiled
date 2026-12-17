class_name Mundo
extends RefCounted
## Genera un nivel: troncos, pinchos, monedas, lianas, setas y avispas.
## Es una copia fiel de la generación de la versión web: los niveles salen siempre iguales
## y cada tramo obligado (liana, cadena, seta) solo se pasa usando su elemento.

var lvl := 1
var walls := {"L": [], "R": []}
var thorns := {"L": [], "R": []}
var coins: Array = []
var hooks: Array = []
var setas: Array = []
var wasps: Array = []
var snakes: Array = []
var spiders: Array = []
var birds: Array = []
var zones: Array = []       # zonas de lluvia de cocos
var flores: Array = []
var warn: Array = []        # avisos de coco (durante la partida)
var nuts: Array = []        # cocos cayendo
var hunters: Array = []     # cazadores en su puesto
var darts: Array = []       # tapones de corcho volando
var avisos_f: Array = []    # dragón: franjas naranjas antes de la llamarada
var fuegos: Array = []      # dragón: llamaradas
var bolas_f: Array = []     # dragón: bolas de fuego
var bombas: Array = []      # jefes: cocos bomba que Tico lanza al jefe
var tiros: Array = []       # jefes: cocos bomba volando hacia el jefe
var avisos_r: Array = []    # jefes: franjas rojas antes de cada roca
var rocas: Array = []       # jefes: rocas que suben por un carril
var chunks: Array = []      # [y, alto, tipo, midx, midy]
var cps: Array = []         # banderas
var texts: Array = []
var total := 0
var top := 260.0
var finish := INF
var seen := {}
var mid = null
var tuto := false
var rng := RandomNumberGenerator.new()
# modo infinito
var inf := false
var cola: Array = []           # tramos que faltan de la zona actual
var zona_n := ""
var zonas_vistas: Array = []
var cartel := ""
var podados := {"coins": 0, "wasps": 0}
var lim_podado := -INF   # cuántos se han borrado por abajo (la vista los sigue por índice)


func r() -> float:
	return rng.randf()


# ---------- piezas básicas ----------
func add_wall(s: String, a: float, b: float) -> void:
	var A: Array = walls[s]
	if A.size() > 0 and a <= A[-1].y1 + 1.0:
		A[-1].y1 = maxf(A[-1].y1, b)
	else:
		A.append({"y0": a, "y1": b})


func both(a: float, b: float) -> void:
	add_wall("L", a, b)
	add_wall("R", a, b)


func coin(x: float, y: float) -> void:
	coins.append({"x": x, "y": y, "got": false})
	total += 1


func hook(x: float, y: float, l: bool) -> Dictionary:
	var h := {"x": x, "y": y, "l": l, "ty": null, "sig": null}
	hooks.append(h)
	return h


func texto(y: float, s: String) -> void:
	texts.append({"y": y, "s": s})


func seg_at(s: String, y: float):
	for g in walls[s]:
		if y >= g.y0 and y <= g.y1:
			return g
	return null


func thorn_at(s: String, y: float) -> bool:
	for t in thorns[s]:
		if y > t[0] - C.R + 3.0 and y < t[1] + C.R - 3.0:
			return true
	return false


# monedas a lo largo del salto que sale del lado s a la altura y0
func arco(s: String, y0: float, n := 5) -> Dictionary:
	var d := 1.0 if s == "L" else -1.0
	var vy := C.JUMP * C.JY
	var res := {}
	for i in n:
		var t := C.TCRUCE * (0.14 + 0.72 * float(i) / float(n - 1))
		var p := {"x": C.lane(s) + d * C.JX * t, "y": y0 + vy * t - C.G / 2.0 * t * t}
		coin(p.x, p.y)
		if i == n >> 1:
			res = p
	mid = res
	return res


func centro_salto(y0: float) -> float:
	var t := C.TCRUCE / 2.0
	return y0 + C.JUMP * C.JY * t - C.G / 2.0 * t * t


# Escalera: un tronco a cada lado, por turnos; el peligro vigila la altura del salto.
func escalera(y: float, n: int, cruce: Callable, pinchos_abajo := 0.0) -> float:
	var sube := 100.0
	var largo := 345.0
	var s := "L" if r() < 0.5 else "R"
	both(y, y + 60.0)
	var tp := y + 420.0
	add_wall(s, y, tp)
	for i in 4:
		coin(C.lane(s), y + 120.0 + i * 40.0)
	for i in n:
		var nx := C.otro(s)
		var a := tp + sube
		var b := tp + largo
		add_wall(nx, a, b)
		if pinchos_abajo > 0.0:
			thorns[nx].append([a, a + pinchos_abajo])
		var sal := tp - 8.0 if pinchos_abajo > 0.0 else tp - 26.0
		arco(s, sal)
		if cruce.is_valid():
			cruce.call(centro_salto(sal), s, i)
		s = nx
		tp = b
	both(tp + sube, tp + sube + 200.0)
	arco(s, tp - 26.0, 3)
	return tp + sube + 200.0 - y


func guardia(cy: float, d: float, k := "wasps") -> void:
	if k == "bats":
		# murciélago: vuela en ocho por todo el paso
		wasps.append({"k": "bat", "x": C.W / 2.0, "y": cy - 10.0, "x0": C.CL + 36.0, "x1": C.CR - 36.0, "sp": 0.6 + d * 0.015,
			"ph": r() * 6.0, "pausa": 0.0, "tt": 0.0, "cy": cy - 10.0, "nm": false})
		return
	if k == "spiders":
		spiders.append({"x": C.W / 2.0, "y0": cy, "amp": 45.0 + minf(d * 2.0, 25.0), "sp": 1.2 + d * 0.03, "ph": r() * 6.0, "y": cy, "nm": false})
		return
	var sp := (47.0 + d * 3.7) * (-1.0 if r() < 0.5 else 1.0)
	wasps.append({"x": C.CL + 34.0 + r() * (C.CR - C.CL - 68.0), "y": cy - 20.0, "x0": C.CL + 34.0, "x1": C.CR - 34.0,
		"sp": sp, "ph": r() * 6.0, "pausa": 0.0, "tt": 0.0, "cy": cy - 20.0, "nm": false})


# ---------- tramos ----------
func ch_basic(y: float, _d: float) -> float:
	var h := 320.0
	both(y, y + h)
	var s := "L" if r() < 0.5 else "R"
	for i in 3:
		coin(C.lane(s), y + 40.0 + i * 34.0)
	arco(s, y + 130.0)
	for i in 2:
		coin(C.lane(C.otro(s)), y + 260.0 + i * 34.0)
	return h


func ch_thorns(y: float, d: float) -> float:
	var n := 2 + (1 if d > 8 else 0)
	var len := 90.0 + minf(d * 3.0, 30.0)
	var sep := ceilf(C.SUBE_MAX + 100.0)
	var h := 90.0 + n * sep + 60.0
	both(y, y + h)
	var s := "L" if r() < 0.5 else "R"
	for i in n:
		var a := y + 90.0 + i * sep
		thorns[s].append([a, a + len])
		coin(C.lane(C.otro(s)), a + len / 2.0 - 18.0)
		coin(C.lane(C.otro(s)), a + len / 2.0 + 18.0)
		s = C.otro(s)
	return h


func ch_gap(y: float, _d: float) -> float:
	var s := "L" if r() < 0.5 else "R"
	var dir := 1.0 if s == "L" else -1.0
	both(y, y + 60.0)
	var T := y + 420.0
	add_wall(s, y, T)
	for i in 4:
		coin(C.lane(s), y + 160.0 + i * 40.0)
	var hx := C.W / 2.0 - dir * 10.0
	var hy := T + C.LIANA_Y
	var h := hook(hx, hy, true)
	h.ty = T + C.HUECO
	var a := -50
	while a <= 70:
		var t := deg_to_rad(a)
		coin(hx - dir * sin(t) * 90.0, hy - cos(t) * 90.0)
		a += 30
	mid = {"x": hx, "y": hy - 100.0}
	both(T + C.HUECO, T + C.HUECO + 320.0)
	if tuto:
		texto(T - 160.0, "Salta y MANTÉN pulsado\npara agarrar la liana")
		texto(T + C.HUECO + 60.0, "¡SUELTA para salir disparado!")
	return C.HUECO + 320.0 + (T - y)


func ch_chain(y: float, d: float) -> float:
	var n := 2 + (1 if d > 9 else 0)
	var s := "L" if r() < 0.5 else "R"
	both(y, y + 60.0)
	var T := y + 420.0
	add_wall(s, y, T)
	for i in 4:
		coin(C.lane(s), y + 160.0 + i * 40.0)
	var dir := 1.0 if s == "L" else -1.0
	var hx := C.W / 2.0 - dir * 10.0
	var hy := T + C.LIANA_Y
	var prev = null
	for i in n:
		var h := hook(hx, hy, true)
		coin(hx, hy - 95.0)
		if prev != null:
			prev.sig = h
		prev = h
		if i < n - 1:
			coin(hx + dir * C.LIANA_DX * 0.5, hy + C.LIANA_DY * 0.5 + 20.0)
			hx += dir * C.LIANA_DX
			hy += C.LIANA_DY
			dir = -dir
	prev.ty = hy - C.LIANA_Y + C.HUECO
	mid = {"x": hx, "y": hy - 95.0}
	both(hy - C.LIANA_Y + C.HUECO, hy - C.LIANA_Y + C.HUECO + 320.0)
	return hy - C.LIANA_Y + C.HUECO + 320.0 - y


func ch_boing(y: float, d: float) -> float:
	var n := 2 if d >= 8 else 1
	var s := "L" if r() < 0.5 else "R"
	both(y, y + 60.0)
	var ts := y + 390.0
	add_wall(s, y, ts + 30.0)
	for i in 4:
		coin(C.lane(s), y + 150.0 + i * 40.0)
	for i in n:
		setas.append({"s": s, "y": ts, "a": 0.0})
		var nx := C.otro(s)
		var a := ts + ceilf(C.SUBE_MAX) + 40.0
		var dd := 1.0 if s == "L" else -1.0
		var vy := C.JUMP * C.JY * 1.45
		var vx := C.JX * 0.85
		var tt := (C.CR - C.CL) / vx
		for k in range(1, 6):
			var t := tt * k / 6.0
			coin(C.lane(s) + dd * vx * t, ts + vy * t - C.G / 2.0 * t * t)
		mid = {"x": C.W / 2.0, "y": ts + vy * tt / 2.0 - C.G / 8.0 * tt * tt}
		if i < n - 1:
			var t2 := ts + 700.0
			add_wall(nx, a, t2 + 30.0)
			ts = t2
			s = nx
		else:
			both(a, ts + 760.0)
			return ts + 760.0 - y
	return 0.0


func ch_wasps(y: float, d: float) -> float:
	return escalera(y, 2 + (1 if d > 12 else 0), func(cy, _s, i): guardia(cy, d, "spiders" if i % 2 == 1 and d >= 10 else "wasps"))


# arañas que suben y bajan en mitad del paso obligado
func ch_spiders(y: float, d: float) -> float:
	return escalera(y, 2 + (1 if d > 12 else 0), func(cy, _s, i): guardia(cy, d, "bats" if i % 2 == 1 and d >= 16 else "spiders"))


# murciélagos que vuelan en ocho sobre el paso obligado
func ch_bats(y: float, d: float) -> float:
	return escalera(y, 2 + (1 if d > 12 else 0), func(cy, _s, i): guardia(cy, d, "wasps" if i % 2 == 1 and d >= 18 else "bats"))


# un cazador en su puesto de madera: apunta con láser, parpadea y dispara tapones de corcho
func ch_cazador(y: float, d: float) -> float:
	var n := 1 + (1 if d >= 17 else 0)
	var h := 300.0 + n * 440.0
	both(y, y + h)
	var s := "L" if r() < 0.5 else "R"
	for i in n:
		var hy := y + 360.0 + i * 440.0
		hunters.append({"s": s, "x": C.WALL + 62.0 if s == "L" else C.W - C.WALL - 62.0, "y": hy, "st": 0, "t": 0.0,
			"tiros": 2 + (1 if d >= 17 else 0), "ax": 0.0, "ay": 0.0, "rapido": minf(0.3, d * 0.012), "bip": 0.0, "retro": 0.0,
			"vx": 0.0, "vy": 0.0})
		for k in 3:
			coin(C.lane(C.otro(s)), hy - 140.0 + k * 34.0)
		coin(C.W / 2.0, hy + 10.0)
		s = C.otro(s)
	return h


# pinchos abajo de cada tronco (salta desde lo más alto) y una avispa justo en ese salto
func ch_mix(y: float, d: float) -> float:
	var cruce := func(cy: float, _s: String, i: int) -> void:
		wasps.append({"x": C.W / 2.0, "y": cy - 10.0, "x0": C.CL + 34.0, "x1": C.CR - 34.0, "sp": (34.0 + d * 1.9) * (-1.0 if i % 2 == 1 else 1.0),
			"ph": 0.0, "pausa": 0.0, "tt": 0.0, "cy": cy - 10.0, "nm": false})
	return escalera(y, 2 + (1 if d > 12 else 0), cruce, 34.0)


# serpientes que bajan un tramo de su tronco y vuelven a subir: nunca tapan los dos árboles
func ch_snake(y: float, d: float) -> float:
	var n := 2 + (1 if d > 8 else 0)
	var sep := 540.0
	var h := 260.0 + n * sep
	both(y, y + h)
	var s := "L" if r() < 0.5 else "R"
	for i in n:
		var tp := y + 380.0 + i * sep
		snakes.append({"s": s, "y": tp, "top": tp, "baja": 1.0, "sp": 34.0 + d * 2.0, "on": false, "prep": 0.0, "t": 0.0, "nm": false})
		coin(C.lane(C.otro(s)), tp - 200.0)
		coin(C.lane(C.otro(s)), tp - 166.0)
		s = C.otro(s)
	return h


# cocos que caen sobre el árbol en el que estás: cambia de árbol
func ch_nuts(y: float, d: float) -> float:
	var h := 620.0
	both(y, y + h)
	zones.append({"y0": y + 40.0, "y1": y + h - 60.0, "per": maxf(0.6, 1.3 - d * 0.04), "t": 0.6})
	for i in 5:
		coin(C.lane("L" if i % 2 == 1 else "R"), y + 100.0 + i * 100.0)
	return h


# tucanes que cruzan toda la selva: avisan con una flecha
func ch_birds(y: float, d: float) -> float:
	var n := 2 + (1 if d > 10 else 0)
	var sep := 330.0
	var h := 240.0 + n * sep
	both(y, y + h)
	for i in n:
		birds.append({"y": y + 240.0 + i * sep, "dir": 1.0 if r() < 0.5 else -1.0, "x": -60.0, "st": 0, "t": 0.0, "sp": 450.0 + d * 8.0, "nm": false})
		coin(C.lane("L" if i % 2 == 1 else "R"), y + 370.0 + i * sep)
	return h


# ---------- flor cañón ----------
## velocidad exacta para que el disparo llegue a la siguiente flor o al árbol
static func tiro_flor(f: Dictionary) -> Vector2:
	var tx: float = f.sig.x if f.sig != null else f.tx
	var ty: float = f.sig.y if f.sig != null else f.ty
	var t := 0.5
	return Vector2((tx - f.x) / t, (ty - f.y + C.G / 2.0 * t * t) / t)


static func ang_flor(f: Dictionary) -> float:
	var v := tiro_flor(f)
	return atan2(v.x, v.y)


# un claro enorme sin lianas: la flor te traga y te dispara. Toca cuando la flecha se ponga verde
func ch_flor(y: float, d: float) -> float:
	var n := 3 if d >= 12 else (2 if d >= 5 else 1)
	var s := "L" if r() < 0.5 else "R"
	both(y, y + 60.0)
	var T := y + 420.0
	add_wall(s, y, T)
	for i in 4:
		coin(C.lane(s), y + 160.0 + i * 40.0)
	var fx := C.W / 2.0
	var fy := T + 150.0
	var dir := 1.0 if s == "L" else -1.0
	var prev = null
	var nuevas := []
	for i in n:
		var f := {"x": fx, "y": fy, "ph": r() * 6.0, "w": 1.3 + minf(d, 18.0) * 0.025, "a": 0.0, "sq": 0.0, "sig": null, "tx": 0.0, "ty": 0.0}
		if prev != null:
			prev.sig = f
		flores.append(f)
		nuevas.append(f)
		prev = f
		if i < n - 1:
			fx = C.W / 2.0 + dir * 72.0
			fy += 300.0
			dir = -dir
	# la última flor dispara al árbol contrario a donde está
	var ts := "L" if prev.x > C.W / 2.0 + 1.0 else ("R" if prev.x < C.W / 2.0 - 1.0 else C.otro(s))
	var tp: float = prev.y + 220.0
	prev.tx = C.lane(ts)
	prev.ty = prev.y + 300.0
	# monedas que dibujan cada disparo bueno: enseñan hacia dónde apuntar
	for f in nuevas:
		var v := tiro_flor(f)
		var tt: float = ((f.sig.x if f.sig != null else f.tx) - f.x) / v.x
		for k in range(1, 5):
			var t := tt * k / 5.0
			coin(f.x + v.x * t, f.y + v.y * t - C.G / 2.0 * t * t)
	mid = {"x": nuevas[0].x, "y": nuevas[0].y + 120.0}
	both(tp, tp + 320.0)
	return tp + 320.0 - y


# ---------- plan del nivel (con el validador de composición) ----------
static func plan(l: int) -> Array:
	var L: Dictionary = C.LEVELS[clampi(l - 1, 0, C.LEVELS.size() - 1)]
	var rr := RandomNumberGenerator.new()
	rr.seed = l * 977 + 3
	var nuevo: String = L.nuevo
	var usa: Array = L.usa
	var facil := maxi(1, l - 3)
	var total := 9 + roundi(l * 0.65)
	var out: Array = [["basic", facil, false]]
	var variado := usa.size() + (1 if nuevo != "" else 0) >= 4
	var peligros := func() -> Array:
		var h := []
		for o in out:
			if o[0] != "basic":
				h.append(o[0])
		return h
	var vale := func(t: String) -> bool:
		var h: Array = peligros.call()
		var n := h.count(t)
		var u1: String = out[-1][0]
		var u2: String = out[-2][0] if out.size() > 1 else ""
		if u1 == t and (usa.size() > 1 or u2 == t):
			return false
		if variado and h.slice(-10).count(t) >= 3:
			return false
		if variado and t != nuevo and (n >= 5 or n + 1 > maxi(3, ceili(total * 0.6 * 0.25))):
			return false
		if t == "flor":
			if n >= (2 if l <= 12 else 3):
				return false
			var i := h.rfind("flor")
			if i >= 0 and h.size() - i < 3:
				return false
		return true
	var mezcla := func(a: Array) -> Array:
		var b := []
		for x in a:
			b.append([rr.randf(), x])
		b.sort_custom(func(p, q): return p[0] < q[0])
		return b.map(func(x): return x[1])
	if nuevo != "":
		out.append([nuevo, facil, false])
		out.append(["basic", facil, false])
		out.append([nuevo, maxi(1, l - 1), false])
	var estado := {"seguidos": 0}
	var tranquilo := func(d: int) -> void:
		if out[-1][0] != "basic":
			out.append(["basic", d, false])
	var peligro := func(d: int, con_nuevo: bool) -> void:
		if estado.seguidos >= (4 if l >= 8 else 3):
			tranquilo.call(d)
			estado.seguidos = 0
			return
		var cand := []
		if con_nuevo and nuevo != "" and rr.randf() < 0.45:
			cand.append(nuevo)
		cand.append_array(mezcla.call(usa))
		var t := ""
		for c in cand:
			if vale.call(c):
				t = c
				break
		if t == "" and out[-1][0] != "basic":
			tranquilo.call(d)
			estado.seguidos = 0
			return
		if t == "":
			for c in usa:
				if c != out[-1][0] and c != "flor":
					t = c
					break
			if t == "":
				t = usa[0]
		out.append([t, d, false])
		estado.seguidos += 1
	while out.size() < total * 0.5:
		peligro.call(l - 1, false)
	tranquilo.call(l)
	estado.seguidos = 0
	while out.size() < total - 2:
		peligro.call(l, true)
	tranquilo.call(l)
	var prac := (mezcla.call(usa) as Array).filter(func(t): return t != nuevo)
	var tf := ""
	for t in prac:
		if t != "flor" and vale.call(t):
			tf = t
			break
	if tf == "":
		tf = prac[0] if prac.size() > 0 else (nuevo if nuevo != "" else usa[0])
	out.append([tf, l - 1 if tf == nuevo else l + 1, false])
	# banderas: 1 en niveles cortos, hasta 3 en los largos
	var seg := out.size() * 4.3
	var fr: Array = [0.5] if seg < 45 else ([0.35, 0.7] if seg < 75 else [0.3, 0.6, 0.85])
	for f in fr:
		var i := roundi(f * out.size())
		var j := -1
		for k in [0, -1, 1, -2, 2]:
			var q: int = i + k
			if q > 1 and q < out.size() and out[q][0] == "basic" and not out[q][2]:
				j = q
				break
		if j < 0:
			out.insert(i, ["basic", l, false])
			j = i
		out[j][2] = true
	return out


func add_chunk(type: String, d: float) -> void:
	var y := top
	var es_nuevo: bool = inf or (lvl >= 1 and lvl <= C.LEVELS.size() and C.LEVELS[lvl - 1].nuevo == type)
	if not seen.has(type) and C.INTRO.has(type) and es_nuevo:
		texto(y + 40.0, C.INTRO[type])
	tuto = lvl == 1 and type == "gap" and not seen.has("gap")
	seen[type] = true
	mid = null
	var h: float = call("ch_" + type, y, d)
	var m = mid if mid != null else {"x": C.W / 2.0, "y": y + h * 0.5}
	chunks.append([y, h, type, m.x, m.y])
	top += h


## Pelea contra un jefe: tramos de lo aprendido en su mundo, con un coco bomba en cada tramo.
## Al final, un tronco largo con cocos bomba en los dos árboles: nadie se queda sin tirar.
static func jefe(nivel: int) -> Mundo:
	var J: Dictionary = C.JEFES[nivel]
	var w := Mundo.new()
	w.lvl = nivel
	w.rng.seed = nivel * 7919 + 513
	w.both(-900.0, 260.0)
	for i in 3:
		w.coin(C.CL, 110.0 + i * 34.0)
	w.texto(330.0, "Coge los COCOS BOMBA\ny se los lanzas" if not J.get("dragon", false) else "¡Tus amigos te ayudan!\nCoge los COCOS BOMBA")
	w.add_chunk("basic", J.lvl)
	var pool: Array = J.pool
	for i in J.get("tramos", 12):
		for t in [pool[int(w.r() * pool.size()) % pool.size()], "basic"]:
			w.add_chunk(t, J.lvl)
			# el coco bomba va en el tronco de los descansos, donde empiezan las monedas: se coge trepando
			if t == "basic":
				var c: Array = w.chunks[-1]
				var s: String = "L" if c[3] > C.W / 2.0 else "R"
				w.bombas.append({"x": C.lane(s), "y": c[0] + 20.0, "got": false})
	var y0 := w.top
	w.both(y0, y0 + 1100.0)
	for k in 3 + (1 if J.hp > 3 else 0):
		for s in ["L", "R"]:
			w.bombas.append({"x": C.lane(s), "y": y0 + 140.0 + k * 200.0, "got": false})
	w.finish = y0 + 960.0
	w.top += 1100.0
	return w


static func nuevo(nivel: int) -> Mundo:
	if C.es_jefe(nivel):
		return jefe(nivel)
	var w := Mundo.new()
	w.lvl = nivel
	w.rng.seed = nivel * 7919 + 13
	w.both(-900.0, 260.0)
	for i in 3:
		w.coin(C.CL, 110.0 + i * 34.0)
	if nivel == 1:
		w.texto(170.0, "TOCA para saltar\nal otro árbol")
	var P := plan(nivel)
	var ys := []
	for p in P:
		if p[2]:
			ys.append(w.top)
		w.add_chunk(p[0], float(p[1]))
	if ys.is_empty():
		ys.append(w.chunks[w.chunks.size() / 2][0])
	for y in ys:
		w.cps.append({"y": y + 30.0, "got": false})
	var y0 := w.top
	w.both(y0, y0 + 900.0)
	w.finish = y0 + 240.0
	w.top += 900.0
	return w


## Modo infinito: empieza con un tronco tranquilo y se va alargando por zonas.
static func infinito(semilla: int) -> Mundo:
	var w := Mundo.new()
	w.lvl = C.INF
	w.inf = true
	w.rng.seed = semilla
	w.both(-900.0, 260.0)
	for i in 3:
		w.coin(C.CL, 110.0 + i * 34.0)
	w.texto(330.0, "MODO INFINITO\n¡Sube todo lo que puedas!")
	w.extender(0.0)
	return w


## Dificultad por altura (como el número de nivel: empieza en 1 y llega hasta 21)
func dif() -> float:
	return minf(21.0, 1.0 + top / 3000.0)


## Zona nueva: primero las que no han salido, nunca una de las dos últimas; se alargan con la altura
func _zona_inf() -> Array:
	var d := dif() - 1.0
	var ok := []
	for z in C.ZONAS:
		if z.d <= d and z.n != zona_n and not zonas_vistas.slice(-2).has(z.n):
			ok.append(z)
	var nuevas := ok.filter(func(z): return not zonas_vistas.has(z.n))
	var pool: Array = nuevas if nuevas.size() > 0 else (ok if ok.size() > 0 else C.ZONAS)
	var z: Dictionary = pool[int(r() * pool.size()) % pool.size()]
	zona_n = z.n
	zonas_vistas.append(z.n)
	var n := mini(z.t.size() + 1, 2 + int(d / 1.5))
	var out := []
	for i in n:
		out.append(z.t[i % z.t.size()])
	return out


## Genera tramos hasta 2200 px por encima de y. Devuelve true si ha añadido algo.
func extender(y: float) -> bool:
	var hay := false
	while top < y + 2200.0:
		if cola.is_empty():
			var t := _zona_inf()
			cola.append("basic")
			cartel = zona_n
			cola.append_array(t)
		var tipo: String = cola.pop_front()
		if cartel != "" and tipo == "basic":
			texto(top + 170.0, cartel.to_upper())
			cartel = ""
		# cada tramo, como poco, con la dificultad del nivel donde se presenta (para eso está pensado)
		add_chunk(tipo, maxf(dif(), _nivel_intro(tipo)))
		hay = true
	return hay


static func _nivel_intro(tipo: String) -> float:
	for i in C.LEVELS.size():
		if C.LEVELS[i].nuevo == tipo:
			return float(i + 1)
	return 1.0


## Borra lo que ya queda muy abajo (modo infinito)
func podar(lim: float) -> void:
	lim_podado = lim
	while coins.size() > 0 and coins[0].y < lim:
		coins.pop_front()
		podados.coins += 1
	while wasps.size() > 0 and wasps[0].y < lim:
		wasps.pop_front()
		podados.wasps += 1
	var f := func(o): return o.y > lim
	hooks = hooks.filter(f)
	setas = setas.filter(f)
	texts = texts.filter(f)
	flores = flores.filter(f)
	birds = birds.filter(f)
	hunters = hunters.filter(f)
	darts = darts.filter(f)
	snakes = snakes.filter(func(o): return o.top > lim)
	spiders = spiders.filter(func(o): return o.y0 > lim)
	zones = zones.filter(func(o): return o.y1 > lim)
	chunks = chunks.filter(func(c): return c[0] + c[1] > lim)
	for s in ["L", "R"]:
		walls[s] = walls[s].filter(func(g): return g.y1 > lim)
		thorns[s] = thorns[s].filter(func(t): return t[1] > lim)


func tramo_de(y: float) -> int:
	for i in chunks.size():
		var c: Array = chunks[i]
		if y >= c[0] and y < c[0] + c[1]:
			return i
	return -1
