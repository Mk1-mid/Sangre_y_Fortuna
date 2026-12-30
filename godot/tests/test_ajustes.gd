extends SceneTree
var a: Variant
var s: Variant

func _initialize() -> void:
	create_timer(65).timeout.connect(quit.bind(1))
	probar.call_deferred()

func esperar() -> void:
	for i: int in 12: await process_frame

func foto(id: String) -> void:
	await esperar()
	if "--captura" not in OS.get_cmdline_user_args(): return
	await create_timer(0.4).timeout
	await RenderingServer.frame_post_draw
	var img: Image=root.get_texture().get_image()
	assert(img.get_size()==root.size)
	img.save_png("res://../docs/capturas/f27_%s_%d.png"%[id,root.size.x])

func abrir() -> void:
	for b: Button in current_scene.find_children("*","Button",true,false):
		if b.is_visible_in_tree() and b.text=="Ajustes":
			b.pressed.emit()
			await esperar()
			assert(a.panel.pila.size.x<=1600 and a.panel.pila.size.y<=900)
			return
	assert(false,"Faltan ajustes")

func probar() -> void:
	a=root.get_node("Ajustes")
	s=root.get_node("GameState")
	var nombre: String="video_%d"%Time.get_ticks_usec()
	a.ruta="user://"+nombre+".cfg"
	a.leer()
	change_scene_to_file("res://scenes/ui/main_menu.tscn")
	await scene_changed
	await abrir()
	var p: Variant=a.panel
	p.ciclo("texto")
	p.ciclo("texto")
	p.ciclo("contraste")
	p.ciclo("zona")
	p.ciclo("ritmo")
	p.ciclo("sacudida")
	p.ciclo("impacto")
	p.ciclo("destellos")
	p.mostrar(1)
	p.capturar("rapidez",true)
	var b: InputEventJoypadButton=InputEventJoypadButton.new()
	b.button_index=JOY_BUTTON_Y
	b.pressed=true
	root.push_input(b)
	assert(p.botones.rapidez==JOY_BUTTON_Y and p.botones.linea==JOY_BUTTON_X)
	p.capturar("rapidez",false)
	var k: InputEventKey=InputEventKey.new()
	k.keycode=KEY_R
	k.pressed=true
	root.push_input(k)
	assert(p.teclas.rapidez==KEY_R)
	p.aplicar()
	await esperar()
	a.defecto()
	a.leer()
	assert(a.valores.texto==2 and a.valores.contraste==1 and a.zona(false)>0.55)
	assert(a.botones.rapidez==JOY_BUTTON_Y and k.is_action_pressed("rapidez"))
	assert(a.estado("Baja médica").begins_with("[X]"))
	if "--captura" in OS.get_cmdline_user_args():
		for modo: int in [2,1,0]:
			a.valores.modo=modo
			a.valores.vsync=int(modo!=2)
			a.valores.resolucion=0 if modo==2 else 1
			a.video()
			await create_timer(0.45).timeout
			print("Modo ",modo," ventana ",root.mode," tamaño ",root.size," bordes ",root.borderless," vsync ",DisplayServer.window_get_vsync_mode())
			if modo==1: assert(root.mode==Window.MODE_FULLSCREEN)
			else:
				assert(root.mode==Window.MODE_WINDOWED and root.borderless==(modo==2))
				assert(root.size==a.RES[a.valores.resolucion])
	assert(s.nueva(nombre,preload("res://tests/plantilla.gd").DUELO))
	change_scene_to_file("res://scenes/ui/main_hub.tscn")
	await scene_changed
	var hub: Variant=current_scene
	for ancho: int in [1600,1280]:
		root.size=Vector2i(ancho,ancho*9/16)
		hub.mostrar(4)
		await abrir()
		await foto("ajustes")
		assert(root.get_stretch_transform().get_scale().is_equal_approx(Vector2.ONE*ancho/1600.0))
		a.panel.mostrar(1)
		await foto("mandos")
		assert(a.panel.pila.size.x<=1600 and a.panel.pila.size.y<=900)
		a.panel.volver()
		await esperar()
		hub.mostrar(1,0)
		hub.comparar("3")
		await foto("tabla")
		assert(hub.centro.size.x<=1570 and hub.columna.size.x<=1600)
		var crecen: int=0
		var beneficio: bool=false
		var penalizacion: bool=false
		for l: Label in hub.centro.find_children("*","Label",true,false):
			if l.text=="Mejora": beneficio=true
			if l.text=="Penaliza": penalizacion=true
			if l.get_theme_font_size("font_size")>l.get_meta("letra_base",999): crecen+=1
		assert(crecen>10 and beneficio and penalizacion)
		assert(a.valores.texto==2)
		a.valores.texto=1
		hub.mostrar(1,0)
		await esperar()
		assert(hub.centro.size.x<=1570)
		a.valores.texto=2
		for ruta: Array in [[1,0],[0,-11],[0,-13],[0,-5],[0,-4],[0,0]]:
			hub.mostrar(ruta[0],ruta[1])
			await esperar()
			assert(hub.columna.size.x<=1600 and hub.columna.size.y<=900 and hub.centro.size.x<=1570)
	s.duelo=s.Duelo.new(s.equipo.gladiadores[0],0,0,2)
	change_scene_to_file("res://scenes/arena/arena.tscn")
	await scene_changed
	var arena: Variant=current_scene
	arena.acciones.get_child(0).pressed.emit()
	arena.acentuar(0.1,4)
	assert(arena.impacto==0 and arena.amplitud==0)
	root.push_input(k)
	assert(arena.velocidad==2)
	await abrir()
	a.panel.restaurar()
	a.panel.aplicar()
	await esperar()
	assert(a.valores.texto==0 and a.botones.rapidez==JOY_BUTTON_X and not k.is_action_pressed("rapidez"))
	assert(DirAccess.remove_absolute(a.ruta)==OK)
	assert(DirAccess.remove_absolute(root.get_node("SaveManager").ruta(nombre))==OK)
	print("OK F2.7 · escalas, contraste, controles, pausa y persistencia")
	quit()
