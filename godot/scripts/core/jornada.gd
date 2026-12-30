extends RefCounted

const Patricios = preload("res://scripts/core/patricios.gd")
const Contratos = preload("res://scripts/core/contratos.gd")
var contratos: Contratos
const Politica = preload("res://scripts/core/politica.gd")
var politica: Politica
const Formacion = preload("res://scripts/core/formacion.gd")
var formacion: Formacion
var resumen: String = ""

const M = preload("res://scripts/core/models.gd")
const COSTOS: Array = [2500,1200,2200,3500,5000]
const HERRERO: Array = [0,600,1200,2500,4000]
const INGRESOS: Array = [0,50,75,100,125,150]
const RACIONES_PACK: int = 10
const PRECIO_PACK: int = 30
const OPCIONES: Array = [
	["Seguir el rumor  −10 honra","Ignorar  +2 honra"],
	["Hierro ×2   80 oro","Mineral raro","Marcharse"],
	["Prestar 500   ·   recibir 650 en 3 días","Rechazar  −3 honra"],
	["Recibir donación"],["Apostar 200   −6 honra","Pasar"],
	["Participar  −8 honra","Pasar","Organizar  −12 honra"],
	["Aceptar desafío","Rechazar"],["Ver actividad"],["Ver reunión"],
	["Atender epidemia"],["Recibir patrocinio"],["Donar 600   +20 honra","Pasar"]
]
var e: M.Equipo
var d: Dictionary
var nobles: Array
const Enfermeria = preload("res://scripts/core/enfermeria.gd")
const Auxilio = preload("res://scripts/core/auxilio.gd")
const Tratamientos = preload("res://scripts/core/tratamientos.gd")
var tratamientos: Tratamientos
var hospital: Enfermeria
var auxilio: Auxilio

func _init(equipo: M.Equipo, datos: Dictionary, prevision: bool=false) -> void:
	e = equipo
	d = datos
	if not d.has("patricios"): d.patricios = {}
	var niveles: int = 0
	for g: M.Gladiador in e.gladiadores:
		niveles += g.nivel
	nobles = d.patricios.get("patricios",[]) if prevision else Patricios.completar(d.patricios,maxi(1,niveles/maxi(1,e.gladiadores.size())))
	contratos = Contratos.new(e,d,nobles)
	politica = Politica.new(e,d,nobles)
	formacion = Formacion.new(e,d)
	hospital=Enfermeria.new(e,d)
	auxilio=Auxilio.new(hospital,nobles)
	tratamientos=Tratamientos.new(hospital)
	politica.tratamientos=tratamientos
	politica.personal=formacion.personal
	if not prevision:
		for paciente: M.Gladiador in e.gladiadores: tratamientos.migrar(paciente)

func nivel(k: String) -> int:
	if k == "herrero":
		return d.get("facilities",{}).get("herrero_nivel",1)
	return e.instalaciones.get(k,{}).get("nivel",0) if e.instalaciones is Dictionary else 0

func costo(k: String) -> int:
	var n: int = nivel(k)
	if n >= 5:
		return 0
	return HERRERO[n] if k == "herrero" else COSTOS[n]

func mejorar(k: String) -> bool:
	if k not in ["herrero","cantera","granja","aserradero"] or not costo(k) or costo(k) > e.dinero:
		return false
	if k != "herrero" and nivel("herrero") < 2:
		return false
	e.dinero -= costo(k)
	if k == "herrero":
		if not d.has("facilities"):
			d.facilities = {"medico_nivel":1,"medico_curacion_rapida_usado":false}
		d.facilities.herrero_nivel = nivel(k)+1
	else:
		if not e.instalaciones is Dictionary:
			e.instalaciones = {}
		e.instalaciones[k] = {"nivel":nivel(k)+1,"comprada":true,"tipo":k}
	return true

func curar(g: M.Gladiador) -> bool:
	return tratamientos.ingresar(g,"curacion")

func aptos() -> Array:
	return e.gladiadores.filter(func(g: M.Gladiador) -> bool: return g.apto())

const MATERIALES: Dictionary = {
	"cantera":["Mineral de Hierro","Mineral Raro","Mithril"],
	"granja":["Cuero","Cuero Endurecido","Piel de Bestia"],
	"aserradero":["Madera de Roble","Madera de Ébano","Madera Ancestral"]
}

