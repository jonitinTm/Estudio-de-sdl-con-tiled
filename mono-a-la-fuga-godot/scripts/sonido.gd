class_name Sonido
extends Node
## Sonidos y música sintetizados al arrancar (no hay archivos de audio).

const HZ := 22050
var _sons := {}
var _pool: Array = []
var _i := 0
var musica: AudioStreamPlayer
var activo := true


func _ready() -> void:
	for i in 10:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_pool.append(p)
	_sons.salto = _tono([520.0, 820.0], 0.09, "cuadrada", 0.18)
	_sons.aterriza = _tono([220.0, 180.0], 0.06, "triangulo", 0.3)
	_sons.moneda = _tono([1320.0, 1760.0], 0.08, "cuadrada", 0.12)
	_sons.agarra = _tono([760.0, 960.0], 0.08, "triangulo", 0.3)
	_sons.suelta = _tono([640.0, 1040.0], 0.08, "cuadrada", 0.14)
	_sons.boing = _tono([200.0, 800.0], 0.3, "seno", 0.5)
	_sons.muerte = _tono([500.0, 40.0], 1.0, "sierra", 0.22)
	_sons.ruge = _tono([110.0, 60.0], 0.6, "sierra", 0.3, true)
	_sons.bandera = _arpegio([660.0, 990.0, 1320.0], 0.09, 0.16)
	_sons.gana = _arpegio([523.0, 659.0, 784.0, 1046.0, 1318.0], 0.11, 0.18)
	_sons.pop = _tono([880.0, 1320.0], 0.12, "cuadrada", 0.1)
	_sons.boton = _tono([600.0, 900.0], 0.06, "triangulo", 0.3)
	_sons.traga = _tono([300.0, 150.0], 0.15, "seno", 0.5)
	_sons.dispara = _tono([260.0, 1160.0], 0.25, "sierra", 0.2)
	_sons.escupe = _tono([160.0, 100.0], 0.2, "cuadrada", 0.18)
	_sons.sisea = _tono([2400.0, 1500.0], 0.35, "ruido", 0.12, true)
	_sons.aviso = _arpegio([900.0, 900.0], 0.08, 0.12)
	_sons.coco = _tono([330.0, 210.0], 0.1, "triangulo", 0.3)
	_sons.tucan = _tono([1400.0, 500.0], 0.25, "sierra", 0.15)
	_sons.toma = _tono([400.0, 150.0], 0.25, "sierra", 0.2)
	_sons.bonk = _tono([180.0, 70.0], 0.5, "cuadrada", 0.35)
	_sons.ko = _arpegio([523.0, 784.0, 1046.0, 784.0, 1046.0, 1318.0], 0.1, 0.18)
	_sons.fijado = _arpegio([1800.0, 1800.0, 1800.0], 0.07, 0.08)
	_sons.tapon = _tono([160.0, 90.0], 0.15, "cuadrada", 0.3)
	_sons.roca = _tono([220.0, 660.0], 0.2, "cuadrada", 0.18)
	_sons.carga = _tono([90.0, 260.0], 0.8, "sierra", 0.2, true)
	_sons.llama = _tono([300.0, 80.0], 0.6, "ruido", 0.25, true)
	_sons.bolas = _tono([500.0, 200.0], 0.3, "ruido", 0.2, true)
	_sons.plop = _tono([700.0, 1400.0], 0.18, "seno", 0.45)
	_sons.ayuda = _arpegio([784.0, 988.0, 1175.0], 0.08, 0.14)
	musica = AudioStreamPlayer.new()
	musica.stream = _cancion()
	musica.volume_db = -9.0
	add_child(musica)


func tocar(k: String, tono := 1.0) -> void:
	if not activo or not _sons.has(k):
		return
	var p: AudioStreamPlayer = _pool[_i]
	_i = (_i + 1) % _pool.size()
	p.stream = _sons[k]
	p.pitch_scale = tono
	p.play()


func musica_on(si: bool) -> void:
	if si and activo:
		if not musica.playing:
			musica.play()
	else:
		musica.stop()


func _onda(tipo: String, fase: float) -> float:
	var f := fmod(fase, 1.0)
	match tipo:
		"cuadrada":
			return 1.0 if f < 0.5 else -1.0
		"triangulo":
			return 4.0 * absf(f - 0.5) - 1.0
		"sierra":
			return 2.0 * f - 1.0
		"ruido":
			return randf_range(-1.0, 1.0)
	return sin(f * TAU)


