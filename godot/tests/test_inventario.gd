extends SceneTree

func _initialize() -> void:
	probar.call_deferred()

func buscar(hub: Control, inicio: String) -> Button:
	for b: Button in hub.find_children("*","Button",true,false):
		if b.text.begins_with(inicio): return b
	return null

func contiene(hub: Control, parte: String) -> bool:
	for l: Label in hub.find_children("*","Label",true,false):
		if l.text.contains(parte): return true
	return false

func probar() -> void:
	create_timer(12).timeout.connect(quit.bind(1))
	var s: Variant = root.get_node("GameState")
	var perfil: String = "inv_%d" % Time.get_ticks_usec()
	assert(s.nueva(perfil,preload("res://tests/plantilla.gd").DUELO))
	s.equipo.materiales = {"Mineral Raro":1,"Cuero":0,"Madera de Roble":3}
	var hub: Variant = load("res://scenes/ui/main_hub.tscn").instantiate()
	root.add_child(hub)
	hub.mostrar(1,3)
	assert(hub.categoria=="Materiales" and contiene(hub,"Mineral Raro") and not contiene(hub,"Cuero"))
	s.datos.inventario = {"13":1,"19":1,"33":1,"14":1,"27":2,"29":1}
	s.equipo.gladiadores[0].hp_actual = 50
	for ancho: int in [1280,1600]:
		root.size = Vector2i(ancho,720)
		root.content_scale_size = root.size
		hub.mostrar(1,0)
		hub.filtrar("Retiarius")
		hub.mostrar(0,-1)
		assert(contiene(hub,"Mineral Raro × 1") and not contiene(hub,"{"))
		buscar(hub,"Ver materiales").pressed.emit()
		assert(buscar(hub,"Materiales   ·   4") and not buscar(hub,"Retiarius"))
		assert(not buscar(hub,"Vender") and not buscar(hub,"Equipar"))
		buscar(hub,"Armas   ·").pressed.emit()
		assert(contiene(hub,"Hacha de Pompeya") and not contiene(hub,"Curación Menor"))
		buscar(hub,"Armaduras   ·   3").pressed.emit()
		assert(contiene(hub,"Galea sencilla") and contiene(hub,"Escudo Imperial"))
		buscar(hub,"Utilizables   ·   3").pressed.emit()
		assert(contiene(hub,"Curación Menor") and contiene(hub,"Fuerza Temporal"))
		await process_frame
		await process_frame
		assert(hub.centro.get_combined_minimum_size().x<=ancho-32)
	buscar(hub,"Usar en").pressed.emit()
	buscar(hub,"Ferox").pressed.emit()
	assert(hub.categoria=="Utilizables" and s.datos.inventario["27"]==1)
	assert(s.cargar(perfil) and s.equipo.materiales["Mineral Raro"]==1)
	assert(DirAccess.remove_absolute(root.get_node("SaveManager").ruta(perfil))==OK)
	print("OK inventario, filtros independientes, materiales, cantidades y utilizables")
	quit(0)
