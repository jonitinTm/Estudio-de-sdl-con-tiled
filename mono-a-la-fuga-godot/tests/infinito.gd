extends SceneTree
## Prueba del modo infinito: el bot sube hasta caer (o 6 minutos) con varias semillas.
## Comprueba que la selva se genera sin huecos imposibles y que se borra lo de abajo.
## godot --headless --path . -s tests/infinito.gd

func _init() -> void:
	var dt := 1.0 / 120.0
	var ok := true
	for semilla in [1, 2, 3, 4, 5]:
		var s := Sim.new()
		s.empezar(C.INF, semilla)
		var bot := BotIA.new(s)
		var t := 0.0
		var zonas := []
		var cambios := 0
		while t < 360.0:
			bot.decide(dt)
			s.paso(dt)
			t += dt
			if s.run.zona != (zonas[-1] if zonas.size() > 0 else -1):
				zonas.append(s.run.zona)
			if s.m.st == "dead" and s.m.dtm > 0.5:
				break
		var causa: String = s.run.cause + "@" + (s.w.chunks[s.w.tramo_de(s.m.y)][2] if s.w.tramo_de(s.m.y) >= 0 else "?") if s.m.st == "dead" else "-"
		print("semilla %d  metros=%d  t=%.0fs  vel=%.2f  monedas=%d  zonas=%s  vistas=%s  quedan: tramos=%d monedas=%d lianas=%d  caída=%s" % [
			semilla, s.metros(), t, s.vel_inf(), s.run.coins, zonas, s.w.zonas_vistas.size(), s.w.chunks.size(), s.w.coins.size(), s.w.hooks.size(), causa])
		# se tiene que poder subir un buen trozo, y lo de abajo se tiene que borrar
		ok = ok and s.metros() >= 300 and s.w.chunks.size() < 40
	print("RESULTADO: ", "OK" if ok else "FALLA")
	quit(0 if ok else 1)