func asignar(k: String, g: M.Gladiador, dias: int) -> bool:
	if k not in MATERIALES or not nivel(k) or dias not in [1,3,5] or g not in aptos() or d.get("evento_pendiente",-1) >= 0:
		return false
	g.ocupacion = "ocupado"
	g.razon_ocupacion = k
	g.dias_ocupado = dias
	e.trabajadores_activos.append({"gladiador":e.gladiadores.find(g),"instalacion_tipo":k,"dias_totales":dias,"dias_restantes":dias})
	return true

func trabajos() -> void:
	for t: Dictionary in e.trabajadores_activos.duplicate():
		if not (t.gladiador is float or t.gladiador is int) or t.gladiador < 0 or t.gladiador >= e.gladiadores.size():
			continue
		t.dias_restantes -= 1
		if t.dias_restantes > 0: continue
		e.trabajadores_activos.erase(t)
		var g: M.Gladiador = e.gladiadores[int(t.gladiador)]
		var k: String = t.instalacion_tipo
		var dias: int = t.dias_totales
		var turno: int = [1,3,5].find(dias)
		var base: Array = [[75,20,5],[70,25,5],[65,28,7],[62,30,8],[60,32,8]][nivel(k)-1]
		var mitica: float = base[2]*[1.0,1.2,1.8][turno]
		var total: float = base[0]+base[1]*[1.0,1.5,2.5][turno]+mitica
		var comun: float = maxf(60,100.0*base[0]/total)
		mitica = minf(8,100.0*mitica/total)
		for i: int in turno+1:
			var azar: float = randf()*100
			material(MATERIALES[k][0 if azar < comun else 1 if azar < 100-mitica else 2],1)
		g.ganar_xp(50*dias)
		match k:
			"cantera": g.fuerza += dias
			"granja": g.agilidad += dias
			"aserradero":
				g.hp += dias
				g.hp_actual += dias
		g.calcular_stats_finales()
		if randf() < [0.05,0.12,0.20][turno]: herir(g,0.15)

func candidatos() -> Array:
	var ids: Array = [1]
	if not e.rumor_ofrecido: ids.append(0)
	if e.honra >= 50 and nobles.size(): ids.append(2)
	var total: int = 0
	for g: M.Gladiador in e.gladiadores:
		total += g.combates_ganados
	if total >= 3: ids.append(3)
	if e.habilitado_clandestino and e.honra < 40: ids.append_array([4,5])
	if nobles.any(func(a: Dictionary) -> bool: return a.afinidad <= -50): ids.append(6)
	if aptos().size(): ids.append(7)
	if nobles.size() >= 2: ids.append(8)
	if not expuestos().is_empty(): ids.append(9)
	if e.honra >= 70: ids.append(10)
	if e.honra < 25: ids.append(11)
	ids.append_array(politica.candidatos(d.get("dia",1)))
	ids.append_array(formacion.candidatos())
	return ids

func expuestos() -> Array:
	return e.gladiadores.filter(func(g: M.Gladiador) -> bool: return g.estado!="muerto" and g.ocupacion!="mision" and g.en_estudio.is_empty())

func ingreso(k: String) -> int:
	return politica.ajustar_produccion(k,INGRESOS[nivel(k)])

func produccion() -> int:
	var n: int = nivel("granja")
	if n <= 0: return 0
	var total: int = politica.ajustar_produccion("granja",2*n)
	for g: M.Gladiador in e.gladiadores:
		if g.estado != "muerto" and g.razon_ocupacion == "granja" and g.dias_ocupado > 0:
			total += 2
	return total

func comensales(solo_hambrientos: bool = false) -> Array[M.Gladiador]:
	var prioridad: Array[M.Gladiador] = []
	var resto: Array[M.Gladiador] = []
	for g: M.Gladiador in e.gladiadores:
		if g.estado == "muerto" or g.ocupacion=="mision": continue
		if g.hambriento: prioridad.append(g)
		elif not solo_hambrientos: resto.append(g)
	prioridad.append_array(resto)
	return prioridad

func repartir(lista: Array[M.Gladiador]) -> int:
	var consumo: int = mini(e.raciones,lista.size())
	for i: int in lista.size():
		lista[i].hambriento = i >= consumo
	e.raciones -= consumo
	return consumo