func _wav(muestras: PackedFloat32Array, bucle := false) -> AudioStreamWAV:
	var data := PackedByteArray()
	data.resize(muestras.size() * 2)
	for i in muestras.size():
		data.encode_s16(i * 2, int(clampf(muestras[i], -1.0, 1.0) * 32000.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = HZ
	w.data = data
	if bucle:
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_end = muestras.size()
	return w


func _tono(f: Array, dur: float, tipo: String, vol: float, ruido := false) -> AudioStreamWAV:
	var n := int(dur * HZ)
	var s := PackedFloat32Array()
	s.resize(n)
	var fase := 0.0
	for i in n:
		var u := float(i) / n
		var fr: float = f[0] * pow(f[1] / f[0], u)
		fase += fr / HZ
		var v := _onda(tipo, fase)
		if ruido:
			v = v * 0.7 + randf_range(-0.3, 0.3)
		var env := minf(1.0, i / (HZ * 0.004)) * pow(1.0 - u, 2.0)
		s[i] = v * vol * env
	return _wav(s)


func _arpegio(notas: Array, paso: float, vol: float) -> AudioStreamWAV:
	var n := int((paso * notas.size() + 0.25) * HZ)
	var s := PackedFloat32Array()
	s.resize(n)
	for k in notas.size():
		var ini := int(k * paso * HZ)
		var dur := int((0.25 if k == notas.size() - 1 else paso * 1.5) * HZ)
		var fase := 0.0
		for i in dur:
			if ini + i >= n:
				break
			fase += notas[k] / HZ
			var u := float(i) / dur
			s[ini + i] += _onda("cuadrada", fase) * vol * pow(1.0 - u, 1.5)
	return _wav(s)


## Música de la selva: bajo, percusión de cocos y una melodía pentatónica alegre (bucle de 8 compases)
func _cancion() -> AudioStreamWAV:
	var bpm := 132.0
	var corchea := 60.0 / bpm / 2.0
	var pasos := 64
	var n := int(corchea * pasos * HZ)
	var s := PackedFloat32Array()
	s.resize(n)
	var bajo := [110.0, 110.0, 146.8, 146.8, 130.8, 130.8, 98.0, 123.5]
	var pent := [440.0, 493.9, 587.3, 659.3, 784.0, 880.0]
	var melodia := [0, -1, 2, 3, 4, -1, 3, 2, 0, -1, 2, -1, 1, 0, -1, -1,
		2, -1, 3, 4, 5, -1, 4, 3, 2, -1, 3, 2, 1, -1, 0, -1,
		0, -1, 2, 3, 4, -1, 3, 2, 4, -1, 5, 4, 3, 2, 3, -1,
		2, -1, 1, 0, 1, -1, 2, 3, 2, -1, 1, -1, 0, -1, -1, -1]
	var sc := int(corchea * HZ)
	for p in pasos:
		var ini := p * sc
		var compas := p / 8
		# bajo en cada negra
		if p % 2 == 0:
			var f: float = bajo[compas % bajo.size()] * (1.0 if p % 4 == 0 else 2.0)
			var fase := 0.0
			for i in int(sc * 1.6):
				if ini + i >= n:
					break
				fase += f / HZ
				var u := float(i) / (sc * 1.6)
				s[ini + i] += _onda("triangulo", fase) * 0.22 * (1.0 - u)
		# percusión: bombo en tiempo, coco en contratiempo
		var golpe := sc / 2
		for i in golpe:
			if ini + i >= n:
				break
			var u := float(i) / golpe
			if p % 4 == 0:
				s[ini + i] += sin(TAU * (90.0 - 50.0 * u) * i / HZ) * 0.35 * pow(1.0 - u, 2.0)
			elif p % 2 == 1:
				s[ini + i] += randf_range(-1, 1) * 0.06 * pow(1.0 - u, 4.0)
				s[ini + i] += sin(TAU * 900.0 * i / HZ) * 0.05 * pow(1.0 - u, 6.0)
		# melodía
		var nota: int = melodia[p % melodia.size()]
		if nota >= 0:
			var f2: float = pent[nota]
			var fase2 := 0.0
			for i in int(sc * 0.95):
				if ini + i >= n:
					break
				fase2 += f2 / HZ
				var u := float(i) / (sc * 0.95)
				var v := _onda("cuadrada", fase2) * 0.5 + _onda("triangulo", fase2 * 2.0) * 0.5
				s[ini + i] += v * 0.07 * minf(1.0, u * 30.0) * pow(1.0 - u, 0.7)
	return _wav(s, true)
