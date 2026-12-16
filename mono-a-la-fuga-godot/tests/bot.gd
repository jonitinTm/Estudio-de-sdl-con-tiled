extends SceneTree
## Prueba sin pantalla: un jugador automático juega cada nivel y cuenta muertes.
## godot --headless --path . -s tests/bot.gd

func _init() -> void:
	var dt := 1.0 / 120.0
	var total_ok := true
	for nivel in C.ORDEN:
		var s := Sim.new()
		s.empezar(nivel)
		var bot := BotIA.new(s)
		var muertes := 0
		var causas := {}
		var t := 0.0
		var gano := false
		while t < 600.0:
			bot.decide(dt)
			s.paso(dt)
			t += dt
			if s.run.won:
				gano = true
				break
			if s.m.st == "dead" and s.m.dtm > 0.5:
				muertes += 1
				var k: String = s.run.cause + "@" + (s.w.chunks[s.w.tramo_de(s.m.y)][2] if s.w.tramo_de(s.m.y) >= 0 else "?")
				causas[k] = causas.get(k, 0) + 1
				s.desde_bandera()
		var tipos := {}
		for c in s.w.chunks:
			tipos[c[2]] = tipos.get(c[2], 0) + 1
		if s.run.jefe:
			print("jefe %d  gana=%s  muertes=%d  t=%.0fs  vida=%d  bombas=%d/%d  causas=%s" % [nivel, gano, muertes, s.run.t, s.gor.hp, s.w.bombas.filter(func(b): return b.got).size(), s.w.bombas.size(), causas])
			total_ok = total_ok and gano and s.gor.hp <= 0
			continue
		print("nivel %d  gana=%s  muertes=%d  t=%.0fs  monedas=%d/%d  banderas=%d  tramos=%s  causas=%s" % [nivel, gano, muertes, s.run.t, s.run.coins, s.w.total, s.w.cps.size(), tipos, causas])
		total_ok = total_ok and gano
	print("RESULTADO: ", "OK" if total_ok else "FALLA")
	quit(0 if total_ok else 1)
