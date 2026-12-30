extends SceneTree

const M = preload("res://scripts/core/models.gd")

func _initialize() -> void:
	probar.call_deferred()

func probar() -> void:
	create_timer(20).timeout.connect(quit.bind(1))
	var s: Variant = root.get_node("GameState")
	s.perfil = "Villa Aurelia"
	var e: M.Equipo = M.Equipo.new({"dinero":5000})
	e.gladiadores.append(M.Gladiador.new({"nombre":"Ferox","tipo":"Murmillo"}))
	e.gladiadores.append(M.Gladiador.new({"nombre":"Velox","tipo":"Retiarius"}))
	s.asignar(e,{})
	var hub: Variant = load("res://scenes/ui/main_hub.tscn").instantiate()
	root.add_child(hub)
	for ancho: int in [1280,1600]:
		root.size = Vector2i(ancho,720)
		root.content_scale_size = root.size
		if ancho == 1600:
			assert(s.jornada.mejorar("herrero"))
			assert(s.jornada.mejorar("granja"))
			e.dinero = 20000
			for k: String in ["cantera","aserradero","granja","granja"]:
				assert(s.jornada.mejorar(k))
			e.dinero = 90000
			e.gladiadores.append(M.Gladiador.new({"nombre":"Marco","tipo":"Secutor"}))
			for k: String in ["herrero","cantera","granja","aserradero"]:
				var meta: int = 3 if k=="granja" else 5
				while s.jornada.nivel(k)<meta:
					assert(s.jornada.mejorar(k))
			for i: int in 3:
				assert(s.jornada.asignar(["cantera","granja","aserradero"][i],e.gladiadores[i],3))
			hub.mostrar(0)
		var antes: String = JSON.stringify([e.serializar(),s.datos])
		var saldo: int = e.dinero
		await create_timer(0.4).timeout
		if "--captura" in OS.get_cmdline_user_args():
			await RenderingServer.frame_post_draw
			assert(root.get_texture().get_image().save_png("res://../docs/capturas/villa_%d.png" % ancho)==OK)
		for k: String in ["barracas","medico","herrero","cantera","granja","aserradero"]:
			await process_frame
			await process_frame
			var villa: Variant = hub.centro.get_node("Villa")
			assert(villa.cuadrillas.size()==(0 if ancho==1280 else 3))
			assert(villa.niveles[4] == (0 if ancho==1280 else 3))
			var b: Button = villa.get_node(k)
			assert(not villa.get_node("granja").get_global_rect().intersects(villa.get_node("barracas").get_global_rect()))
			assert(b.size.y>=56 and b.get_global_rect().end.y<=hub.columna.get_child(-1).global_position.y)
			b.pressed.emit()
			await process_frame
			assert(hub.sub=={"barracas":-4,"medico":-5}.get(k,-1))
			hub.mostrar(0)
		assert(e.dinero==saldo and JSON.stringify([e.serializar(),s.datos])==antes)
	print("OK villa, seis accesos, dos resoluciones, solares y mejoras")
	quit(0)
