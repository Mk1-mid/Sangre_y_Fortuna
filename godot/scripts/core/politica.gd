extends RefCounted

const M = preload("res://scripts/core/models.gd")
const SABOTAJE: int = 12
const ACUSACION: int = 13
const APOYO: int = 14
const FRONTERA: int = 15
const LEVA: int = 16
const HAMBRUNA: int = 17
const RUMOR: int = 18
const RECURSOS: Array[String] = ["cantera","granja","aserradero"]
const CRISIS: Dictionary = {
	FRONTERA:[120,8,2,"Una incursión amenaza los convoyes de la frontera."],
	LEVA:[150,10,3,"El Senado moviliza refuerzos para las legiones."],
	HAMBRUNA:[100,12,2,"Una provincia necesita alimentos y escoltas para el grano."]
}
var e: M.Equipo
var nobles: Array
const Tratamientos = preload("res://scripts/core/tratamientos.gd")
var tratamientos: Tratamientos
var personal: Personal
const Personal = preload("res://scripts/core/personal.gd")
var estado: Dictionary

func _init(equipo: M.Equipo, datos: Dictionary, patricios: Array) -> void:
	e = equipo
	nobles = patricios
	if not datos.has("politica"):
		datos.politica = {"reducciones":{},"favor_desde":1,"delegados":{}}
	estado = datos.politica

static func rango(afinidad: int) -> String:
	return "Hostil" if afinidad <= -25 else "Aliado" if afinidad >= 50 else "Neutral"

static func ajustar(p: Dictionary, puntos: int) -> void:
	p.afinidad = clampi(int(p.afinidad)+puntos,-100,100)

func referente(id: int, dia: int) -> Dictionary:
	var grupo: Array = []
	for p: Dictionary in nobles:
		if id in [SABOTAJE,ACUSACION] and p.afinidad > -25: continue
		if id == APOYO and p.afinidad < 50: continue
		grupo.append(p)
	return grupo[(dia-1)%grupo.size()] if grupo.size() else {}

func candidatos(dia: int) -> Array:
	var ids: Array = []
	if not referente(SABOTAJE,dia).is_empty(): ids.append_array([SABOTAJE,ACUSACION])
	if not referente(APOYO,dia).is_empty(): ids.append(APOYO)
	if dia >= 3 and nobles.size(): ids.append_array([FRONTERA,LEVA,HAMBRUNA])
	if nobles.size() >= 2: ids.append(RUMOR)
	return ids

func dias(k: String) -> int:
	return estado.reducciones.get(k,0)

func disponible(k: String) -> bool:
	return k in RECURSOS and e.instalaciones is Dictionary and e.instalaciones.get(k,{}).get("nivel",0)>0 and not dias(k)

func ajustar_produccion(k: String, base: int) -> int:
	return int(base*0.5) if dias(k) else base

func cerrar_turno(notas: PackedStringArray) -> void:
	for k: String in estado.reducciones.keys():
		estado.reducciones[k] -= 1
		if dias(k) <= 0:
			estado.reducciones.erase(k)
			notas.append(k.capitalize()+" recupera su producción")

func regresar(g: M.Gladiador) -> String:
	var clave: String = str(e.gladiadores.find(g))
	var nombre: String = estado.delegados.get(clave,"")
	estado.delegados.erase(clave)
	if g.estado == "muerto": return ""
	for p: Dictionary in nobles:
		if p.nombre == nombre: ajustar(p,5)
	g.ganar_xp(75)
	g.ajustar_condicion(0,15)
	e.modificar_honra(2)
	return g.nombre+" vuelve · +75 XP, +15 fatiga, +2 honra y +5 afinidad con "+nombre

