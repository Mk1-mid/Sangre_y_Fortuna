extends SceneTree

const C = preload("res://scripts/core/catalogo.gd")
const E = preload("res://scripts/core/equipamiento.gd")

func _initialize() -> void:
	probar.call_deferred()

func probar() -> void:
	create_timer(12).timeout.connect(quit.bind(1))
	var a: Variant = root.get_node("AudioManager")
	a.reproducir = true
	var s: Variant = root.get_node("GameState")
	var perfil: String = "pulido_%s" % Time.get_ticks_usec()
	a.archivo = "user://"+perfil+".cfg"
	a.silencio = false
	a.volumen = 65
	a.aplicar()
	var menu: Variant = load("res://scenes/ui/main_menu.tscn").instantiate()
	root.add_child(menu)
	assert(a.contexto=="villa" and a.musica.playing)
	var villa: AudioStream = a.musica.stream
	menu.audio()
	var barra: HSlider = menu.opciones.get_child(1)
	var mute: Button = menu.opciones.get_child(2)
	barra.value = 32
	mute.button_pressed = true
	assert(a.musica.stream_paused)
	a.ambiente("arena")
	assert(a.musica.stream!=villa and a.musica.stream_paused)
	a.volumen = 100
	a.silencio = false
	a.leer()
	assert(a.volumen==32 and a.silencio)
	mute.button_pressed = false
	assert(a.musica.playing and not a.musica.stream_paused)
	for k: String in a.EFECTOS:
		a.efecto(k)
		assert(a.efectos[k].playing and a.efectos[k].stream.get_length()>0)
	assert(s.nueva(perfil,preload("res://tests/plantilla.gd").DUELO))
	for item: Array in C.ITEMS:
		if E.ranura(item[0]) in ["armor","escudo","casco"]:
			assert(item[3]==E.DATOS[item[0]].tier)
			if item[3]>1: assert(not s.comerciar(item,false))
	assert(s.equipo.dinero==600)
	assert(not s.progreso.cobrar("dinero_1"))
	s.equipo.dinero = 5000
	var hacha: Array = C.ITEMS[12]
	assert(s.precio(hacha,false)==800 and s.precio(hacha,true)==400)
	assert(not s.comerciar(hacha,false))
	s.datos.facilities = {"herrero_nivel":4}
	assert(s.comerciar(hacha,false) and s.equipo.dinero==4200)
	assert(s.comerciar(hacha,true) and s.equipo.dinero==4600)
	assert(s.cargar(perfil) and s.equipo.dinero==4600)
	menu.queue_free()
	await process_frame
	a.detener()
	# El mezclador de audio libera las voces en su propio hilo.
	await create_timer(1.0).timeout
	assert(not a.musica.playing)
	for canal: AudioStreamPlayer in a.efectos.values(): assert(not canal.playing)
	assert(DirAccess.remove_absolute(root.get_node("SaveManager").ruta(perfil))==OK)
	assert(DirAccess.remove_absolute(a.archivo)==OK)
	print("OK audio, opciones, requisitos de Herrero, compra y reventa")
	quit(0)
