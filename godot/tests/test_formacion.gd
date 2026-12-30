extends SceneTree

const M = preload("res://scripts/core/models.gd")
const H = preload("res://scripts/combat/habilidades.gd")
const F = preload("res://scripts/core/formacion.gd")
const D = preload("res://scripts/core/duelo.gd")
const A = preload("res://scenes/arena/auras.gd")

func comprobar_arena(g: M.Gladiador) -> void:
	var luchador: Variant = load("res://scenes/arena/gladiador.tscn").instantiate()
	root.add_child(luchador)
	luchador.iniciar(0,D.new(g,0,0,1))
	assert(luchador.habilidades.lista.size()==g.aprendidas.size()-g.desactivadas.size())
	if g.aprendidas.is_empty():
		assert(luchador.habilidades.evaluar(0.2).is_empty())
	else:
		assert("Furia Desatada" in luchador.habilidades.evaluar(0.2))
	luchador.free()

func _initialize() -> void:
	prueba.call_deferred()

func prueba() -> void:
	create_timer(12).timeout.connect(quit.bind(1))
	var s: Variant = root.get_node("GameState")
	var perfil: String = "formacion_test_%d" % Time.get_ticks_usec()
	assert(s.nueva(perfil,preload("res://tests/plantilla.gd").DUELO))
	for tipo: String in H.PLANES:
		var nombres: Array = []
		for h: Array in H.arbol(tipo):
			assert(h[0] not in nombres)
			nombres.append(h[0])
		assert(nombres.size()==16)
		var antiguas: Array = H.originales(tipo)
		assert(H.seleccion(tipo,antiguas,[],[]).size()==5)
		for nombre: String in antiguas:
			assert(nombre in nombres or (tipo=="Murmillo" and nombre=="Golpe Certero"))
	var g: M.Gladiador = s.equipo.gladiadores[0]
	assert(g.aprendidas.is_empty())
	comprobar_arena(g)
	assert(A.color_nombre("Carga feroz")==A.ROJO and A.color_nombre("Giro evasivo")==A.AZUL)
	var viejo: Dictionary = s.equipo.serializar()
	viejo.gladiadores[0].erase("aprendidas")
	viejo.gladiadores[0].habilidades_desactivadas = ["Furia Desatada"]
	var antiguo: M.Gladiador = M.Equipo.new(viejo).gladiadores[0]
	assert(antiguo.aprendidas==H.originales(g.tipo) and antiguo.desactivadas==["Furia Desatada"])
	var f: F = s.jornada.formacion
	s.equipo.dinero = 30000
	assert(f.plazas()==0 and not f.contratar())
	assert(s.ampliar_barracas() and f.plazas()==1 and f.contratar() and not f.contratar())
	assert(not f.iniciar(g,0))
	g.arbol_talentos = {"fuerza":4,"resistencia":1,"tecnica":3}
	assert(not f.iniciar(g,1))
	var oro: int = s.equipo.dinero
	assert(f.iniciar(g,0) and not f.iniciar(g,0) and f.ocupadas()==1)
	assert(f.bloqueo(s.equipo.gladiadores[1],0)=="Sin cupos")
	assert(g not in s.jornada.aptos() and not s.jornada.asignar("granja",g,1))
	assert(s.cerrar_dia(false) and s.cargar(perfil))
	g = s.equipo.gladiadores[0]
	assert(g.dias_ocupado==1 and g.aprendidas.is_empty() and s.equipo.dinero==oro-80)
	s.datos.evento_pendiente = -1
	assert(s.cerrar_dia(false))
	s.datos.evento_pendiente = -1
	g = s.equipo.gladiadores[0]
	f = s.jornada.formacion
	assert(g.aprendidas==["Furia Desatada"] and g in s.jornada.aptos())
	comprobar_arena(g)
	assert(not f.iniciar(g,0) and not f.iniciar(g,2) and f.bloqueo(g,1)=="")
	assert(s.ampliar_barracas() and f.plazas()==2)
	assert(s.ampliar_barracas() and f.plazas()==3)
	s.datos.evento_pendiente = F.VETERANO
	assert(s.jornada.resolver(0)!="" and f.dias(1)==2)
	s.datos.evento_pendiente = F.DEUDA
	assert(s.jornada.resolver(0)!="" and f.precio(1)==96)
	assert(s.guardar() and s.cargar(perfil))
	f = s.jornada.formacion
	assert(f.candidatos().is_empty() and f.dias(0)==1 and f.precio(1)==96)
	var otro: F = F.new(M.Equipo.new(s.equipo.serializar()),{})
	assert(otro.contratar())
	var moral: int = otro.e.gladiadores[0].moral
	assert(otro.resolver(F.DEUDA,1)!="" and otro.e.gladiadores[0].moral==moral-15 and otro.dias(1)==2)
	var hub: Variant = load("res://scenes/ui/main_hub.tscn").instantiate()
	root.add_child(hub)
	for ancho: int in [1280,1600]:
		root.size = Vector2i(ancho,720)
		root.content_scale_size = root.size
		for pagina: int in [1,-3]:
			hub.ver(0,pagina)
			for frame: int in 5: await process_frame
			assert(hub.centro.get_combined_minimum_size().x<=ancho-32)
	assert(f.iniciar(s.equipo.gladiadores[0],1))
	assert(DirAccess.remove_absolute(root.get_node("SaveManager").ruta(perfil))==OK)
	print("OK árbol, migración, plazas, jornada, eventos y dos formatos de Barracas")
	quit(0)
