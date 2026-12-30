extends SceneTree

const T = preload("res://scripts/core/tutorial.gd")
var s: Variant
var hub: Variant

func _initialize() -> void:
	create_timer(90).timeout.connect(quit.bind(1))
	prueba.call_deferred()

func pulsar(nombre: String) -> void:
	for b: Button in current_scene.find_children("*","Button",true,false):
		if b.is_visible_in_tree() and b.text.begins_with(nombre) and not b.disabled:
			b.pressed.emit()
			return
	assert(false,"Falta el botón "+nombre)

func siguiente() -> void:
	var fila: Node = hub.find_child("GuiaLanista",true,false)
	assert(fila)
	fila.find_children("*","Button",true,false)[0].pressed.emit()

func comprobar(paso: String) -> void:
	for i: int in 6: await process_frame
	assert(T.paso(s.datos)==paso,T.paso(s.datos)+" en lugar de "+paso)
	var fila: Control = hub.find_child("GuiaLanista",true,false)
	assert(fila and fila.is_visible_in_tree())
	assert(fila.get_global_rect().end.x<=1600 and fila.get_global_rect().end.y<=900)
	for b: Button in fila.find_children("*","Button",true,false):
		assert(b.size.y*root.get_stretch_transform().get_scale().y>=55.99)

func foto(nombre: String) -> void:
	if "--captura" not in OS.get_cmdline_user_args(): return
	await create_timer(0.35).timeout
	await RenderingServer.frame_post_draw
	var img: Image = root.get_texture().get_image()
	assert(img.get_size()==root.size)
	img.save_png("res://../docs/capturas/guia_%s_%d.png"%[nombre,root.size.x])

func prueba() -> void:
	seed(580)
	s = root.get_node("GameState")
	var perfil: String = "mentor_%d"%Time.get_ticks_usec()
	assert(s.nueva(perfil,[{"nombre":"Lucio","tipo":"Murmillo"}]))
	change_scene_to_file("res://scenes/ui/main_hub.tscn")
	await scene_changed
	hub=current_scene
	for ancho: int in [1600,1280]:
		root.size=Vector2i(ancho,ancho*9/16)
		hub.mostrar(0)
		await comprobar("barracas")
		assert(is_equal_approx(root.get_stretch_transform().get_scale().x,ancho/1600.0))
		await foto("villa")
		var y: InputEventJoypadButton=InputEventJoypadButton.new()
		y.button_index=JOY_BUTTON_Y
		y.pressed=true
		root.push_input(y)
		assert(root.gui_get_focus_owner().text=="Barracas")
		y.pressed=false
		root.push_input(y)
		siguiente()
		await comprobar("compra")
		await foto("patio")
		pulsar("Omitir guía")
		assert(s.cargar(perfil) and not T.activo(s.datos))
		hub.mostrar(4)
		pulsar("Repetir tutorial")
		assert(s.equipo.dinero==600 and s.datos.dia==1)
	siguiente()
	siguiente()
	await comprobar("compra")
	pulsar("Comprar 10")
	await comprobar("duelo")
	assert(s.cargar(perfil) and s.equipo.dinero==570 and s.equipo.raciones==30)
	hub.mostrar(0)
	siguiente()
	await comprobar("duelo")
	pulsar("Combatir")
	await scene_changed
	assert(current_scene.name=="Arena")
	pulsar("Pausa")
	pulsar("Omitir guía")
	assert(not T.activo(s.datos))
	pulsar("Repetir tutorial")
	pulsar("Continuar")
	s.duelo.vida[0]=1
	s.duelo.actores[0][2]=1
	s.duelo.actores[0][6]=0
	for n: int in 2200:
		await process_frame
		if s.duelo.liquidado: break
	assert(s.duelo.liquidado)
	current_scene.volver()
	await scene_changed
	hub=current_scene
	await comprobar("salud")
	assert(s.datos.dia==2)
	siguiente()
	await comprobar("hospital")
	siguiente()
	await comprobar("villa")
	siguiente()
	await comprobar("carrera")
	siguiente()
	await comprobar("atrio")
	siguiente()
	await comprobar("fin")
	siguiente()
	assert(s.cargar(perfil) and not T.activo(s.datos) and s.datos.tutorial.cierre=="fin")
	var otro: String=perfil+"_equipo"
	assert(s.nueva(otro))
	var catalogo: Array=preload("res://scripts/core/catalogo.gd").ITEMS
	assert(not s.comerciar(catalogo[12],false) and not s.datos.tutorial.has("compra"))
	assert(s.comerciar(catalogo[0],false) and s.cargar(otro))
	assert(T.paso(s.datos)=="barracas")
	hub.mostrar(0,-4)
	await comprobar("duelo")
	var tecla: InputEventKey=InputEventKey.new()
	tecla.keycode=KEY_F1
	tecla.pressed=true
	root.push_input(tecla)
	assert(root.gui_get_focus_owner().text=="Arena")
	tecla.pressed=false
	root.push_input(tecla)
	T.combate(s.datos,s.equipo.gladiadores[0])
	assert(T.paso(s.datos)=="villa")
	assert(DirAccess.remove_absolute(root.get_node("SaveManager").ruta(otro))==OK)
	assert(not T.activo({}))
	assert(T.paso({"tutorial":{"activo":true,"duelo":"test","lesion":false}})=="villa")
	assert(DirAccess.remove_absolute(root.get_node("SaveManager").ruta(perfil))==OK)
	print("OK F2.6 · mentor, omitir, repetir, recarga, duelo, salud y legado al 100 y 80 %")
	quit(0)
