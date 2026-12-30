extends SceneTree

const Motor=preload("res://scripts/combat/combat_manager.gd")
const M=preload("res://scripts/core/models.gd")
const E=preload("res://scripts/core/equipamiento.gd")
const R=preload("res://scripts/core/reclutamiento.gd")
const J=preload("res://scripts/core/jornada.gd")
const PLANES: Array[String]=["N1","N2","N3","N4","N5","Crisis","Traumatólogo","Cirujano","Conmociones","Herbolario","Rehabilitador","Campaña"]
var larga: bool="--serie" in OS.get_cmdline_user_args()
var presion: bool="--presion" in OS.get_cmdline_user_args()
var dias: int=365 if larga else 4
var replicas: int=3 if larga else 1

func _initialize() -> void:
	probar.call_deferred()

func iniciar(plan: int,serie: int) -> Dictionary:
	seed(38000+serie)
	var s: Variant=load("res://tests/ludus_simulado.gd").new()
	var e: M.Equipo=M.Equipo.new({"dinero":600})
	for par: Array in [["Ferox","Murmillo"],["Velox","Retiarius"]]:
		var g: M.Gladiador=M.Gladiador.new({"nombre":par[0],"tipo":par[1]})
		e.gladiadores.append(g)
	s.perfil="economia"+str(serie)
	s.asignar(e,{"dia":1})
	if plan==5:
		e.dinero=0
		e.raciones=0
		for g: M.Gladiador in e.gladiadores:
			g.hp_actual=1
			g.estado="critico"
			g.salud=J.Tratamientos.L.Salud.new({"puntos":{"torso":85}})
	else:
		for g: M.Gladiador in e.gladiadores:
			for id: String in ["14","33"]:
				assert(s.comerciar(E.C.ITEMS[int(id)-1],false))
				E.aplicar(s.datos,g,id,false)
	if plan>=6:
		# Igualar precio, técnica y rango para aislar la rama profesional.
		var p: Variant=s.jornada.formacion.personal
		assert(p.contratar("medico",p.candidatos("medico")[1].nombre))
		p.activos.medico.rama_medica=plan-6
	return {"s":s,"plan":PLANES[plan],"id":plan,"serie":serie,"meta":plan+1 if plan<5 else 4,
		"inversion":0,"nivel":1,"llega":1 if plan==0 else 0,"combates":0,"victorias":0,"muertes":0,
		"tratamiento":0,"ingresos":0,"integrales":0,"baja":0,"lleno":0,"pico":0,"hambre":0,
		"auxilios":0,"mora":0,"triajes":0,"comunidad":0,"sin_relevo":0,"max_nivel":1,"limite":0,"bloqueos":0,"paron":0,"max_paron":0,
		"pasivo":0,"eventos":0,"misiones":0,"contratos":0,"ventas":0,"comida":0,"intereses":0,
		"oro":0,"deuda":0,"neto":0,"dias":0,"plantilla":0,"por_cobrar":0}

func evento(c: Dictionary) -> void:
	var j: J=c.s.jornada
	var id: int=j.d.get("evento_pendiente",-1)
	if id<0: return
	var antes: int=j.e.dinero
	var op: int=0
	match id:
		0,6,11,12,13,18: op=1
		1: op=2
		2: op=0 if antes>=750 else 1
		4,5: op=0 if antes>=450 and j.aptos().size()>0 else 1
		15,16,17: op=1 if j.e.raciones>=25 else 0 if antes>=400 else 4
	var nota: String=j.resolver(op)
	if nota.is_empty(): nota=j.resolver(1)
	assert(not nota.is_empty(),"Evento sin resolver %d"%id)
	c.eventos+=j.e.dinero-antes+(500 if id==2 and op==0 else 0)

