extends SceneTree

const M = preload("res://scripts/core/models.gd")
const Combate = preload("res://scripts/combat/combat_manager.gd")

func _initialize() -> void:
	probar.call_deferred()

func probar() -> void:
	create_timer(15).timeout.connect(quit.bind(1))
	var s: Variant = root.get_node("GameState")
	var perfil: String = "raciones_%d" % Time.get_ticks_usec()
	assert(s.nueva(perfil,preload("res://tests/plantilla.gd").DUELO) and s.equipo.raciones == 20)
	assert(M.Equipo.new({"dinero":100}).raciones == 20)
	assert(s.jornada.produccion() == 0 and not s.jornada.mejorar("granja"))
	s.equipo.raciones = 1
	s.datos.evento_pendiente = 0
	assert(not s.cerrar_dia(false) and s.equipo.raciones == 1)
	s.datos.evento_pendiente = -1
	assert(s.cerrar_dia(false) and s.resumen.contains("hambre"))
	assert(s.cargar(perfil) and s.equipo.raciones == 0)
	var g: M.Gladiador = s.equipo.gladiadores[1]
	assert(g.hambriento and g.hp_actual == g.hp and not s.equipo.gladiadores[0].hambriento)
	var combate: Combate = Combate.new()
	root.add_child(combate)
	combate.iniciar(s.Duelo.new(g,1,0),Rect2(0,0,1280,720))
	var energia: Variant = combate.luchadores[0].stamina
	assert(energia.valor == 90 and combate.luchadores[1].stamina.valor == 100)
	assert(energia.gastar(25))
	energia.recuperar(5)
	assert(energia.valor == 90)
	combate.free()
	s.equipo.dinero = 29
	assert(not s.comprar_raciones() and g.hambriento and s.equipo.raciones == 0)
	s.equipo.dinero = 600
	var hub: Variant = load("res://scenes/ui/main_hub.tscn").instantiate()
	root.add_child(hub)
	for ancho: int in [1600,1280]:
		root.size = Vector2i(ancho,720)
		root.content_scale_size = root.size
		hub.mostrar(1,hub.DESPENSA)
		await process_frame
		await process_frame
		assert(hub.centro.get_combined_minimum_size().x <= ancho-32)
	for b: Button in hub.find_children("*","Button",true,false):
		if b.text.begins_with("Comprar 10 raciones"):
			b.pressed.emit()
			break
	assert(not g.hambriento and s.Duelo.new(g,1,0).resistencia_maxima == 100)
	assert(s.cargar(perfil) and s.equipo.dinero == 570 and s.equipo.raciones == 9)
	assert(s.jornada.comensales(true).is_empty() and s.equipo.oro_ganado_acumulado == 0)
	s.datos.evento_pendiente = -1
	s.equipo.dinero = 25000
	assert(s.jornada.mejorar("herrero"))
	for nivel: int in range(1,6):
		assert(s.jornada.mejorar("granja") and s.jornada.produccion() == nivel*2)
	assert(s.jornada.asignar("granja",s.equipo.gladiadores[0],1))
	s.equipo.gladiadores[1].ocupacion = "medico"
	s.equipo.gladiadores.append(M.Gladiador.new({"estado":"muerto","hp_actual":0}))
	s.equipo.gladiadores.append(M.Gladiador.new({"ocupacion":"ocupado","razon_ocupacion":"entrenamiento"}))
	assert(s.jornada.produccion() == 12 and s.cerrar_dia(false))
	assert(s.equipo.raciones == 18 and s.jornada.produccion() == 10)
	assert(s.equipo.oro_ganado_acumulado == 150)
	assert(DirAccess.remove_absolute(root.get_node("SaveManager").ruta(perfil)) == OK)
	print("OK raciones, hambre, mercado, energía, producción y ocupaciones")
	quit(0)