func comprar_raciones() -> bool:
	if e.dinero < PRECIO_PACK or d.get("fin_arena",false): return false
	e.dinero -= PRECIO_PACK
	e.raciones += RACIONES_PACK
	repartir(comensales(true))
	return true

# En una copia de pronóstico se omiten las tiradas de trabajo, política y eventos.
func avanzar(prevision: bool=false, dieta: int=-1) -> int:
	resumen = ""
	if d.get("evento_pendiente",-1) >= 0:
		return 0
	d.dia = int(d.get("dia",1))+1
	var autorizado: bool=auxilio.emergencia()
	var anterior: int = e.dinero
	for k: String in ["cantera","granja","aserradero"]:
		e.ingresar(ingreso(k))
	var notas: PackedStringArray = ["Día %d   ·   +%d oro de instalaciones" % [d.dia,e.dinero-anterior]]
	# Contar también el último turno de trabajo antes de liberar las plazas.
	var cosecha: int = produccion()
	politica.cerrar_turno(notas)
	e.raciones += cosecha
	var vivos: Array[M.Gladiador] = comensales()
	var consumo: int = repartir(vivos)
	if prevision and dieta>=0:
		for comensal: M.Gladiador in vivos: comensal.hambriento=dieta==0
	for g: M.Gladiador in vivos:
		var baja: bool = g.salud.baja()
		if g.razon_ocupacion=="triaje":
			auxilio.atender(g,autorizado,notas)
		elif g.ocupacion=="medico" and not g.combatio_hoy:
			tratamientos.recuperar(g.salud,str(g.razon_ocupacion),g.zona_medica)
		else:
			g.salud.recuperar(g.combatio_hoy,g.ocupacion,g.razon_ocupacion,g.hambriento,hospital.nivel())
		if not prevision:
			if g.ocupacion=="medico": g.salud.expediente.profesional(d.dia,tratamientos.medico())
			g.salud.expediente.jornada(d.dia,baja,g.salud.baja(),g.combatio_hoy)
		if baja and not g.salud.baja(): notas.append(g.nombre+" · Fin de baja médica")
		elif baja and g.combatio_hoy: notas.append(g.nombre+" · Baja médica")
		if not g.combatio_hoy and g.razon_ocupacion!="triaje" and g.hp_actual>0 and g.hp_actual<g.hp:
			var tasa: float = 0.08 if g.ocupacion=="medico" else 0.04
			g.hp_actual=mini(g.hp,g.hp_actual+maxi(1,roundi(g.hp*tasa)))
			g.estado="sano" if g.hp_actual>=g.hp*0.75 else "herido" if g.hp_actual>=g.hp*0.25 or g.estado!="critico" else "critico"
		g.cerrar_actividad()
	notas.append("Raciones +%d / −%d · Quedan %d" % [cosecha,consumo,e.raciones])
	if consumo < vivos.size():
		notas.append("%d con hambre (−10 %% resistencia máxima). Compra raciones en Mercado." % (vivos.size()-consumo))
	for prestamo: Dictionary in e.prestamos_pendientes.duplicate():
		prestamo.dias_restantes -= 1
		if prestamo.dias_restantes <= 0:
			e.ingresar(prestamo.devuelve,prestamo.get("monto",500))
			notas.append("Préstamo devuelto (+%d oro)" % prestamo.devuelve)
			e.prestamos_pendientes.erase(prestamo)
	for g: M.Gladiador in e.gladiadores:
		if g.dias_ocupado > 0:
			g.dias_ocupado -= 1
			if g.dias_ocupado == 0:
				if g.ocupacion == "mision": notas.append(politica.regresar(g))
				elif not g.en_estudio.is_empty(): notas.append(Formacion.completar(g,d.dia))
				elif g.ocupacion=="medico":
					if not prevision:
						var motivo: String="suspendido" if g.razon_ocupacion=="triaje" and not autorizado else "alta"
						g.salud.expediente.cerrar(d.dia,motivo,g.salud.puntos,g.salud.baja())
					if g.razon_ocupacion not in ["triaje","camilla"]: notas.append(formacion.personal.alta(g))
				else: notas.append("%s terminó su actividad (%s)" % [g.nombre,g.razon_ocupacion if g.razon_ocupacion else "ocupación"])
				g.ocupacion = "disponible"
				g.razon_ocupacion = null
	if not prevision: trabajos()
	auxilio.cerrar(notas)
	for puesto: String in formacion.personal.activos:
		if formacion.personal.afinidad(puesto,5):
			notas.append(formacion.personal.activos[puesto].nombre+" ahora es leal")
	for g: M.Gladiador in vivos:
		if g.estado != "muerto" and g.condicion_inicial != g.condicion():
			notas.append(g.nombre+" → "+g.condicion())
		g.condicion_inicial = ""
	if prevision: return e.dinero-anterior
	preload("res://scripts/core/retiro.gd").avanzar(e,d,notas)
	var aviso: String = contratos.cerrar(d.dia,d.get("puntos_liga",0))
	if aviso: notas.append(aviso)
	var noticia: String = Patricios.simular(d.patricios)
	if noticia != "": notas.append(noticia)
	if e.penitencia_fama_dias == 1: notas.append("Fin de la penitencia")
	e.penitencia_fama_dias = maxi(0,e.penitencia_fama_dias-1)
	if d.has("facilities"): d.facilities.medico_curacion_rapida_usado = false
	if randf() <= 0.35:
		d.evento_pendiente = candidatos().pick_random()
		notas.append("Nuevo evento · "+preload("res://scripts/core/catalogo.gd").EV[d.evento_pendiente])
	resumen = "   ·   ".join(notas)
	return e.dinero-anterior