func preparar(c: Dictionary,dia: int) -> Motor:
	var s: Variant=c.s
	var j: J=s.jornada
	var e: M.Equipo=j.e
	seed(381000+c.serie*1000+dia)
	evento(c)
	var agresiva: bool="--agresiva" in OS.get_cmdline_user_args()
	var antes: int=e.dinero
	for id: String in s.progreso.metas: s.progreso.cobrar(id)
	c.misiones+=e.dinero-antes
	if j.auxilio.emergencia() and not j.auxilio.deuda() and j.auxilio.pedir(): c.auxilios+=1
	if e.raciones<j.comensales().size() and j.comprar_raciones(): c.comida+=30
	if j.auxilio.emergencia() and j.auxilio.trabajo(): c.comunidad+=1
	var lleno: bool=false
	for g: M.Gladiador in e.gladiadores:
		if g.salud.baja() and g.estado!="muerto": c.baja+=1
		if not g.libre() or (not g.salud.baja() and g.hp_actual>=g.hp*(0.35 if agresiva else 0.75)): continue
		if j.hospital.ocupadas()>=j.hospital.nivel():
			lleno=true
			continue
		var tipo: String="curacion"
		var zona: String=""
		if g.salud.baja() and j.hospital.nivel()>=3 and e.dinero>=200:
			tipo="cirugia"
			zona=g.salud.bajas.keys()[0]
		elif not g.salud.baja() and g.hp_actual>=g.hp*0.5: tipo="campana"
		elif j.hospital.nivel()>=4 and g.hp_actual<g.hp*0.2 and e.dinero>=250: tipo="integral"
		antes=e.dinero
		if j.tratamientos.ingresar(g,tipo,zona):
			c.tratamiento+=antes-e.dinero
			c.ingresos+=1
			if tipo=="integral": c.integrales+=1
		elif j.auxilio.triaje(g): c.triajes+=1
	c.lleno+=int(lleno)
	c.pico=maxi(c.pico,j.hospital.ocupadas())
	if j.nivel("herrero")==1 and e.dinero>=800: j.mejorar("herrero")
	if j.nivel("herrero")>=2:
		for k: String in ["granja","cantera","aserradero"]:
			if j.nivel(k)==0 and e.dinero>=j.costo(k)+200: j.mejorar(k)
	if j.hospital.nivel()<c.meta and e.dinero>=j.hospital.precio()+200:
		c.inversion+=j.hospital.precio()
		assert(j.hospital.mejorar())
		c.nivel=j.hospital.nivel()
		if c.nivel==c.meta: c.llega=dia
	if e.espacios_totales<c.get("tope",4 if presion else 10) and e.dinero>=R.costo_litera(e)+500: assert(s.ampliar_barracas())
	if R.plazas(e)>0 and (e.dinero>=600 or j.comensales().is_empty()):
		R.renovar(e,j.d,s.perfil)
		for oferta: Dictionary in R.disponibles(e):
			if oferta.auxilio and not j.comensales().is_empty(): continue
			if s.reclutar(oferta.id)>=0: break
	# Renovar el peto de los fundadores al acumular margen y vender la pieza sustituida.
	if j.nivel("herrero")>=2 and e.dinero>=2500:
		for i: int in mini(2,e.gladiadores.size()):
			var original: M.Gladiador=e.gladiadores[i]
			if original.libre() and original.armor and E.id_de(original.armor.nombre)=="14" and s.comerciar(E.C.ITEMS[16],false):
				E.aplicar(j.d,original,"17")
				antes=e.dinero
				assert(s.comerciar(E.C.ITEMS[13],true))
				c.ventas+=e.dinero-antes
	var jornada_arena: bool=(agresiva and "--semanal" not in OS.get_cmdline_user_args()) or presion or ((dia-1)%7)<3
	var disponibles: int=0
	var elegido: int=-1
	var mejor: float=-INF
	for i: int in e.gladiadores.size():
		var g: M.Gladiador=e.gladiadores[i]
		if not g.apto() or g.hp_actual<g.hp*(0.35 if agresiva else 0.75): continue
		disponibles+=1
		var nota: float=float(g.hp_actual)/g.hp-g.fatiga/150.0-g.combates_totales*0.03
		if c.get("estrella",false) and i==0: nota+=100
		if nota>mejor:
			mejor=nota
			elegido=i
	if disponibles==0:
		c.paron+=1
		c.max_paron=maxi(c.paron,c.max_paron)
		if c.paron==15: c.bloqueos+=1
		return null
	c.paron=0
	if not jornada_arena: return null
	if elegido<0:
		c.sin_relevo+=1
		return null
	if j.contratos.estado.activo.is_empty():
		for oferta: Dictionary in j.contratos.estado.ofertas:
			if oferta.tipo in ["victoria","limpio","impacto"]:
				assert(s.aceptar_contrato(oferta.id))
				break
	c.combates+=1
	var semilla: int=380000+c.serie*1000+dia
	seed(semilla)
	var final_roma: bool=c.get("roma",false) and s.Campana.disponible(s.datos)
	s.duelo=s.Duelo.new(e.gladiadores[elegido],elegido,3 if final_roma else (1 if agresiva else 0),-1,2 if agresiva else -1,dia)
	s.duelo.anatomia.azar.seed=semilla
	var m: Motor=Motor.new()
	root.add_child(m)
	m.iniciar(s.duelo,Rect2(60+c.serie*1700,200+c.id*1000,1160,400))
	return m

