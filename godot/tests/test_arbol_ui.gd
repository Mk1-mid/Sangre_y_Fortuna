extends SceneTree

const M = preload("res://scripts/core/models.gd")

func _initialize() -> void:
	probar.call_deferred()

func probar() -> void:
	var A: Script = load("res://scenes/ui/arbol_habilidades.gd")
	create_timer(20).timeout.connect(quit.bind(1))
	var vistos: Dictionary = {}
	for tipo: String in A.Iconos.MOTIVOS:
		for i: int in 16:
			var datos: PackedByteArray = A.Iconos.obtener(tipo,i,"").get_image().get_data()
			assert(not vistos.has(datos),tipo+str(i))
			vistos[datos] = true
	assert(vistos.size()==80)
	var s: Variant = root.get_node("GameState")
	var perfil: String = "arbol_ui_%d" % Time.get_ticks_usec()
	assert(s.nueva(perfil,preload("res://tests/plantilla.gd").DUELO))
	s.equipo.literas = 3
	assert(s.jornada.formacion.contratar())
	var g: M.Gladiador = s.equipo.gladiadores[1]
	var nodos: Array = A.H.arbol(g.tipo)
	g.aprendidas.clear()
	g.desactivadas.clear()
	for i: int in [0,1,2,3,4,6,11]:
		g.aprendidas.append(nodos[i][0])
	g.desactivadas.append(nodos[4][0])
	var hub: Variant = load("res://scenes/ui/main_hub.tscn").instantiate()
	root.add_child(hub)
	for ancho: int in [1280,1600]:
		root.size = Vector2i(ancho,720)
		root.content_scale_size = root.size
		hub.ver(1,-3)
		var a: Variant = hub.arbol
		assert(a.ranuras.size()==7 and a.botones.size()==16)
		a.botones[15].pressed.emit()
		assert(a.seleccion==15)
		a.ranuras[0].pressed.emit()
		assert(a.seleccion==0)
		a.botones[2].pressed.emit()
		await create_timer(0.45).timeout
		print(a.get_global_rect(),hub.pergamino.get_global_rect())
		assert(a.get_global_rect().end.y<=hub.centro.get_parent().get_global_rect().end.y+1)
		assert(hub.pergamino.get_global_rect().end.x<=ancho)
		for b: Button in a.botones+a.ranuras:
			assert(b.size.y>=56 and a.get_global_rect().encloses(b.get_global_rect()))
		if "--captura" in OS.get_cmdline_user_args():
			await RenderingServer.frame_post_draw
			assert(root.get_texture().get_image().save_png("res://../docs/capturas/arbol_%d.png"%ancho)==OK)
	var legado: Array = A.H.heredadas(g.tipo)
	assert(not legado.is_empty())
	g.aprendidas.append(legado[0][0])
	hub.ver(1,-3)
	hub.arbol.alternar.pressed.emit()
	assert(hub.arbol.seleccion==16 and hub.arbol.botones[16].visible)
	hub.arbol.alternar.pressed.emit()
	assert(hub.arbol.seleccion==0)
	assert(DirAccess.remove_absolute(root.get_node("SaveManager").ruta(perfil))==OK)
	print("OK árbol táctil, 80 iconos, ranuras, legado y dos resoluciones")
	quit()