func material(k: String, n: int) -> void:
	e.materiales[k] = int(e.materiales.get(k,0))+n

func herir(g: M.Gladiador, porcentaje: float) -> void:
	if g.estado == "muerto": return
	g.hp_actual = maxi(0,g.hp_actual-int(g.hp*porcentaje))
	g.estado = "muerto" if not g.hp_actual else "critico" if g.hp_actual < g.hp*0.25 else "herido" if g.hp_actual < g.hp*0.75 else "sano"
	if g.estado == "muerto":
		g.carrera.caida=d.get("dia",1)
		g.carrera.fuera_arena=true
		g.salud.expediente.cerrar(d.get("dia",1),"fallecido",g.salud.puntos,false)
		preload("res://scripts/core/equipamiento.gd").recuperar_reliquias(d,g)
		e.lamentar_baja()

func resolver(op: int, elegidos: Array = [], instalacion: String = "") -> String:
	var id: int = d.get("evento_pendiente",-1)
	if Formacion.OPCIONES.has(id):
		var decision: String = formacion.resolver(id,op)
		if decision: d.evento_pendiente = -1
		return decision
	if id >= Politica.SABOTAJE:
		var respuesta: String = politica.resolver(id,d.get("dia",1),op,elegidos,instalacion)
		if respuesta: d.evento_pendiente = -1
		return respuesta
	if id not in candidatos() or op < 0 or op >= OPCIONES[id].size():
		return ""
	var antes: int = e.dinero
	var nota: String = "Evento resuelto"
	var libres: Array = aptos()
	var comunes: Array = ["Mineral de Hierro","Cuero","Madera de Roble"]
	match id:
		0:
			e.rumor_ofrecido = true
			if op == 0: e.habilitado_clandestino = true
			e.modificar_honra(-10 if op == 0 else 2)
		1:
			if op < 2:
				var precio: int = 80 if op == 0 else int(250*e.modificador_mercado())
				if e.dinero < precio: return ""
				e.dinero -= precio
				nota = "Mineral de Hierro" if op == 0 else "Mineral Raro"
				material(nota,2-op)
		2:
			var aliados: Array = nobles.filter(func(a: Dictionary) -> bool: return a.afinidad >= 20)
			var aliado: Dictionary = aliados.pick_random() if aliados.size() else {}
			if op == 0:
				if e.dinero < 500: return ""
				e.dinero -= 500
				e.prestamos_pendientes.append({"patricio":aliado.get("nombre","un patricio"),"monto":500,"devuelve":650,"dias_restantes":3})
			if aliado: aliado.afinidad = clampi(aliado.afinidad+(10 if op == 0 else -5),-100,100)
			e.modificar_honra(1 if op == 0 else -3)
		3:
			e.ingresar(randi_range(100,400))
			nota = comunes.pick_random()
			material(nota,1)
		4:
			if op == 0:
				if e.dinero < 200: return ""
				e.modificar_honra(-6)
				e.racha_victorias_limpias = 0
				e.ingresar(200 if randf() < 0.5 else -200)
		5,6:
			nota = desafio(id,op,libres)
			if nota.is_empty(): return ""
		7:
			libres.sort_custom(func(a: M.Gladiador,b: M.Gladiador) -> bool: return a.xp+a.nivel*50 > b.xp+b.nivel*50)
			var g: M.Gladiador = libres[0]
			nota = g.nombre
			match randi_range(0,2):
				0:
					if randf() < 0.5: e.ingresar(randi_range(50,150))
					else: nota += " visitó el mercado"
				1:
					var xp: int = randi_range(30,80)
					g.ganar_xp(xp)
					nota += " +%d XP" % xp
				2:
					material(comunes.pick_random(),randi_range(1,2))
					g.ganar_xp(20)
					nota += " +20 XP y material"
		8:
			var invitados: Array = nobles.duplicate()
			invitados.shuffle()
			invitados[0].afinidad = clampi(invitados[0].afinidad+randi_range(-10,15),-100,100)
			if randf() < 0.4: invitados[1].afinidad = maxi(-100,invitados[1].afinidad-5)
			nota = invitados[0].nombre+" · afinidad %d" % invitados[0].afinidad
		9:
			var g: M.Gladiador = expuestos().pick_random()
			herir(g,0.1)
			g.salud.expediente.cerrar(d.get("dia",1),"interrumpido",g.salud.puntos,g.salud.baja())
			g.ocupacion = "ocupado"
			g.dias_ocupado = 1
			g.razon_ocupacion = "enfermedad"
			nota = g.nombre+" enfermo 1 día"
		10: e.ingresar(randi_range(150,400)+e.fama*10)
		11:
			if op == 0:
				if e.dinero < 600: return ""
				e.dinero -= 600
				e.modificar_honra(20)
				e.penitencia_fama_dias = 1
	d.evento_pendiente = -1
	return nota+"   ·   %+d oro" % (e.dinero-antes)

