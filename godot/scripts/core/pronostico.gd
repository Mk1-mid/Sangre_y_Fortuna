extends RefCounted

const J = preload("res://scripts/core/jornada.gd")
const M = J.M
const T = J.Tratamientos

# Clonar también las colecciones de Equipo. Los préstamos y la afinidad cambian cada día.
static func calcular(origen: J,paciente: M.Gladiador,tipo: String,zona: String="") -> Dictionary:
	var indice: int=origen.e.gladiadores.find(paciente)
	if indice<0 or paciente.estado=="muerto": return {}
	var copia: M.Equipo=M.Equipo.new(origen.e.serializar().duplicate(true))
	var datos: Dictionary=origen.d.duplicate(true)
	datos.evento_pendiente=-1
	var j: J=J.new(copia,datos,true)
	var g: M.Gladiador=copia.gladiadores[indice]
	var inicio: int=datos.get("dia",1)
	var coste: int=0
	var dieta: int=-1
	if tipo=="actual":
		if g.ocupacion!="medico": return {}
	else:
		# Las alternativas de un ingresado son informativas, sin cancelar su ingreso real.
		if g.ocupacion=="medico":
			g.ocupacion="disponible"
			g.dias_ocupado=0
			g.razon_ocupacion=null
			g.zona_medica=""
		if not g.libre(): return {}
		if tipo in ["reposo","hambre"]:
			dieta=1 if tipo=="reposo" else 0
		elif tipo=="triaje":
			if not j.auxilio.triaje(g): return {}
		else:
			if not T.PRECIOS.has(tipo): return {}
			coste=T.PRECIOS[tipo]
			if not j.tratamientos.indicado(g,tipo,zona): return {}
			copia.dinero=maxi(0,copia.dinero-coste)
			j.tratamientos.aplicar_ingreso(g,tipo,zona)
	var triaje: bool=g.razon_ocupacion=="triaje"
	var dias: int=0
	var estancia: int=0
	var baja: int=0
	var suspendido: bool=false
	while g.ocupacion=="medico" or g.salud.baja():
		if dias>=32: return {}
		if g.ocupacion=="medico":
			estancia+=1
			if triaje and not j.auxilio.emergencia(): suspendido=true
		else:
			# Tras el alta se usa la despensa y producción previstas.
			if dieta<0 and not g.libre(): return {}
		if g.salud.baja(): baja+=1
		j.avanzar(true,dieta)
		dias+=1
	return {"coste":coste,"hp":g.hp_actual,"trauma":g.salud.puntos.duplicate(),"estancia":estancia,
		"baja":baja,"alta":inicio+estancia,"fin_baja":inicio+baja,"vuelta":inicio+dias,
		"suspendido":suspendido,"herido":g.hp_actual<g.hp*0.75}
