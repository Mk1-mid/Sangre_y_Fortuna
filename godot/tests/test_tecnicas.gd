extends SceneTree

const M = preload("res://scripts/core/models.gd")
const D = preload("res://scripts/core/duelo.gd")
const H = preload("res://scripts/combat/habilidades.gd")
const F = preload("res://scripts/core/formacion.gd")
const Energia = preload("res://scripts/combat/stamina.gd")

func _initialize() -> void:
	probar.call_deferred()

func ciclos() -> void:
	var stats: Array = ["Alumno",100,20,10,10,10,10]
	var h: H = H.new("Murmillo",stats)
	h.lista = [H.arbol("Murmillo")[0],H.ESCUELA.muro,H.ESCUELA.guardia]
	h.aplicar(stats)
	assert(is_equal_approx(stats[3],10.8))
	assert(h.evaluar(1.0).is_empty())
	h.contadores.CRITICOS_RECIBIDOS = 1
	var activadas: Array[String] = h.evaluar(0.25)
	assert("Furia Desatada" in activadas and "Muro de escudos" in activadas)
	assert(h.evaluar(0.25).is_empty())
	for n: int in 4: h.fin_ataque()
	h.avanzar(4.99)
	h.contadores.CRITICOS_RECIBIDOS += 1
	assert(h.evaluar(0.25).is_empty())
	h.avanzar(0.01)
	assert(h.evaluar(0.25).is_empty())
	h.contadores.CRITICOS_RECIBIDOS += 1
	assert(h.evaluar(0.25)==["Muro de escudos"])
	h.avanzar(7)
	assert(h.evaluar(1.0).is_empty() and h.evaluar(0.2).is_empty())
	var energia: Energia = Energia.new()
	h.lista = [H.ESCUELA.remate,H.ESCUELA.carga]
	assert(h.elegir_activa(1.0,energia)=="" and energia.valor==100)
	h.contadores.CRITICOS_PROPIOS = 1
	energia.valor = 9
	assert(h.elegir_activa(0.25,energia)=="" and energia.valor==9)
	energia.valor = 12
	assert(h.elegir_activa(0.25,energia)=="Carga feroz" and energia.valor==2)
	h.fin_ataque()
	h.fin_ataque()
	h.avanzar(4)
	energia.recuperar(3)
	assert(h.elegir_activa(1.0,energia)=="")
	h.contadores.CRITICOS_PROPIOS += 1
	assert(h.elegir_activa(1.0,energia)=="Carga feroz")

func migracion() -> void:
	for tipo: String in H.PLANES:
		var todas: Array = []
		for h: Array in H.arbol(tipo): todas.append(h[0])
		var ficha: Dictionary = {"tipo":tipo,"aprendidas":todas,"habilidades_desactivadas":[todas[1]]}
		var equipo: M.Equipo = M.Equipo.new({"gladiadores":[ficha]})
		var g: M.Gladiador = equipo.gladiadores[0]
		assert(g.aprendidas==todas and todas[1] in g.desactivadas)
		for grupo: String in H.CUPOS: assert(g.ranuras(grupo).size()<=H.CUPOS[grupo])
		assert(g.ranuras("Insignia")==[todas[0]])
		assert(not g.cambiar_habilidad("Inexistente"))
		assert(g.cambiar_habilidad(todas[0]) and g.ranuras("Insignia").is_empty())
		var copia: M.Gladiador = M.Equipo.new(equipo.serializar()).gladiadores[0]
		assert(copia.aprendidas==todas and copia.equipadas()==g.equipadas())

func probar() -> void:
	create_timer(15).timeout.connect(quit.bind(1))
	ciclos()
	migracion()
	var s: Variant = root.get_node("GameState")
	var perfil: String = "tecnicas_%d" % Time.get_ticks_usec()
	assert(s.nueva(perfil,preload("res://tests/plantilla.gd").DUELO))
	var oro: int = s.equipo.dinero
	var g: M.Gladiador = s.equipo.gladiadores[1]
	# Partida 3C.1 con las diez técnicas antiguas del Retiarius.
	for clave: Variant in H.LEGADO[g.tipo]:
		g.aprendidas.append(H.CATALOGO[g.tipo][clave][0] if clave is int else H.ESCUELA[clave][0])
	g.normalizar_ranuras()
	assert(g.equipadas().size()==7 and not g.cambiar_habilidad("Reflejos Felinos"))
	assert(not g.cambiar_habilidad("Temple de hierro"))
	assert(g.cambiar_habilidad("Guardia firme") and g.cambiar_habilidad("Reflejos Felinos"))
	assert(g.cambiar_habilidad("Muro de escudos") and g.cambiar_habilidad("Temple de hierro"))
	g.en_estudio = "Muro de escudos"
	g.aprendidas.erase(g.en_estudio)
	g.desactivadas.erase(g.en_estudio)
	assert(F.completar(g).contains("sin ranura libre") and "Muro de escudos" in g.desactivadas)
	var hub: Variant = load("res://scenes/ui/main_hub.tscn").instantiate()
	root.add_child(hub)
	hub.ver(1,-3)
	hub.priorizar(g,"Estocada final")
	for ancho: int in [1280,1600]:
		root.size = Vector2i(ancho,720)
		root.content_scale_size = root.size
		hub.ver(1,-3)
		for frame: int in 4: await process_frame
		assert(hub.centro.get_combined_minimum_size().x<=ancho-32)
	hub.free()
	assert(s.cargar(perfil) and s.equipo.dinero==oro)
	g = s.equipo.gladiadores[1]
	assert(g.activas_ordenadas()==["Estocada final","Carga feroz"])
	assert(g.aprendidas.size()==10 and g.equipadas().size()==7)
	var d: D = D.new(g,1,0,0)
	s.duelo = d
	var arena: Variant = load("res://scenes/arena/arena.tscn").instantiate()
	root.add_child(arena)
	arena.set_physics_process(false)
	var a: Variant = arena.manager.luchadores[0]
	var b: Variant = arena.manager.luchadores[1]
	a.position = Vector2(500,360)
	b.position = Vector2(610,360)
	d.vida[0] = 20
	a.habilidades.contadores.CRITICOS_PROPIOS = 1
	arena.simular(1.0/60)
	assert(a.habilidades.enfriamientos["Estocada final"]==6.0)
	assert(not a.habilidades.enfriamientos.has("Carga feroz"))
	assert(a.stamina.valor==100-a.costo_ataque-14)
	assert(arena.auras[0].has("Estocada final"))
	a.estados.aplicar("inmovilizacion")
	a.position = Vector2(300,360)
	b.position = Vector2(980,360)
	arena.pausa = true
	arena.simular(2)
	assert(a.habilidades.enfriamientos["Estocada final"]==6.0)
	arena.pausa = false
	arena.simular(0.1)
	arena.velocidad = 2
	arena.simular(0.2)
	assert(is_equal_approx(a.habilidades.enfriamientos["Estocada final"],5.5))
	s.duelo = null
	arena.free()
	assert(DirAccess.remove_absolute(root.get_node("SaveManager").ruta(perfil))==OK)
	print("OK categorías, enfriamientos, stamina, prioridad, ranuras, migración y reloj de Arena")
	quit(0)
