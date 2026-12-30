extends SceneTree

func _initialize() -> void:
	probar.call_deferred()

func probar() -> void:
	create_timer(10).timeout.connect(quit.bind(1))
	seed(7201)
	var s: Variant = root.get_node("GameState")
	var perfil: String = "jornada_test_%d" % Time.get_ticks_usec()
	assert(s.nueva(perfil,preload("res://tests/plantilla.gd").DUELO))
	s.equipo.dinero = 5000
	assert(s.jornada.nobles.size() in [5,6,7])
	for p: Dictionary in s.jornada.nobles:
		assert(p.gladiadores.size() in [2,3,4])
	assert(s.jornada.mejorar("herrero") and s.jornada.mejorar("cantera"))
	s.equipo.gladiadores[1].xp = 60
	assert(s.jornada.asignar("cantera",s.equipo.gladiadores[1],1))
	s.equipo.prestamos_pendientes.append({"dias_restantes":1,"devuelve":650})
	s.equipo.penitencia_fama_dias = 1
	s.duelo = s.Duelo.new(s.equipo.gladiadores[0],0,0)
	s.duelo.vida[0] = 0
	assert(s.finalizar().begins_with("Derrota"))
	assert(s.datos.get("dia",1) == 1 and not s.cerrar_dia(false))
	assert(s.cerrar_dia(true) and not s.cerrar_dia(true))
	assert(s.datos.dia == 2 and s.equipo.dinero == 2600)
	assert(s.resumen.contains("Velox") and s.resumen.contains("+50") and s.resumen.contains("650"))
	assert(s.cargar(perfil))
	assert(s.equipo.gladiadores[1].ocupacion == "disponible")
	assert(s.equipo.gladiadores[1].nivel == 2 and s.progreso.valor("auto_nivel_up") == 1)
	assert(s.equipo.gladiadores[0].combates_perdidos == 1)
	assert(s.equipo.gladiadores[0].moral == 59 and s.equipo.gladiadores[0].fatiga == 25)
	assert(s.equipo.gladiadores[1].moral == 74 and s.equipo.gladiadores[1].fatiga == 15)
	assert(s.equipo.gladiadores[0].hp_actual == 1 and s.equipo.gladiadores[0].estado == "herido")
	assert(s.equipo.oro_ganado_acumulado == 200)
	assert(s.equipo.prestamos_pendientes.is_empty() and s.equipo.penitencia_fama_dias == 0)
	s.datos.evento_pendiente = 0
	assert(not s.cerrar_dia(false))
	assert(s.jornada.resolver(1) != "")
	change_scene_to_file("res://scenes/ui/main_hub.tscn")
	await scene_changed
	current_scene.call("pasar_dia")
	assert(s.datos.dia == 3 and s.equipo.dinero == 2650)
	assert(s.cargar(perfil) and s.datos.dia == 3)
	var victorias: int = 0
	var derrotas: int = 0
	for i: int in 50:
		s.datos.evento_pendiente = -1
		s.jornada.avanzar()
	for p: Dictionary in s.jornada.nobles:
		victorias += p.victorias
		derrotas += p.derrotas
	assert(victorias > 0 and victorias == derrotas)
	assert(s.guardar() and s.cargar(perfil))
	assert(s.datos.patricios.historial_npc.size() == mini(30,victorias))
	assert(DirAccess.remove_absolute(root.get_node("SaveManager").ruta(perfil)) == OK)
	print("OK derrota, descanso, préstamo, ocupación, patricios y cierre único")
	quit(0)