func cerrar(c: Dictionary,dia: int) -> void:
	var s: Variant=c.s
	var j: J=s.jornada
	seed(780000+c.serie*1000+dia)
	if s.duelo:
		var victoria: bool=s.duelo.victoria_jugador()
		c.victorias+=int(victoria)
		var antes: int=j.e.dinero
		assert(s.finalizar()!="")
		if c.get("roma",false):
			var oro: int=j.e.dinero
			assert(s.finalizar()=="" and j.e.dinero==oro)
		c.contratos+=j.e.dinero-antes-100*int(victoria)
	for k: String in ["granja","cantera","aserradero"]: c.pasivo+=j.ingreso(k)
	for p: Dictionary in j.e.prestamos_pendientes:
		if p.dias_restantes==1: c.intereses+=p.devuelve-p.monto
	seed(880000+c.serie*1000+dia)
	assert(s.cerrar_dia(s.duelo!=null))
	s.duelo=null
	j=s.jornada
	c.hambre+=int(not j.comensales(true).is_empty())
	c.oro=j.e.dinero
	c.deuda=j.auxilio.deuda()
	c.por_cobrar=0
	for p: Dictionary in j.e.prestamos_pendientes: c.por_cobrar+=p.monto
	c.neto=c.oro+c.por_cobrar-c.deuda
	c.mora+=int(c.deuda>0 and j.d.dia>=j.auxilio.registro.vence)
	c.dias=dia
	c.plantilla=j.comensales().size()
	for g: M.Gladiador in j.e.gladiadores: c.max_nivel=maxi(c.max_nivel,g.nivel)
	c.muertes=j.e.gladiadores.size()-c.plantilla
	assert(c.oro>=0 and j.d.dia==dia+1)

func probar() -> void:
	var grupos: Array[Dictionary]=[]
	for plan: int in PLANES.size():
		for serie: int in replicas:
			if larga and OS.has_environment("SPF_SERIE") and serie!=int(OS.get_environment("SPF_SERIE")): continue
			grupos.append(iniciar(plan,serie))
	for dia: int in range(1,dias+1):
		var arenas: Dictionary={}
		for c: Dictionary in grupos:
			var m: Motor=preparar(c,dia)
			if m: arenas[m]=c
		for paso: int in 7200:
			if arenas.is_empty(): break
			await physics_frame
			for m: Motor in arenas.keys():
				seed(38000000+arenas[m].serie*1000000+dia*8000+paso)
				m.avanzar(1.0/60)
				if m.duelo.terminado():
					arenas.erase(m)
					m.free()
		for m: Motor in arenas.keys():
			var caso: Dictionary=arenas[m]
			print("LIMITE ",caso.plan," ",caso.serie," día ",dia," ",m.duelo.actores," ",m.duelo.vida)
			caso.limite+=1
			caso.combates-=1
			caso.s.duelo=null
			m.free()
		arenas.clear()
		for c: Dictionary in grupos:
			cerrar(c,dia)
			if dia==100 or dia==dias:
				var fila: Dictionary=c.duplicate()
				fila.erase("s")
				print("RESULT ",JSON.stringify(fila))
		if dia%10==0: print("Día ",dia)
	for c: Dictionary in grupos:
		assert(c.bloqueos==0 and c.limite==0 and c.dias==dias)
		assert(c.neto==c.oro+c.por_cobrar-c.deuda)
		c.s.free()
	print("OK economía ",grupos.size()," campañas de ",dias," días")
	quit()
