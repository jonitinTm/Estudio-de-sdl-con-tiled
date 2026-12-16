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
]
const INTRO := {
	"gap": "¡Agárrate a la liana!\n(mantén pulsado)",
	"thorns": "Pinchos: ¡cambia de árbol!",
	"wasps": "Espera a la avispa y salta",
	"chain": "Suelta y agarra la siguiente",
	"boing": "¡La seta te lanza!",
}
const FORZADO := {"gap": true, "chain": true, "boing": true}

static func lane(s: String) -> float:
	return CL if s == "L" else CR

static func otro(s: String) -> String:
	return "R" if s == "L" else "L"

static func p3(x: float, y: float, z := 0.0) -> Vector3:
	return Vector3((x - W / 2.0) * K, y * K, z)
