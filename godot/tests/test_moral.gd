extends SceneTree

const M = preload("res://scripts/core/models.gd")
const D = preload("res://scripts/core/duelo.gd")
const J = preload("res://scripts/core/jornada.gd")

func _initialize() -> void:
	probar.call_deferred()

func probar() -> void:
	create_timer(10).timeout.connect(quit.bind(1))
	var g: M.Gladiador = M.Gladiador.new({"nombre":"Tito","tipo":"Murmillo"})
	assert(g.moral == 70 and g.fatiga == 0)
	for valor: int in [0,39,40,79,80,100]:
		g.moral = valor
		var d: D = D.new(g,0,0)
		assert(is_equal_approx(d.actores[0][2],g.attack*(0.95 if valor<40 else 1.05 if valor>=80 else 1.0)))
		assert(is_equal_approx(d.actores[0][5],g.critico*(0.90 if valor<40 else 1.05 if valor>=80 else 1.0)))
	for valor: int in [0,59,60,79,80,100]:
		g.fatiga = valor
		var d: D = D.new(g,0,0)
		assert(d.resistencia_maxima == (100 if valor<60 else 90 if valor<80 else 80))
		assert(is_equal_approx(d.actores[0][4],g.velocidad_total()*(0.9 if valor>=80 else 1.0)))
	g.hambriento = true
	assert(D.new(g,0,0).resistencia_maxima == 70)
	g.ajustar_condicion(10,25)
	assert(g.fatiga==100 and g.moral==100)
	g.ocupacion = "medico"
	g.cerrar_actividad()
	assert(g.fatiga == 50 and g.moral == 85)
	g.ocupacion = "disponible"
	g.hambriento = false
	g.cerrar_actividad()
	assert(g.fatiga == 15 and g.moral == 94)
	g.registrar_pelea(false,false)
	g.cerrar_actividad()
	assert(g.fatiga == 30 and g.moral == 83)
	g.ajustar_condicion(-120,-100)
	assert(g.fatiga == 0 and g.moral == 0)
	var e: M.Equipo = M.Equipo.new()
	var otro: M.Gladiador = M.Gladiador.new({"nombre":"Marco","tipo":"Secutor"})
	e.gladiadores.append(g)
	e.gladiadores.append(otro)
	var j: J = J.new(e,{})
	j.herir(g,1.0)
	j.herir(g,1.0)
	assert(g.estado=="muerto" and otro.moral==60)
	var s: Variant = root.get_node("GameState")
	var perfil: String = "moral_%d" % Time.get_ticks_usec()
	assert(s.nueva(perfil,preload("res://tests/plantilla.gd").DUELO))
	g = s.equipo.gladiadores[0]
	g.fatiga = 55
	s.duelo = D.new(g,0,0)
	s.duelo.vida[1] = 0
	assert(s.finalizar()!="" and s.finalizar()=="")
	assert(s.cargar(perfil) and s.resumen.contains("Ferox → Inspirado / Agotado"))
	assert(s.cargar(perfil))
	g = s.equipo.gladiadores[0]
	assert(g.moral==86 and g.fatiga==80 and not g.combatio_hoy)
	assert(s.equipo.gladiadores[1].moral==79)
	s.datos.evento_pendiente = -1
	assert(s.cerrar_dia(false) and s.resumen.contains("Ferox → Inspirado / Fresco"))
	assert(s.equipo.gladiadores[0].fatiga==45 and s.equipo.gladiadores[0].moral==95)
	assert(DirAccess.remove_absolute(root.get_node("SaveManager").ruta(perfil))==OK)
	print("OK moral, fatiga, umbrales, bajas, descanso, resumen y cierre interrumpido")
	quit(0)
