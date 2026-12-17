class_name C
## Constantes del juego. Las mismas que la versión web (unidades: píxeles del mundo 2D).
## El mundo 3D se dibuja a escala K (1 px = 0,02 m): el juego sigue en un plano, como en la web.

const W := 360.0
const WALL := 34.0
const R := 13.0
const CL := WALL + R
const CR := W - WALL - R
const G := 1500.0          # gravedad
const JX := 470.0          # velocidad horizontal del salto
const JY := 1.2
const CLIMB := 255.0       # velocidad trepando
const AIRK := 1.08         # el vuelo va algo acelerado
const SWINGK := 1.15
const JUMP := 650.0
const TAIL := 112.0        # alcance de la cola
const GAP := 250.0         # distancia máxima a la que deja acercarse Gruñón
const BUF := 0.14          # memoria del toque
const LIANA_Y := 230.0
const LIANA_DX := 110.0
const LIANA_DY := 230.0
const TCRUCE := (CR - CL) / JX
const SUBE_MAX := JUMP * 1.25 * JY * TCRUCE - G / 2.0 * TCRUCE * TCRUCE
const HUECO := 357.0       # ceil(SUBE_MAX + 45): un hueco así no se salta sin liana

const K := 0.02            # px -> metros

# Equilibrio (de la especificación de diversión)
const AYUDA_RESALTAR := 2
const AYUDA_LENTO10 := 3
const AYUDA_LENTO20 := 4
const COMBO_VENTANA := 2.5
const RACHA := [2, 4, 6]   # RÁPIDO, VELOZ, IMPARABLE

