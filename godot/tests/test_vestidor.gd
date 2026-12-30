extends SceneTree

const E = preload("res://scripts/core/equipamiento.gd")
const M = preload("res://scripts/core/models.gd")
const V = preload("res://scenes/ui/vestidor.gd")
const Arte = preload("res://scenes/arena/legionario.gd")

func _initialize() -> void:
	create_timer(40).timeout.connect(quit.bind(1))
	probar.call_deferred()

func captura(nombre: String) -> void:
	await process_frame
	await process_frame
	if "--captura" in OS.get_cmdline_user_args():
		await create_timer(0.35).timeout
		await RenderingServer.frame_post_draw
		assert(root.get_texture().get_image().save_png("res://.godot/"+nombre+str(root.size.x)+".png")==OK)

func probar() -> void:
	var s: Variant = root.get_node("GameState")
	var perfil: String = "vestidor_%d" % Time.get_ticks_usec()
	assert(s.nueva(perfil,preload("res://tests/plantilla.gd").DUELO))
	var g: M.Gladiador = s.equipo.gladiadores[0]
	g.fuerza = 38
	s.datos.inventario = {}
	for id: String in ["13","35","26","69","70","88","92","103","105","80","19","68"]:
		s.datos.inventario[id] = 1
		if id in ["105","80","19","68"]: continue
		E.aplicar(s.datos,g,id,false,id in ["70","92","103"])
	var hub: Variant = load("res://scenes/ui/main_hub.tscn").instantiate()
	root.add_child(hub)
	var antes: String = JSON.stringify(g.serializar())
	for ancho: int in [1280,1600]:
		root.size = Vector2i(ancho,720)
		root.content_scale_size = root.size
		hub.ver(0,-2)
		await captura("equipo")
		var v: V = hub.centro.get_child(2)
		for k: String in V.TITULOS:
			var b: Button = v.find_children(k,"Button",true,false)[0]
			assert(b.size.y>=56 and b.get_global_rect().end.y<=hub.centro.get_parent().get_global_rect().end.y)
		assert(v.actor.izquierda.visible and v.actor.brillos[1].visible)
		for estado: String in Arte.ESTADOS:
			for fase: int in 4:
				v.actor.posar(estado,fase,"hacha",124,Vector2.LEFT)
				for lado: String in M.Gladiador.EXTREMIDADES:
					assert(v.actor.protecciones[lado].visible)
		assert(hub.centro.get_combined_minimum_size().x<=ancho-32)
		hub.abrir_categoria("Armas")
		hub.comparar("105")
		await captura("inventario")
		assert(hub.centro.get_combined_minimum_size().x<=ancho-32)
		hub.mostrar(1,0)
		hub.comparar("68")
		await captura("mercado")
		assert(hub.centro.get_combined_minimum_size().x<=ancho-32)
	assert(antes==JSON.stringify(g.serializar()))
	hub.ver(0,-2)
	var ranura: Button = hub.centro.get_child(2).find_children("brazo_izq","Button",true,false)[0]
	ranura.pressed.emit()
	assert(hub.ranura_actual=="brazo_izq")
	hub.comparar("80")
	await captura("brazal")
	for b: Button in hub.centro.find_children("*","Button",true,false):
		if b.text=="Equipar" and not b.disabled:
			b.pressed.emit()
			break
	assert(hub.centro.get_child(2).actor.atuendo.brazo_izq=="80" and g.brazo_der.nombre==E.C.ITEMS[68][1])
	hub.visitar("barracas")
	await captura("patio_modular")
	var patio: Variant = hub.find_child("Patio",true,false)
	assert(patio.actores[0].protecciones.brazo_izq.visible and patio.actores[0].brillos[1].visible)
	hub.hide()
	s.duelo = s.Duelo.new(g,0,0,1)
	var arena: Variant = load("res://scenes/arena/arena.tscn").instantiate()
	root.add_child(arena)
	await captura("arena_modular")
	assert(arena.cuerpos[0].atuendo==patio.actores[0].atuendo and arena.cuerpos[0].brillos[1].visible)
	assert(DirAccess.remove_absolute(root.get_node("SaveManager").ruta(perfil))==OK)
	print("OK vestidor, ocho ranuras, capas, reliquia dual y comparaciones a dos anchos")
	quit()
