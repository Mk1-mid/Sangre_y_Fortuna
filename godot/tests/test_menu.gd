extends SceneTree

func _initialize() -> void:
	probar.call_deferred()

func probar() -> void:
	create_timer(6).timeout.connect(quit.bind(1))
	var ruta: String = "res://scenes/ui/main_menu.tscn"
	var nombre: String = "menu_test_%d" % Time.get_ticks_usec()
	var archivo: String = root.get_node("SaveManager").ruta(nombre)
	var cfg: String = "user://ultimo_ludus.cfg"
	var existe: bool = FileAccess.file_exists(cfg)
	var anterior: PackedByteArray = FileAccess.get_file_as_bytes(cfg) if existe else PackedByteArray()
	assert(not FileAccess.file_exists(archivo))
	for paso: int in 3:
		change_scene_to_file(ruta)
		await scene_changed
		var menu: Variant = current_scene
		assert(menu.name == "MainMenu")
		match paso:
			0:
				menu.opciones.get_child(1).pressed.emit()
				menu.opciones.get_child(0).text = nombre
				menu.opciones.get_child(1).pressed.emit()
			1:
				menu.opciones.get_child(2).pressed.emit()
				var lista: Node = menu.opciones.get_child(0).get_child(0)
				for b: Button in lista.get_children():
					if b.text == nombre:
						b.pressed.emit()
						break
			2:
				assert(menu.aviso.text.ends_with(nombre))
				menu.opciones.get_child(0).pressed.emit()
		await scene_changed
		assert(current_scene.name == "MainHub")
		assert(root.get_node("GameState").perfil == nombre)
		await create_timer(0.22).timeout
		assert(current_scene.get("columna").modulate.a == 1.0)
	if existe:
		var f: FileAccess = FileAccess.open(cfg,FileAccess.WRITE)
		f.store_buffer(anterior)
		f.close()
	else:
		DirAccess.remove_absolute(cfg)
	DirAccess.remove_absolute(archivo)
	print("OK menú: nueva, cargar, continuar y fundido")
	quit(0)
