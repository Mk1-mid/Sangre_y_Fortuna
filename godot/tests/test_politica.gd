extends SceneTree

const P = preload("res://scripts/core/politica.gd")
const M = preload("res://scripts/core/models.gd")
const J = preload("res://scripts/core/jornada.gd")
const C = preload("res://scripts/core/contratos.gd")

func _initialize() -> void:
	probar.call_deferred()

func reglas() -> void:
	assert(P.rango(-25)=="Hostil" and P.rango(-24)=="Neutral")
	assert(P.rango(49)=="Neutral" and P.rango(50)=="Aliado")
	var e: M.Equipo = M.Equipo.new({"dinero":500,"honra":80})
	var d: Dictionary = {"dia":3}
	var j: J = J.new(e,d)
	var a: Dictionary = j.nobles[0]
	var b: Dictionary = j.nobles[1]
	assert(P.SABOTAJE not in j.candidatos() and P.APOYO not in j.candidatos())
	a.afinidad = -25
	b.afinidad = 50
	assert(P.ACUSACION in j.candidatos() and P.APOYO in j.candidatos())
	var ofertas: C = C.new(e,{},j.nobles)
	assert(ofertas.estado.ofertas[1].oro==ofertas.estado.ofertas[0].oro+50)
	d.evento_pendiente = P.SABOTAJE
	assert(j.resolver(1)!="" and e.raciones==15 and j.resolver(1)=="")
	d.evento_pendiente = P.ACUSACION
	assert(j.resolver(0)!="" and e.dinero==425)
	d.evento_pendiente = P.APOYO
	assert(j.resolver(0)!="" and e.raciones==23)
	d.evento_pendiente = P.FRONTERA
	assert(j.resolver(0)!="" and e.dinero==305 and e.honra==82)
	d.evento_pendiente = P.HAMBRUNA
	assert(j.resolver(1)!="" and e.raciones==11)
	d.evento_pendiente = P.HAMBRUNA
	assert(j.resolver(1)=="" and d.evento_pendiente==P.HAMBRUNA)
	assert(j.resolver(4)!="" and e.honra==79 and b.afinidad==45 and a.afinidad==-25)
	d.evento_pendiente = P.RUMOR
	var antes: int = j.nobles[2].afinidad
	assert(j.resolver(0)!="" and j.nobles[2].afinidad==antes-5)
	var g: M.Gladiador = M.Gladiador.new({"nombre":"Lucio","hp_actual":20})
	e.gladiadores.append(g)
	b.afinidad = 50
	assert(j.curar(g) and j.politica.favor(b,3)=="")
	e.honra = 80
	assert(j.politica.favor(b,3)!="" and g.dias_ocupado==1)
	assert(j.politica.favor(b,4)=="" and j.politica.estado.favor_desde==10)

func pulsar(hub: Control, inicio: String) -> void:
	for b: Button in hub.find_children("*","Button",true,false):
		if b.text.begins_with(inicio) and not b.disabled:
			b.pressed.emit()
			return
	assert(false,inicio)

func probar() -> void:
	create_timer(15).timeout.connect(quit.bind(1))
	reglas()
	var s: Variant = root.get_node("GameState")
	var perfil: String = "senado_%d" % Time.get_ticks_usec()
	assert(s.nueva(perfil,preload("res://tests/plantilla.gd").DUELO))
	s.datos.dia = 3
	s.equipo.instalaciones = {"granja":{"nivel":2},"cantera":{"nivel":1},"aserradero":{"nivel":3}}
	s.datos.evento_pendiente = P.LEVA
	assert(s.guardar() and s.cargar(perfil))
	var afinidad: int = s.jornada.nobles[2].afinidad
	var hub: Variant = load("res://scenes/ui/main_hub.tscn").instantiate()
	root.add_child(hub)
	for ancho: int in [1600,1280]:
		root.size = Vector2i(ancho,720)
		root.content_scale_size = root.size
		hub.mostrar(3,3)
		await process_frame
		await process_frame
		assert(hub.centro.get_combined_minimum_size().x <= ancho-32)
	assert(s.jornada.resolver(2,[0,0])=="" and s.jornada.aptos().size()==2)
	pulsar(hub,"Elegir 1")
	pulsar(hub,"Ferox")
	pulsar(hub,"Velox")
	pulsar(hub,"Enviar escolta")
	assert(s.cargar(perfil) and s.jornada.aptos().is_empty())
	assert(9 not in s.jornada.candidatos())
	assert(not s.jornada.asignar("granja",s.equipo.gladiadores[0],1))
	hub.mostrar(0,-4)
	assert(hub.find_child("Patio",true,false).actores.is_empty())
	hub.combatir(0)
	assert(s.duelo==null)
	assert(s.cerrar_dia(false) and s.equipo.gladiadores[0].dias_ocupado==2)
	s.datos.evento_pendiente = P.FRONTERA
	hub.mostrar(3,3)
	pulsar(hub,"Ceder trabajadores")
	pulsar(hub,"Granja")
	assert(s.cargar(perfil) and s.jornada.politica.dias("granja")==2)
	hub.mostrar(0)
	var villa: Variant = hub.centro.get_node("Villa")
	assert(villa.get_node("barracas").accessibility_name.contains("2 en misión"))
	assert(villa.get_node("granja").accessibility_name.contains("2 d"))
	var saldo: int = s.equipo.dinero
	for i: int in 2:
		s.datos.evento_pendiente = -1
		assert(s.jornada.ingreso("granja")==37 and s.jornada.produccion()==2)
		assert(s.cerrar_dia(false))
	assert(s.resumen.contains("Ferox vuelve") and s.resumen.contains("recupera su producción"))
	assert(s.cargar(perfil) and s.jornada.produccion()==4 and s.jornada.ingreso("granja")==75)
	assert(s.equipo.dinero==saldo+2*(50+37+100))
	assert(s.jornada.nobles[2].afinidad==afinidad+10 and s.equipo.honra==56)
	for g: M.Gladiador in s.equipo.gladiadores:
		assert(g in s.jornada.aptos() and g.xp==75 and g.fatiga==15)
	s.datos.evento_pendiente = -1
	assert(s.cerrar_dia(false) and s.equipo.gladiadores[0].xp==75)
	assert(DirAccess.remove_absolute(root.get_node("SaveManager").ruta(perfil))==OK)
	print("OK afinidad, favores, intriga, cinco respuestas, escoltas, producción y persistencia")
	quit(0)
