extends SceneTree

const J=preload("res://scripts/core/jornada.gd")
const M=J.M
const R=preload("res://scripts/core/reclutamiento.gd")

func _initialize() -> void:
	create_timer(45).timeout.connect(quit.bind(1))
	probar.call_deferred()

func equipo(n: int,oro: int,hp: int) -> M.Equipo:
	var e: M.Equipo=M.Equipo.new({"dinero":oro,"raciones":0,"espacios_totales":10,"literas":5})
	for i: int in n:
		var g: M.Gladiador=M.Gladiador.new({"nombre":"Paciente"+str(i),"hp_actual":hp,"estado":"herido"})
		g.salud=J.Tratamientos.L.Salud.new({"puntos":{"brazo_der":85,"cabeza":85,"torso":85}})
		e.gladiadores.append(g)
	return e

func avanzar(j: J) -> void:
	j.d.evento_pendiente=-1
	j.avanzar()
	assert(j.e.dinero>=0)
	j.d.evento_pendiente=-1

func emergencia(n: int,oro: int,nivel: int,mora: bool) -> int:
	var e: M.Equipo=equipo(n,oro,1)
	var j: J=J.new(e,{"dia":20,"facilities":{"medico_nivel":nivel}})
	if mora:
		j.auxilio.registro.saldo=120
		j.auxilio.registro.vence=19
		assert(not j.auxilio.pedir())
	for dia: int in range(1,15):
		for g: M.Gladiador in e.gladiadores:
			if not g.libre(): continue
			if not j.curar(g): j.auxilio.triaje(g)
		avanzar(j)
		for g: M.Gladiador in e.gladiadores:
			if g.apto() and g.hp_actual>=g.hp*0.75: return dia
	return -1

func saturacion(nivel: int) -> void:
	var e: M.Equipo=equipo(10,8000,1)
	e.raciones=500
	var j: J=J.new(e,{"dia":1})
	for i: int in nivel-1: assert(j.hospital.mejorar())
	var precio: int=8000-e.dinero
	assert(precio==[0,0,400,1300,3100,6300][nivel])
	var espera: int=0
	for dia: int in range(1,24):
		for g: M.Gladiador in e.gladiadores:
			if g.libre() and g.salud.expediente.ingresos.is_empty() and not j.curar(g): espera+=1
		avanzar(j)
		if j.aptos().size()==10 and e.gladiadores.all(func(g: M.Gladiador)->bool: return g.hp_actual>=g.hp*0.75):
			assert(8000-e.dinero==precio+350)
			print("Saturación Nv.",nivel," · días ",dia," · jornadas en cola ",espera)
			return
	assert(false,"Cola sin salida")

func integral() -> void:
	for inicial: int in range(101):
		var e: M.Equipo=equipo(1,120,1)
		var g: M.Gladiador=e.gladiadores[0]
		g.fatiga=inicial
		var j: J=J.new(e,{"dia":1,"facilities":{"medico_nivel":4}})
		assert(j.tratamientos.ingresar(g,"integral"))
		for i: int in 3: avanzar(j)
		assert(g.fatiga==0 and g.reserva_integral==30 and e.dinero==0)
		g=M.Gladiador.new(JSON.parse_string(JSON.stringify(g.serializar())))
		assert(g.reserva_integral==30)
		g.balsamo=15
		g.ajustar_condicion(0,15)
		assert(g.reserva_integral==30)
		g.registrar_pelea(true,true)
		assert(g.fatiga==0 and g.reserva_integral==5)
		g.ajustar_condicion(0,15)
		assert(g.fatiga==10 and g.reserva_integral==0)
	assert(M.Gladiador.new({"nombre":"Legado"}).reserva_integral==0)

func clinica() -> void:
	for id: int in range(-1,6):
		var e: M.Equipo=equipo(1,120,30)
		var j: J=J.new(e,{"dia":1,"facilities":{"medico_nivel":4}})
		if id>=0: j.d.personal.medico={"nombre":"Lucio","nivel":2,"afinidad":70,"rama_medica":id,"especialidad":"Vendas reforzadas"}
		var g: M.Gladiador=e.gladiadores[0]
		g.fatiga=100
		g.salud=J.Tratamientos.L.Salud.new({"puntos":{"brazo_der":80,"torso":80,"cabeza":80,"pierna_izq":39}})
		assert(j.curar(g))
		avanzar(j)
		var pts: Dictionary=g.salud.puntos
		assert(pts.brazo_der==(38 if id in [0,1] else 50))
		assert(pts.torso==(38 if id==1 else 50))
		assert(pts.cabeza==(36 if id==2 else 38 if id==1 else 50))
		assert(g.hp_actual==(90 if id==3 else 76))
		assert(g.fatiga==(25 if id==4 else 50) and pts.pierna_izq==(1 if id==4 else 0 if id==0 else 9))
		g.hp_actual=30
		g.salud=J.Tratamientos.L.Salud.new()
		assert(j.tratamientos.ingresar(g,"campana"))
		assert(g.hp_actual==(80 if id==5 else 69 if id==3 else 55))

func migracion() -> void:
	var s: Variant=root.get_node("GameState")
	var perfil: String="medicina58_%d"%Time.get_ticks_usec()
	assert(s.nueva(perfil,preload("res://tests/plantilla.gd").DUELO))
	var g: M.Gladiador=s.equipo.gladiadores[0]
	var original: Dictionary=g.serializar()
	assert(not original.has("reserva_integral"))
	s.datos.facilities.medico_nivel=4
	g.hp_actual=1
	g.fatiga=100
	assert(s.jornada.tratamientos.ingresar(g,"integral"))
	avanzar(s.jornada)
	assert(s.guardar() and s.cargar(perfil))
	g=s.equipo.gladiadores[0]
	assert(g.dias_ocupado==2 and g.reserva_integral==0)
	avanzar(s.jornada)
	avanzar(s.jornada)
	assert(g.reserva_integral==30 and g.salud.expediente.ingresos.size()==1)
	g.registrar_pelea(true,true)
	assert(s.guardar() and s.cargar(perfil))
	g=s.equipo.gladiadores[0]
	assert(g.reserva_integral==5 and g.fatiga==0)
	g.ajustar_condicion(0,10)
	assert(s.guardar() and s.cargar(perfil))
	g=s.equipo.gladiadores[0]
	assert(g.fatiga==5 and g.reserva_integral==0)
	assert(DirAccess.remove_absolute(root.get_node("SaveManager").ruta(perfil))==OK)

func probar() -> void:
	migracion()
	seed(3858)
	integral()
	clinica()
	var peor: int=0
	var casos: int=0
	for nivel: int in range(1,6):
		saturacion(nivel)
		for n: int in [1,2,4,10]:
			for oro: int in [0,1,25,34,35]:
				for deuda: bool in [false,true]:
					var dias: int=emergencia(n,oro,nivel,deuda)
					assert(dias>0 and dias<=14)
					peor=maxi(peor,dias)
					casos+=1
	var e: M.Equipo=equipo(2,0,1)
	for g: M.Gladiador in e.gladiadores: g.estado="muerto"
	var d: Dictionary={"dia":1}
	R.renovar(e,d,"ruina")
	assert(R.contratar(e,R.disponibles(e)[0].id)!=null)
	print("OK ",casos," emergencias sin bloqueo · peor ",peor," días · 101 fatigas · seis ramas · refuerzo gratis")
	quit()
