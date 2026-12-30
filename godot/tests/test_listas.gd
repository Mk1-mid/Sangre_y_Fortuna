extends SceneTree

var mando: Variant

func _initialize() -> void:
	probar.call_deferred()

func esperar() -> void:
	for i: int in 5: await process_frame

func pulsar(b: JoyButton) -> void:
	for valor: bool in [true,false]:
		var e: InputEventJoypadButton = InputEventJoypadButton.new()
		e.button_index=b
		e.pressed=valor
		root.push_input(e)
		await process_frame

func probar() -> void:
	create_timer(25).timeout.connect(quit.bind(1))
	mando=root.get_node("Mandos")
	var s: Variant=root.get_node("GameState")
	var nombre: String="prueba_listas_%d"%Time.get_ticks_usec()
	assert(s.nueva(nombre))
	for i: int in 9:
		s.equipo.gladiadores.append(s.M.Gladiador.new({"nombre":"Prueba %d"%i,"tipo":"Secutor"}))
	s.equipo.literas=5
	change_scene_to_file("res://scenes/ui/main_hub.tscn")
	await scene_changed
	var hub: Variant=current_scene
	mando.dispositivo="Xbox"
	for ancho: int in [1280,1920]:
		root.size=Vector2i(ancho,ancho*9/16)
		hub.mostrar(0,-4)
		await esperar()
		var lista: ScrollContainer=hub.centro.find_children("*","ScrollContainer",true,false)[0]
		var filas: Array=lista.find_children("*","Button",true,false)
		assert(filas.size()==10 and mando.desplazable(lista))
		filas[0].grab_focus()
		for n: int in 9: await pulsar(JOY_BUTTON_DPAD_DOWN)
		assert(filas.back().has_focus() and lista.scroll_vertical>0)
		assert(mando.visible_en_lista(filas.back()))
		for n: int in 9: await pulsar(JOY_BUTTON_DPAD_UP)
		assert(filas[0].has_focus() and lista.scroll_vertical==0)
		hub.ver(0,-13)
		await esperar()
		var exterior: ScrollContainer=hub.centro.get_parent()
		var texto: Label=Label.new()
		texto.custom_minimum_size.y=2300
		hub.centro.add_child(texto)
		await esperar()
		var ultimo: Button=hub.centro.find_children("*","Button",true,false).back()
		ultimo.grab_focus()
		await esperar()
		var antes: int=exterior.scroll_vertical
		await pulsar(JOY_BUTTON_DPAD_DOWN)
		assert(exterior.scroll_vertical>antes)
		var eje: InputEventJoypadMotion=InputEventJoypadMotion.new()
		eje.axis=JOY_AXIS_RIGHT_Y
		eje.axis_value=1
		root.push_input(eje)
		antes=exterior.scroll_vertical
		await esperar()
		assert(exterior.scroll_vertical>antes)
		eje.axis_value=0
		root.push_input(eje)
	change_scene_to_file("res://scenes/ui/main_menu.tscn")
	await scene_changed
	var menu: Variant=current_scene
	menu.cargar()
	var partidas: ScrollContainer=menu.opciones.get_child(0)
	var opciones: VBoxContainer=partidas.get_child(0)
	for i: int in 15: menu.boton("Perfil de prueba",Callable(self,"esperar"),opciones)
	await esperar()
	opciones.get_child(0).grab_focus()
	for i: int in 10: await pulsar(JOY_BUTTON_DPAD_DOWN)
	assert(partidas.scroll_vertical>0 and opciones.get_child(10).has_focus())
	assert(DirAccess.remove_absolute(root.get_node("SaveManager").ruta(nombre))==OK)
	print("OK listas · plantilla anidada, lectura, guardados, 720p y 1080p")
	quit()
