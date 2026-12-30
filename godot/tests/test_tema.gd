extends SceneTree

const M = preload("res://scripts/core/models.gd")

func _initialize() -> void:
	probar.call_deferred()

func verificar(nombre: String) -> void:
	await create_timer(0.4).timeout
	for b: Button in root.find_children("*","Button",true,false):
		if b.visible and not b.flat and not b.text.is_empty():
			var fuente: Font = b.get_theme_font("font")
			var ancho: float = fuente.get_string_size(b.text,HORIZONTAL_ALIGNMENT_LEFT,-1,b.get_theme_font_size("font_size")).x
			assert(ancho <= b.size.x, b.text)
	if "--captura" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		assert(root.get_texture().get_image().save_png("res://../docs/capturas/tema_"+nombre+".png")==OK)

func probar() -> void:
	create_timer(30).timeout.connect(quit.bind(1))
	root.size = Vector2i(1280,720)
	root.content_scale_size = root.size
	var menu: Control = load("res://scenes/ui/main_menu.tscn").instantiate()
	root.add_child(menu)
	var fuente: Font = menu.theme.default_font
	assert(fuente.get_font_name().contains("Crimson"))
	for c: int in "ÁÉÍÓÚáéíóúñü¿¡".length():
		assert(fuente.has_char("ÁÉÍÓÚáéíóúñü¿¡".unicode_at(c)))
	assert(menu.theme.get_font("font","Principal").get_font_name().contains("Cinzel"))
	await verificar("inicio")
	menu.queue_free()
	await process_frame
	var s: Variant = root.get_node("GameState")
	var e: M.Equipo = M.Equipo.new({"dinero":720,"materiales":{"Mineral Raro":1},"instalaciones":{"granja":{"nivel":1}}})
	e.gladiadores.append(M.Gladiador.new({"nombre":"Ferox","tipo":"Murmillo"}))
	e.gladiadores.append(M.Gladiador.new({"nombre":"Velox","tipo":"Retiarius"}))
	s.asignar(e,{"dia":5,"inventario":{"1":2,"13":1,"4":1,"27":1}})
	s.perfil = "Ludus"
	var hub: Variant = load("res://scenes/ui/main_hub.tscn").instantiate()
	root.add_child(hub)
	hub.visitar("granja")
	await verificar("granja")
	hub.abrir_categoria("Armas")
	await verificar("inventario")
	print("OK fuentes, acentos y controles del menú, granja e inventario")
	quit(0)