const LEVELS := [
	{"n": "Primeros saltos", "nuevo": "gap", "usa": ["gap"]},
	{"n": "Lianas por todas partes", "nuevo": "", "usa": ["gap"]},
	{"n": "Pinchos", "nuevo": "thorns", "usa": ["gap"]},
	{"n": "Pinchos y lianas", "nuevo": "", "usa": ["thorns", "gap"]},
	{"n": "¡BOING!", "nuevo": "boing", "usa": ["gap", "thorns"]},
	{"n": "Cadena de lianas", "nuevo": "chain", "usa": ["boing", "thorns", "gap"]},
	{"n": "Zumbidos", "nuevo": "wasps", "usa": ["thorns", "chain", "gap"]},
	{"n": "La gran escapada", "nuevo": "", "usa": ["wasps", "chain", "boing", "thorns"]},
	# mundo 2: la selva profunda. Te persigue Manchas, el jaguar
	{"n": "Flor cañón", "nuevo": "flor", "usa": ["boing", "thorns", "gap"]},
	{"n": "Serpientes", "nuevo": "snake", "usa": ["wasps", "flor", "boing"]},
	{"n": "Lluvia de cocos", "nuevo": "nuts", "usa": ["snake", "chain", "wasps"]},
	{"n": "Telarañas", "nuevo": "spiders", "usa": ["nuts", "thorns", "flor"]},
	{"n": "Tucanes", "nuevo": "birds", "usa": ["spiders", "wasps", "chain"]},
	{"n": "Combo picante", "nuevo": "mix", "usa": ["birds", "snake", "boing", "nuts"]},
	{"n": "El corazón de la selva", "nuevo": "", "usa": ["mix", "spiders", "birds", "flor", "snake"]},
	# mundo 3: la selva de noche. Te persigue Doña Pluma, la lechuza
	{"n": "Murciélagos", "nuevo": "bats", "usa": ["mix", "spiders", "nuts", "flor"]},
	{"n": "¡Cazador!", "nuevo": "cazador", "usa": ["bats", "birds", "chain", "thorns"]},
	{"n": "Selva salvaje", "nuevo": "", "usa": ["snake", "spiders", "birds", "cazador", "flor"]},
	{"n": "Cielo revuelto", "nuevo": "", "usa": ["birds", "bats", "flor", "boing", "wasps"]},
	{"n": "Emboscada", "nuevo": "", "usa": ["cazador", "snake", "spiders", "nuts", "mix"]},
	{"n": "La última copa", "nuevo": "", "usa": ["cazador", "mix", "bats", "birds", "spiders", "snake", "chain", "flor"]},
]
const MUNDOS := [
	{"n": "Mundo 1: la selva", "desde": 1, "hasta": 8, "bicho": "gorila"},
	{"n": "Mundo 2: selva profunda", "desde": 9, "hasta": 15, "bicho": "jaguar"},
	{"n": "Mundo 3: la noche", "desde": 16, "hasta": 21, "bicho": "buho"},
]
## Jefes: van con número de etapa 101, 102... para no mover los niveles normales.
## Gruñón tiene 3 fases: cada golpe le enfada más y ataca más rápido.
const JEFES := {
	101: {"n": "Gruñón", "hp": 3, "mundo": 0, "lvl": 7, "bicho": "gorila", "proyectil": "roca",
		"golpe": "¡Te dio una piedra de Gruñón!",
		"pool": ["thorns", "wasps", "boing", "thorns", "wasps"],
		"fases": [{"per": 2.3, "doble": false}, {"per": 1.9, "doble": false}, {"per": 1.9, "doble": true}]},
	# Manchas: más vida y desde la segunda fase ya tira a los dos árboles
	102: {"n": "Manchas", "hp": 4, "mundo": 1, "lvl": 14, "bicho": "jaguar", "proyectil": "roca", "tramos": 15,
		"golpe": "¡Te dio una piedra de Manchas!",
		"pool": ["spiders", "birds", "wasps", "boing", "thorns"],
		"fases": [{"per": 2.2, "doble": false}, {"per": 1.95, "doble": true}, {"per": 1.85, "doble": true}, {"per": 1.75, "doble": true}]},
	# Doña Pluma: tira piñas, y en sus últimas fases también por el medio (cuidado al saltar)
	103: {"n": "Doña Pluma", "hp": 5, "mundo": 2, "lvl": 20, "bicho": "buho", "proyectil": "pina", "tramos": 18,
		"golpe": "¡Te dio una piña de Doña Pluma!",
		"pool": ["bats", "spiders", "birds", "thorns", "cazador"],
		"fases": [{"per": 2.1, "doble": false}, {"per": 1.9, "doble": true}, {"per": 1.8, "doble": true},
			{"per": 1.75, "doble": true, "centro": true}, {"per": 1.7, "doble": true, "centro": true}]},
	# el final: Ascuas, el dragón del volcán, vuela arriba. Tus tres amigos te ayudan
	104: {"n": "Ascuas", "hp": 6, "mundo": 2, "tema": 3, "lvl": 20, "bicho": "amigos", "dragon": true, "tramos": 18,
		"golpe": "¡Ascuas te chamuscó la cola!", "per": 1.6,
		"pool": ["thorns", "basic", "thorns"], "fases": [{"per": 1.6}]},
}
## Orden de la historia: cada jefe cierra su mundo y abre el siguiente
## Modo infinito: etapa 0. La selva se genera por zonas mientras subes
const INF := 0
const ZONA_ALTO := 15000.0     # cada 300 m cambian el ambiente y el perseguidor
const ZONAS := [
	{"n": "Claro de lianas", "t": ["gap", "basic", "chain", "gap"], "d": 0.0},
	{"n": "Bosque de pinchos", "t": ["thorns", "snake", "thorns", "mix"], "d": 0.0},
	{"n": "Jardín de flores", "t": ["flor", "basic", "flor", "chain"], "d": 0.6},
	{"n": "Setas saltarinas", "t": ["boing", "thorns", "boing"], "d": 1.4},
	{"n": "Nido de avispas", "t": ["wasps", "thorns", "wasps", "mix"], "d": 1.8},
	{"n": "Rincón de arañas", "t": ["spiders", "snake", "spiders"], "d": 2.2},
	{"n": "Palmeral", "t": ["nuts", "snake", "nuts", "gap"], "d": 2.8},
	{"n": "Cielo de tucanes", "t": ["birds", "chain", "birds"], "d": 3.0},
	{"n": "Coto del cazador", "t": ["cazador", "birds", "cazador"], "d": 3.5},
	{"n": "Cueva oscura", "t": ["bats", "spiders", "bats", "nuts"], "d": 4.0},
	{"n": "Selva picante", "t": ["mix", "chain", "cazador", "mix", "bats"], "d": 5.0},
]
const ORDEN := [1, 2, 3, 4, 5, 6, 7, 8, 101, 9, 10, 11, 12, 13, 14, 15, 102, 16, 17, 18, 19, 20, 21, 103, 104]
const AVISO_LLAMA := 0.9       # franja naranja antes de la llamarada
const LLAMA_T := 0.6           # lo que dura la llamarada
const AVISO_ROCA := 0.95      # segundos de franja roja antes de que suba la roca
const ROCA_VY := 1150.0
const PERS := {
	"gorila": {"n": "Gruñón", "pilla": "¡Gruñón te ha pillado!"},
	"jaguar": {"n": "Manchas", "pilla": "¡Manchas te ha pillado!"},
	"buho": {"n": "Doña Pluma", "pilla": "¡Doña Pluma te ha pillado!"},
}
const CAUSAS := {
	"espinas": "¡Ay! Te pinchaste", "avispa": "¡Una avispa te picó!", "serpiente": "¡Una serpiente te asustó!",
	"coco": "¡Un coco en la cabeza!", "arana": "¡Te enredaste con una araña!", "tucan": "¡Un tucán te arrolló!",
	"roca": "¡Te dio una piedra de Gruñón!", "fuego": "¡Ascuas te chamuscó la cola!",
	"murcielago": "¡Un murciélago te despistó!", "cazador": "¡Te dio un tapón del cazador!",
}
# flor cañón
const AFLOR := 1.0
const TOLFLOR := 0.3
const AVISO_COCOS := 1.3
const AVISO_TUCANES := 1.15
const AVISO_SERPIENTE := 1.3
const CAZADOR_FIJADO := 0.55   # el láser parpadea fijo este tiempo antes del tapón
const TAPON_V := 720.0
const INTRO := {
	"gap": "¡Agárrate a la liana!\n(mantén pulsado)",
	"thorns": "Pinchos: ¡cambia de árbol!",
	"wasps": "Espera a la avispa y salta",
	"chain": "Suelta y agarra la siguiente",
	"boing": "¡La seta te lanza!",
	"flor": "La flor te traga:\nTOCA cuando esté VERDE",
	"snake": "Serpiente: ¡cambia de árbol!",
	"nuts": "Cocos: ¡cambia de árbol!",
	"spiders": "Espera a que suba la araña",
	"birds": "Mira la flecha roja",
	"mix": "Salta desde arriba del todo",
	"bats": "Murciélagos: espera el hueco",
	"cazador": "Láser: ¡cambia de árbol!\nSalta contra él para echarlo",
}
const FORZADO := {"gap": true, "chain": true, "boing": true, "flor": true}