func desafio(id: int, op: int, libres: Array) -> String:
	var rivales: Array = nobles.filter(func(a: Dictionary) -> bool: return a.afinidad <= (30 if id == 5 else -50))
	var rival: Dictionary = rivales.pick_random() if rivales.size() else {}
	if op == 1:
		if id == 6:
			rival.afinidad += 5
			e.fama = maxi(0,e.fama-3)
		return "Rechazado"
	if op == 2:
		if e.honra >= 30: return ""
		e.modificar_honra(-12)
		e.racha_victorias_limpias = 0
		e.ingresar(400)
		return "Torneo organizado"
	if libres.is_empty(): return ""
	libres.sort_custom(func(a: M.Gladiador,b: M.Gladiador) -> bool: return a.nivel+a.combates_ganados > b.nivel+b.combates_ganados)
	var g: M.Gladiador = libres[0]
	var poder: float = g.nivel+g.combates_ganados+g.attack+(g.weapon.attack if g.weapon else 0)
	var enemigo: float = 0 if id == 5 else 5
	for otro: Dictionary in rival.get("gladiadores",[]):
		enemigo = maxf(enemigo,otro.nivel+otro.combates_ganados+otro.attack+(otro.weapon.attack if otro.get("weapon") else 0))
	if id == 5:
		e.modificar_honra(-8)
		e.racha_victorias_limpias = 0
	var victoria: bool = randf() < poder/maxf(1,poder+enemigo)
	g.registrar_pelea(victoria,false)
	if victoria:
		g.combates_ganados += 1
		e.fama += 2 if id == 5 else 5
		if id == 5: e.ingresar(randi_range(300,600))
		else:
			rival.afinidad += int(-rival.afinidad*0.7)
			e.racha_victorias_limpias += 1
			e.modificar_honra(2 if e.racha_victorias_limpias >= 5 else 1)
		return "Victoria de "+g.nombre
	herir(g,0.5 if id == 5 else 0.6)
	if id == 6:
		rival.afinidad = maxi(-100,rival.afinidad+int(rival.afinidad*0.2))
		e.fama = maxi(0,e.fama-5)
	return "Derrota de "+g.nombre

