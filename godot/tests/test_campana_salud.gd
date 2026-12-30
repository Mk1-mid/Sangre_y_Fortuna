extends SceneTree

const Motor = preload("res://scripts/combat/combat_manager.gd")
const M = preload("res://scripts/core/models.gd")
const E = preload("res://scripts/core/equipamiento.gd")
const R = preload("res://scripts/core/reclutamiento.gd")
const PLANES: Array[String] = ["Base","Reserva","Armadura","Medico4","Ambos","Prudente"]
var rescate: bool = "--triaje" in OS.get_cmdline_user_args()
var dias: int = 100 if "--serie" in OS.get_cmdline_user_args() else 3
var replicas: int = 6 if dias==100 else 1

func _initialize() -> void:
	probar.call_deferred()

func iniciar(plan: String,serie: int) -> Dictionary:
	seed(37000+serie)
	var s: Variant = load("res://tests/ludus_simulado.gd").new()
	var e: M.Equipo = M.Equipo.new({"dinero":600})
	for par: Array in [["Ferox","Murmillo"],["Velox","Retiarius"]]:
		e.gladiadores.append(M.Gladiador.new({"nombre":par[0],"tipo":par[1]}))
	s.perfil="serie"+str(serie)
	s.asignar(e,{"dia":1,"facilities":{"medico_nivel":4 if plan in ["Medico4","Ambos"] else 1}})
	if plan=="Reserva":
		R.renovar(e,s.datos,s.perfil)
		assert(R.contratar(e,R.disponibles(e)[0].id)!=null)
	if plan in ["Armadura","Ambos"]:
		for g: M.Gladiador in e.gladiadores:
			for id: String in ["14","69","69","81","81"]:
				assert(s.comerciar(E.C.ITEMS[int(id)-1],false))
				E.aplicar(s.datos,g,id,false,(id=="69" and g.brazo_der!=null) or (id=="81" and g.pierna_der!=null))
			assert(g.armor and g.brazo_der and g.brazo_izq and g.pierna_der and g.pierna_izq)
	return {"s":s,"plan":plan,"serie":serie,"sin_cama":0,"triajes":0,"inversion":600-e.dinero,"bajas":[0,0,0],"tratamiento":0,
		"muertos":0,"muertes_trauma":0,"vivos_dias":0,"dias_ingreso":0,"sin_plantilla":0,
		"oro":0,"minimo":e.dinero,"combates":0,"victorias":0,"hambre":0,"sin_fondos":0,"racha":0,"peor":0,"paron":0,"max_paron":0}

func preparar(c: Dictionary,dia: int) -> Motor:
	var s: Variant = c.s
	var e: M.Equipo = s.equipo
	assert(s.datos.dia==dia)
	# Aislar ingresos de Arena, comida y curaciones de eventos opcionales.
	s.datos.evento_pendiente=-1
	var prudente: bool = c.plan=="Prudente"
	if not prudente and e.raciones<s.jornada.comensales().size(): s.jornada.comprar_raciones()
	var falta: bool = false
	var lleno: bool = false
	var elegido: int = -1
	var mejor: float = -1
	for i: int in e.gladiadores.size():
		var g: M.Gladiador = e.gladiadores[i]
		if g.estado=="muerto": continue
		c.vivos_dias+=1
		if g.salud.baja(): c.bajas[i]+=1
		if g.libre() and (g.salud.baja() or g.hp_actual<g.hp*(0.75 if prudente else 0.65)):
			if s.jornada.curar(g): c.tratamiento+=35
			elif rescate and s.jornada.auxilio.triaje(g): c.triajes+=1
			elif not s.jornada.hospital.admite(g): lleno=true
			else: falta=true
		if g.ocupacion=="medico": c.dias_ingreso+=1
		if prudente and g.estado in ["herido","critico"]: continue
		var prioridad: float = float(g.hp_actual)/g.hp-g.fatiga/200.0
		if g.apto() and prioridad>mejor:
			mejor=prioridad
			elegido=i
	if prudente and e.raciones<s.jornada.comensales().size(): s.jornada.comprar_raciones()
	c.minimo=mini(c.minimo,e.dinero)
	c.sin_fondos+=int(falta)
	c.sin_cama+=int(lleno)
	if elegido<0:
		if s.jornada.comensales().is_empty(): c.sin_plantilla+=1
		c.paron+=1
		c.max_paron=maxi(c.max_paron,c.paron)
		return null
	c.paron=0
	c.combates+=1
	var semilla: int = 370000+c.serie*1000+dia
	seed(semilla)
	s.duelo=s.Duelo.new(e.gladiadores[elegido],elegido,0)
	s.duelo.anatomia.azar.seed=semilla
	var m: Motor = Motor.new()
	root.add_child(m)
	m.iniciar(s.duelo,Rect2(60+c.serie*1700,200+PLANES.find(c.plan)*1000,1160,400))
	return m

func cerrar(c: Dictionary,dia: int) -> void:
	var s: Variant = c.s
	seed(730000+c.serie*1000+dia)
	if s.duelo:
		assert(s.duelo.terminado())
		if s.duelo.victoria_jugador():
			c.victorias+=1
			c.racha=0
		else:
			c.racha+=1
			c.peor=maxi(c.peor,c.racha)
		assert(s.finalizar()!="")
		if s.equipo.gladiadores[s.duelo.indice].estado=="muerto":
			c.muertos+=1
			assert(s.duelo.riesgo()>0)
			if s.duelo.causa_final=="incapacidad": c.muertes_trauma+=1
	assert(s.cerrar_dia(s.duelo!=null))
	s.duelo=null
	c.hambre+=int(not s.jornada.comensales(true).is_empty())
	c.oro=s.equipo.dinero

func probar() -> void:
	var grupos: Array[Dictionary] = []
	for plan: String in PLANES:
		if rescate and plan!="Prudente": continue
		for serie: int in replicas: grupos.append(iniciar(plan,serie))
	for dia: int in range(1,dias+1):
		var arenas: Dictionary = {}
		for c: Dictionary in grupos:
			var m: Motor = preparar(c,dia)
			if m: arenas[m]=c
		for paso: int in 7200:
			if arenas.is_empty(): break
			await physics_frame
			for m: Motor in arenas.keys():
				seed(37000000+arenas[m].serie*1000000+dia*8000+paso)
				m.avanzar(1.0/60)
				if m.duelo.terminado():
					arenas.erase(m)
					m.free()
		assert(arenas.is_empty())
		for c: Dictionary in grupos: cerrar(c,dia)
		if dia%10==0: print("Día ",dia)
	for c: Dictionary in grupos:
		assert(c.s.datos.dia==dias+1 and c.oro>=0 and c.combates<=dias and c.muertes_trauma==0)
		if rescate and dias==100:
			assert(c.muertos==0 and c.max_paron<=10 and c.triajes>0)
		c.s.free()
		c.erase("s")
		print("Campaña ",JSON.stringify(c))
	print("OK campañas ",grupos.size()," de ",dias," días")
	quit()
