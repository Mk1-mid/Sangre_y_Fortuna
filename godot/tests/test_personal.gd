extends SceneTree

const M = preload("res://scripts/core/models.gd")
const P = preload("res://scripts/core/personal.gd")
const F = preload("res://scripts/core/formacion.gd")
const D = preload("res://scripts/core/duelo.gd")
const C = preload("res://scripts/core/catalogo.gd")

func _initialize() -> void:
	prueba.call_deferred()

func prueba() -> void:
	create_timer(15).timeout.connect(quit.bind(1))
	var s: Variant = root.get_node("GameState")
	var perfil: String = "personal_test_%d" % Time.get_ticks_usec()
	assert(s.nueva(perfil,preload("res://tests/plantilla.gd").DUELO))
	var f: F = s.jornada.formacion
	var p: P = f.personal
	var ofertas: Array[Dictionary] = p.candidatos("doctore")
	assert(ofertas.size()==3 and not p.contratar("doctore",ofertas[0].nombre))
	s.equipo.dinero = 20000
	assert(s.ampliar_barracas())
	var oro: int = s.equipo.dinero
	assert(p.contratar("doctore",ofertas[0].nombre) and s.equipo.dinero==oro-150)
	assert(not p.contratar("doctore",ofertas[0].nombre))
	assert(f.dias(3,"Murmillo")==7 and f.dias(3,"Thraex")==8)
	var g: M.Gladiador = s.equipo.gladiadores[0]
	g.arbol_talentos = {"fuerza":1,"resistencia":1}
	assert(f.iniciar(g,0) and g.dias_ocupado==1)
	assert(p.contratar("doctore",ofertas[1].nombre) and g.dias_ocupado==1)
	assert(f.precio(1)==102 and f.precio(6)==120 and f.precio(0)==80)
	p.afinidad("doctore",45)
	s.datos.evento_pendiente = F.DEUDA
	assert(s.jornada.resolver(0)!="" and p.activos.doctore.afinidad==65)
	assert(p.contratar("herrero",p.candidatos("herrero")[0].nombre))
	assert(s.precio(C.ITEMS[0],false)==47 and s.precio(C.ITEMS[0],true)==25)
	assert(s.precio(C.ITEMS[1],false)==75)
	oro = s.equipo.dinero
	assert(s.comerciar(C.ITEMS[0],false) and s.equipo.dinero==oro-47)
	assert(p.contratar("medico",p.candidatos("medico")[0].nombre))
	var prueba_alta: M.Gladiador = M.Gladiador.new(g.serializar())
	var suplentes: P = P.new(M.Equipo.new(s.equipo.serializar()),{})
	assert(suplentes.contratar("medico","Aulo Cornelio"))
	suplentes.alta(prueba_alta)
	assert(is_equal_approx(D.new(prueba_alta,0,0,0).sin_talentos[3],prueba_alta.defensa_total()*1.06))
	assert(suplentes.contratar("medico","Cayo Cornelio"))
	suplentes.alta(prueba_alta)
	prueba_alta = M.Gladiador.new(prueba_alta.serializar())
	assert(prueba_alta.bono_medico==0 and prueba_alta.balsamo==25)
	prueba_alta.ajustar_condicion(0,-35)
	prueba_alta.registrar_pelea(true,true)
	assert(prueba_alta.fatiga==0 and prueba_alta.balsamo==0)
	prueba_alta.registrar_pelea(true,true)
	assert(prueba_alta.fatiga==25)
	var paciente: M.Gladiador = s.equipo.gladiadores[1]
	paciente.hp_actual -= 10
	assert(s.jornada.curar(paciente))
	assert(s.cerrar_dia(false) and s.cargar(perfil))
	f = s.jornada.formacion
	p = f.personal
	assert(p.activos.doctore.afinidad==70 and f.precio(1)==76)
	assert(s.equipo.gladiadores[1].bono_medico==0)
	assert(s.equipo.gladiadores[0].aprendidas.size()==1)
	s.datos.evento_pendiente = -1
	assert(s.cerrar_dia(false) and s.cargar(perfil))
	p = s.jornada.formacion.personal
	paciente = s.equipo.gladiadores[1]
	assert(paciente.bono_medico==5)
	assert(p.candidatos("doctore")[0].nombre==ofertas[0].nombre)
	s.datos.evento_pendiente = -1
	assert(s.cerrar_dia(false))
	s.datos.evento_pendiente = -1
	p = s.jornada.formacion.personal
	assert(not p.contratar("doctore",ofertas[0].nombre))
	assert(p.contratar("doctore",p.candidatos("doctore")[0].nombre))
	assert(p.activos.doctore.afinidad==0 and s.datos.doctore.deuda=="pagada")
	paciente = s.equipo.gladiadores[1]
	var hub: Variant = load("res://scenes/ui/main_hub.tscn").instantiate()
	root.add_child(hub)
	for ancho: int in [1280,1600]:
		root.size = Vector2i(ancho,720)
		root.content_scale_size = root.size
		for pagina: int in [-4,-5,-1,-7,-8,-9,-3]:
			hub.mostrar(0,pagina)
			for frame: int in 4: await process_frame
			assert(hub.centro.get_combined_minimum_size().x<=ancho-32)
	s.duelo = D.new(paciente,1,0,0)
	assert(is_equal_approx(s.duelo.sin_talentos[2],paciente.ataque_arena()*1.05))
	s.duelo.vida[1] = 0
	assert(s.finalizar()!="" and paciente.bono_medico==0)
	assert(DirAccess.remove_absolute(root.get_node("SaveManager").ruta(perfil))==OK)
	print("OK personal, rotación, afinidad, cursos, alta, combate, precios y guardado")
	quit(0)
