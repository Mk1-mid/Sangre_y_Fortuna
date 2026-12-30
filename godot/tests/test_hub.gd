extends SceneTree

func _initialize() -> void:
	comprobar.call_deferred()

func comprobar() -> void:
	create_timer(5).timeout.connect(quit.bind(1))
	var hub: Variant = load("res://scenes/ui/main_hub.tscn").instantiate()
	root.size = Vector2i(1280,720)
	root.content_scale_size = Vector2i(1280,720)
	root.add_child(hub)
	var estado: Variant = root.get_node("GameState")
	var nombre: String = "prueba_hub_%d" % Time.get_ticks_usec()
	assert(estado.nueva(nombre,preload("res://tests/plantilla.gd").DUELO))
	assert(not estado.nueva(nombre,preload("res://tests/plantilla.gd").DUELO))
	var item: Array = hub.C.ITEMS[0]
	assert(estado.comerciar(item,false))
	assert(estado.cargar(nombre) and estado.equipo.dinero == 550)
	assert(estado.comerciar(item,true) and estado.equipo.dinero == 575)
	assert(not estado.comerciar(item,true))
	hub.ficha(0)
	for t: int in 5:
		for i: int in (4 if t in [1,2,3] else 1):
			hub.mostrar(t,i)
			await process_frame
			await process_frame
			print(t,"/",i,"  ",hub.size)
			assert(hub.size.x <= 1280 and hub.size.y <= 720)
	assert(DirAccess.remove_absolute(root.get_node("SaveManager").ruta(nombre)) == OK)
	print("OK hub")
	quit(0)