func favor(p: Dictionary, dia: int) -> String:
	if e.honra < 80 or p not in nobles or p.afinidad < 50 or dia < estado.favor_desde: return ""
	for g: M.Gladiador in e.gladiadores:
		if g.estado == "muerto" or g.ocupacion != "medico" or g.dias_ocupado <= 0: continue
		if g.razon_ocupacion in ["triaje","camilla"]: continue
		if tratamientos:
			g.salud.expediente.profesional(dia,tratamientos.medico())
			var baja_previa: bool=g.salud.baja()
			tratamientos.recuperar(g.salud,str(g.razon_ocupacion),g.zona_medica)
			if baja_previa and not g.salud.baja() and g.salud.expediente.activo():
				g.salud.expediente.ingresos.back().fin_baja=dia
		g.dias_ocupado -= 1
		if not g.dias_ocupado:
			g.salud.expediente.cerrar(dia,"favor",g.salud.puntos,g.salud.baja())
			if personal: personal.alta(g)
			g.ocupacion = "disponible"
			g.razon_ocupacion = null
		estado.favor_desde = dia+7
		return g.nombre+" · un día menos de tratamiento"
	return ""

func opciones(id: int) -> Array:
	match id:
		SABOTAJE: return ["Proteger el almacén · 40 oro","Asumir la pérdida · hasta 5 raciones"]
		ACUSACION: return ["Silenciar la acusación · 75 oro","Afrontar el escándalo · −5 honra"]
		APOYO: return ["Banquete · +8 raciones","Respaldo del Senado · +4 honra"]
		RUMOR: return ["Difundir el rumor · −5 afinidad con él, +5 con su rival","Mantenerse al margen"]
	var c: Array = CRISIS[id]
	return [
		"Pagar %d oro · +2 honra y +4 afinidad" % c[0],
		"Enviar %d raciones · +2 honra y +4 afinidad" % c[1],
		"Elegir 1 o 2 escoltas · %d días" % c[2],
		"Ceder trabajadores · −50 %% de producción base durante %d días · +2 honra y +4 afinidad" % c[2],
		"Negarse · −5 honra y −5 afinidad con el delegado y cada aliado"
	]

func resolver(id: int, dia: int, op: int, elegidos: Array, k: String) -> String:
	if id not in candidatos(dia) or op < 0 or op >= opciones(id).size(): return ""
	var p: Dictionary = referente(id,dia)
	match id:
		SABOTAJE,ACUSACION:
			if op == 0:
				var precio: int = 40 if id == SABOTAJE else 75
				if e.dinero < precio: return ""
				e.dinero -= precio
			elif id == SABOTAJE: e.raciones = maxi(0,e.raciones-5)
			else: e.modificar_honra(-5)
		APOYO:
			if op == 0: e.raciones += 8
			else: e.modificar_honra(4)
		RUMOR:
			if op == 0:
				ajustar(p,-5)
				ajustar(nobles[dia%nobles.size()],5)
		_:
			var c: Array = CRISIS[id]
			match op:
				0:
					if e.dinero < c[0]: return ""
					e.dinero -= c[0]
				1:
					if e.raciones < c[1]: return ""
					e.raciones -= c[1]
				2:
					if elegidos.size() not in [1,2]: return ""
					var grupo: Array[M.Gladiador] = []
					for i: int in elegidos:
						if i < 0 or i >= e.gladiadores.size(): return ""
						var g: M.Gladiador = e.gladiadores[i]
						if g in grupo or not g.apto(): return ""
						grupo.append(g)
					for g: M.Gladiador in grupo:
						g.ocupacion = "mision"
						g.razon_ocupacion = "Escolta del Senado"
						g.dias_ocupado = c[2]
						estado.delegados[str(e.gladiadores.find(g))] = p.nombre
					return "Escolta enviada · %d días" % c[2]
				3:
					if not disponible(k): return ""
					estado.reducciones[k] = c[2]
				4:
					e.modificar_honra(-5)
					for noble: Dictionary in nobles:
						if noble.nombre == p.nombre or noble.afinidad >= 50: ajustar(noble,-5)
					return "Petición rechazada · −5 honra"
			e.modificar_honra(2)
			ajustar(p,4)
			return "Ayuda enviada · +2 honra y +4 afinidad"
	return opciones(id)[op]
