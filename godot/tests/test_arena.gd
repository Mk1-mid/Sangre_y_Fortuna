extends SceneTree

func _initialize() -> void:
	probar.call_deferred()

func probar() -> void:
	seed(305)
	create_timer(150).timeout.connect(quit.bind(1))
	var s: Variant = root.get_node("GameState")
	var perfil: String = "duelo_test_%d" % Time.get_ticks_usec()
	assert(s.nueva(perfil,preload("res://tests/plantilla.gd").DUELO))
	s.equipo.dinero = 5000 # Presupuesto de la prueba de edificios.
	assert(not s.jornada.mejorar("cantera"))
	assert(s.jornada.mejorar("herrero"))
	assert(s.jornada.mejorar("cantera"))
	assert(s.jornada.avanzar() == 50)
	s.datos.evento_pendiente = 0
	assert(s.guardar() and s.cargar(perfil))
	assert(s.jornada.avanzar() == 0)
	assert(s.jornada.resolver(1) != "" and s.equipo.honra == 52)
	assert(s.guardar())
	change_scene_to_file("res://scenes/ui/main_hub.tscn")
	await scene_changed
	current_scene.call("mostrar",0,-1)
	current_scene.call("mostrar",2,0)
	s.equipo.gladiadores[0].arbol_talentos.tecnica = 5
	current_scene.call("combatir",0)
	await scene_changed
	assert(current_scene.name == "Arena")
	s.duelo.vida[1] = 1.0
	s.duelo.actores[1][2] = 1
	s.duelo.actores[1][6] = 0
	s.duelo.turno = 0
	for i: int in 1200:
		await process_frame
		if s.duelo.liquidado: break
	assert(s.duelo.liquidado and s.duelo.terminado())
	assert(s.datos.dia == 2 and s.datos.fin_arena)
	assert(s.finalizar().is_empty())
	assert(current_scene.get("manchas").size() > 0)
	current_scene.call("volver")
	await scene_changed
	assert(s.datos.dia == 3 and not s.datos.fin_arena)
	assert(s.equipo.raciones == 16)
	assert(s.equipo.gladiadores[0].fatiga == 25 and s.equipo.gladiadores[0].moral == 95)
	assert(not s.cerrar_dia(true))
	assert(s.cargar(perfil) and s.datos.puntos_liga == 10)
	assert(s.equipo.raciones == 16)
	assert(s.datos.dia == 3 and s.equipo.honra == 53)
	assert(s.equipo.gladiadores[0].xp in range(61,75))
	assert(s.progreso.cobrar("combate_1"))
	assert(s.guardar() and s.cargar(perfil))
	assert(not s.progreso.cobrar("combate_1"))
	assert(s.equipo.dinero == 2200)
	s.datos.evento_pendiente = -1
	assert(s.jornada.asignar("cantera",s.equipo.gladiadores[0],3))
	assert(s.guardar() and s.cargar(perfil))
	current_scene.call("mostrar",0,-1)
	for dia: int in 3:
		s.datos.evento_pendiente = -1
		s.jornada.avanzar()
	assert(s.equipo.trabajadores_activos.is_empty())
	assert(s.equipo.gladiadores[0].ocupacion == "disponible")
	assert(s.equipo.materiales.values().reduce(func(a: int,b: int) -> int: return a+b,0) == 2)
	assert(s.jornada.nivel("cantera") == 1 and s.jornada.nivel("herrero") == 2)
	# Aislar los eventos aleatorios: la epidemia puede ocupar al siguiente luchador.
	assert(s.guardar())
	for id: int in 12:
		s.equipo.honra = 75 if id == 10 else 15 if id in [4,5,11] else 50
		s.equipo.habilitado_clandestino = true
		s.equipo.rumor_ofrecido = false
		s.equipo.gladiadores[0].combates_ganados = 3
		s.jornada.nobles[0].afinidad = -60
		s.datos.evento_pendiente = id
		current_scene.call("mostrar",3,3)
		assert(s.jornada.resolver(0) != "")
	assert(s.cargar(perfil))
	for rango: int in 4:
		var duelo: Variant = s.Duelo.new(s.equipo.gladiadores[1],1,rango)
		for i: int in 500:
			if duelo.terminado(): break
			duelo.impactar(i%2)
		assert(duelo.terminado())
	s.datos.evento_pendiente = -1
	current_scene.call("combatir",0)
	await scene_changed
	for frame: int in 6000:
		await process_frame
		if s.duelo.liquidado: break
	assert(s.duelo.liquidado)
	var antes: int = s.datos.dia
	assert(s.cargar(perfil) and s.equipo.gladiadores[0].combates_totales == 2)
	assert(s.datos.dia == antes+1)
	assert(s.cargar(perfil) and s.datos.dia == antes+1)
	assert(DirAccess.remove_absolute(root.get_node("SaveManager").ruta(perfil)) == OK)
	print("OK arena, liga, instalaciones, ingresos, 12 eventos y cobro único")
	quit(0)