static func es_jefe(n: int) -> bool:
	return JEFES.has(n)


static func nombre_etapa(n: int) -> String:
	if n == INF:
		return "Modo infinito"
	return "Jefe: " + JEFES[n].n if es_jefe(n) else "Nivel %d" % n


## Zona de altura del modo infinito (0 selva, 1 selva profunda, 2 noche, y vuelta a empezar)
static func zona_inf(y: float) -> int:
	return int(maxf(0.0, y) / ZONA_ALTO) % 3


## El ambiente (tema) de una etapa: el del mundo, salvo el dragón (volcán)
static func tema_de(n: int) -> int:
	if JEFES.has(n):
		return JEFES[n].get("tema", JEFES[n].mundo)
	return mundo_de(n)


static func mundo_de(nivel: int) -> int:
	if JEFES.has(nivel):
		return JEFES[nivel].mundo
	for i in MUNDOS.size():
		if nivel <= MUNDOS[i].hasta:
			return i
	return MUNDOS.size() - 1


static func bicho(nivel: int) -> String:
	return MUNDOS[mundo_de(nivel)].bicho

static func lane(s: String) -> float:
	return CL if s == "L" else CR

static func otro(s: String) -> String:
	return "R" if s == "L" else "L"

static func p3(x: float, y: float, z := 0.0) -> Vector3:
	return Vector3((x - W / 2.0) * K, y * K, z)
