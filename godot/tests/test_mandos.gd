extends SceneTree
var m: Variant
var s: Variant

func _initialize() -> void:
	create_timer(45).timeout.connect(quit.bind(1))
	prueba.call_deferred()

func pulsar(indice: JoyButton) -> void:
	for valor: bool in [true,false]:
		var b: InputEventJoypadButton=InputEventJoypadButton.new()
		b.button_index=indice
		b.pressed=valor
		root.push_input(b)
		await process_frame
	for n: int in 4: await process_frame

func foco() -> Control:
	return root.gui_get_focus_owner()

func foto(nombre: String) -> void:
	if "--captura" in OS.get_cmdline_user_args():
		await create_timer(0.35).timeout
		await RenderingServer.frame_post_draw
		var img: Image=root.get_texture().get_image()
		assert(img.get_size()==root.size)
		assert(img.save_png("res://../docs/capturas/ally_%s_%d.png"%[nombre,root.size.x])==OK)

func prueba() -> void:
	m=root.get_node("Mandos")
	s=root.get_node("GameState")
	assert(m.familia("DualSense Wireless Controller")=="PS" and m.familia("Xbox 360 Controller")=="Xbox")
	for accion: String in m.MAPA: assert(InputMap.has_action(accion))
	change_scene_to_file("res://scenes/ui/main_menu.tscn")
	await scene_changed
	m.dispositivo="Xbox"
	await process_frame
	current_scene.nueva()
	for n: int in 5: await process_frame
	assert(foco() is LineEdit)
	await pulsar(JOY_BUTTON_A)
	assert(is_instance_valid(m.teclado))
	await pulsar(JOY_BUTTON_A)
	assert(m.campo.text=="A")
	await pulsar(JOY_BUTTON_B)
	assert(foco() is LineEdit and m.campo.text=="")
	await pulsar(JOY_BUTTON_B)
	var nombre: String="ally_%d"%Time.get_ticks_usec()
	assert(s.nueva(nombre,preload("res://tests/plantilla.gd").DUELO))
	change_scene_to_file("res://scenes/ui/main_hub.tscn")
	await scene_changed
	for ancho: int in [1920,1280]:
		root.size=Vector2i(ancho,ancho*9/16)
		var hub: Variant=current_scene
		hub.mostrar(0)
		for n: int in 6: await process_frame
		assert(root.get_stretch_transform().get_scale().is_equal_approx(Vector2.ONE*ancho/1600.0))
		assert(foco().name=="barracas",str(foco().get_path()))
		m.dispositivo="Xbox"
		await foto("villa")
		for v: float in [-1.0,0.0]:
			var eje: InputEventJoypadMotion=InputEventJoypadMotion.new()
			eje.axis=JOY_AXIS_LEFT_X
			eje.axis_value=v
			root.push_input(eje)
		assert(foco().name=="herrero")
		await pulsar(JOY_BUTTON_DPAD_RIGHT)
		assert(foco().name=="barracas")
		await pulsar(JOY_BUTTON_DPAD_RIGHT)
		assert(foco().name=="medico",str(foco().get_path()))
		await pulsar(JOY_BUTTON_A)
		assert(hub.sub==-5 and foco()!=null)
		await pulsar(JOY_BUTTON_B)
		assert(hub.sub==0)
		await pulsar(JOY_BUTTON_A)
		assert(hub.sub==-4)
		await pulsar(JOY_BUTTON_RIGHT_SHOULDER)
		assert(hub.tab==1)
		var tienda: ScrollContainer = hub.centro.get_parent()
		for paso: int in 11: await pulsar(JOY_BUTTON_DPAD_DOWN)
		assert(tienda.scroll_vertical>300 and tienda.is_ancestor_of(foco()))
		var antes: int = tienda.scroll_vertical
		for n: int in 4: await pulsar(JOY_BUTTON_DPAD_UP)
		assert(tienda.scroll_vertical<antes)
		antes = tienda.scroll_vertical
		for valor: float in [1.0,0.0,1.0,0.0]:
			var stick: InputEventJoypadMotion = InputEventJoypadMotion.new()
			stick.axis = JOY_AXIS_LEFT_Y
			stick.axis_value = valor
			root.push_input(stick)
			await process_frame
		assert(tienda.scroll_vertical>antes)
		antes = tienda.scroll_vertical
		var libre: InputEventJoypadMotion = InputEventJoypadMotion.new()
		libre.axis = JOY_AXIS_RIGHT_Y
		libre.axis_value = 1
		root.push_input(libre)
		for n: int in 5: await process_frame
		assert(tienda.scroll_vertical>antes)
		libre.axis_value = 0
		root.push_input(libre)
		await pulsar(JOY_BUTTON_LEFT_SHOULDER)
		assert(hub.tab==0)
		await pulsar(JOY_BUTTON_START)
		assert(hub.tab==4)
		await pulsar(JOY_BUTTON_B)
		for pagina: int in [-17,-2,-3,-11,-13]:
			hub.ver(0,pagina)
			for n: int in 5: await process_frame
			assert(foco() and m.marco.visible)
		m.dispositivo="PS"
		await foto("carrera")
		hub.confirmar_desmontaje("1",0)
		await process_frame
		var dlg: ConfirmationDialog=hub.find_children("*","ConfirmationDialog",true,false)[0]
		assert(dlg.get_cancel_button().has_focus())
		var volver: InputEventJoypadButton=InputEventJoypadButton.new()
		volver.button_index=JOY_BUTTON_B
		volver.pressed=true
		dlg.push_input(volver)
		await process_frame
		assert(not is_instance_valid(dlg) or not dlg.visible)
	if "--captura" in OS.get_cmdline_user_args():
		await pulsar(JOY_BUTTON_BACK)
		await create_timer(0.4).timeout
		assert(root.mode==Window.MODE_FULLSCREEN)
		print("Pantalla completa ",root.size)
		await foto("completa")
		await pulsar(JOY_BUTTON_BACK)
		await create_timer(0.4).timeout
		assert(root.mode==Window.MODE_WINDOWED)
		root.size=Vector2i(1280,720)
		await process_frame
	s.duelo=s.Duelo.new(s.equipo.gladiadores[0],0,0,2)
	change_scene_to_file("res://scenes/arena/arena.tscn")
	await scene_changed
	await pulsar(JOY_BUTTON_START)
	assert(current_scene.pausa)
	await pulsar(JOY_BUTTON_X)
	assert(current_scene.velocidad==2)
	await pulsar(JOY_BUTTON_LEFT_SHOULDER)
	assert(current_scene.siluetas[0].button_pressed)
	await foto("arena")
	assert(DirAccess.remove_absolute(root.get_node("SaveManager").ruta(nombre))==OK)
	print("OK mandos, teclado, foco de fichas y HUD a 1080p y 720p")
	quit()
