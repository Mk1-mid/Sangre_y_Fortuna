extends SceneTree

const M = preload("res://scripts/core/models.gd")
const E = preload("res://scripts/core/equipamiento.gd")

func _initialize() -> void:
	create_timer(30).timeout.connect(quit.bind(1))
	probar.call_deferred()

func foto(nombre: String) -> void:
	await process_frame
	await process_frame
	if "--captura" in OS.get_cmdline_user_args():
		await create_timer(0.35).timeout
		await RenderingServer.frame_post_draw
		assert(root.get_texture().get_image().save_png("res://.godot/"+nombre+"_900.png")==OK)

func probar() -> void:
	assert(root.content_scale_size==Vector2i(1600,900))
	var s: Variant = root.get_node("GameState")
	var e: M.Equipo = M.Equipo.new({"dinero":980,"literas":3})
	for nombre: String in ["Ferox","Velox","Cassius"]:
		var tipo: String = ["Murmillo","Retiarius","Thraex"][e.gladiadores.size()]
		e.gladiadores.append(M.Gladiador.new({"nombre":nombre,"tipo":tipo,"fuerza":36}))
	s.asignar(e,{"dia":8,"inventario":{"13":1,"35":1,"26":1,"80":1,"92":1,"103":1,"4":1,"47":1}})
	s.perfil = "Villa Aurelia"
	for id: String in ["13","35","26","80","92","103"]:
		E.aplicar(s.datos,e.gladiadores[0],id,false,id=="103")
	E.aplicar(s.datos,e.gladiadores[1],"4")
	E.aplicar(s.datos,e.gladiadores[2],"47")
	var hub: Variant = load("res://scenes/ui/main_hub.tscn").instantiate()
	root.add_child(hub)
	for vista: Array in [[0,0,"villa"],[0,-4,"patio"],[0,-2,"equipo"],[0,-3,"arbol"],[1,0,"mercado"],[2,0,"arena"],[3,0,"competencia"]]:
		hub.mostrar(vista[0],vista[1])
		await foto(vista[2])
		var nav: HBoxContainer = hub.columna.get_child(-1)
		assert(nav.get_theme_constant("separation")>=20)
		assert(nav.get_global_rect().end.y<=hub.size.y)
		assert(hub.centro.get_combined_minimum_size().x<=hub.centro.get_parent().size.x,vista[2])
		if vista[2]=="patio":
			var patio: Control = hub.centro.find_child("Patio",true,false)
			assert(patio.get_global_rect().end.y<=nav.global_position.y)
		if vista[2]=="villa":
			assert(hub.centro.get_node("Villa").get_global_rect().end.y<=nav.global_position.y)
	hub.mostrar(1,1)
	hub.comparar("74")
	await foto("tabla")
	var tabla: GridContainer = hub.centro.find_children("*","GridContainer",true,false)[0]
	assert(tabla.columns==10 and tabla.get_child_count()==70)
	assert(tabla.get_global_rect().end.x<=hub.size.x)
	var pixel: Font = hub.theme.get_font("font","Cifra")
	assert(pixel.get_font_name().contains("Pixelify"))
	for c: int in "DÍA ÁÉÍÓÚñ¿¡0123456789%".to_utf32_buffer().to_int32_array():
		assert(pixel.has_char(c))
	print("OK base 1600 × 900, navegación, Villa, Patio, Equipo, árbol y pestañas")
	quit()
