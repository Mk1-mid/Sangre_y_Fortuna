extends RefCounted

const M = preload("res://scripts/core/models.gd")
const Personal = preload("res://scripts/core/personal.gd")
var personal: Personal
const H = preload("res://scripts/combat/habilidades.gd")
const COSTE: int = 150
const ORO: Array[int] = [80,120,240,420]
const DIAS: Array[int] = [2,3,5,8]
const RAMAS: Array[String] = ["Ofensiva","Defensiva","Situacional"]
const RAICES: Dictionary = {
	"Murmillo":{"fuerza":1,"resistencia":1},
	"Retiarius":{"agilidad":1,"tecnica":1},
	"Hoplomachus":{"resistencia":2},
	"Thraex":{"fuerza":1,"tecnica":1},
	"Secutor":{"resistencia":1,"tecnica":1}
}
const PRINCIPAL: Array[String] = ["fuerza","resistencia","agilidad"]
const VETERANO: int = 19
const DEUDA: int = 20
const OPCIONES: Dictionary = {
	VETERANO:["Contratar al veterano · 350 oro · −1 día por curso","Dejar pasar la oferta"],
	DEUDA:["Pagar 200 oro · −20 % en cursos","Chantajear · −1 día por curso · −15 moral al equipo y −5 honra","No intervenir"]
}
var e: M.Equipo
var datos: Dictionary
var estado: Dictionary

func _init(equipo: M.Equipo, partida: Dictionary) -> void:
	e = equipo
	datos = partida
	if not datos.has("doctore"):
		datos.doctore = {"contratado":false,"veterano":false,"deuda":""}
	estado = datos.doctore
	personal = Personal.new(e,datos)

func nivel() -> int:
	return clampi(e.literas-1,1,4)

func plazas() -> int:
	return nivel()-1

func ocupadas() -> int:
	var total: int = 0
	for g: M.Gladiador in e.gladiadores:
		if g.estado != "muerto" and not g.en_estudio.is_empty(): total += 1
	return total

func contratar() -> bool:
	if estado.contratado or plazas()==0 or e.dinero<COSTE or datos.get("fin_arena",false): return false
	e.dinero -= COSTE
	estado.contratado = true
	return true

static func tier(i: int) -> int:
	return 0 if i==0 else [1,2,3,2,3][(i-1)%5]

static func etiqueta(i: int) -> String:
	return "Insignia" if i==0 else ["T1","T2A","T3A","T2B","T3B"][(i-1)%5]

static func anterior(i: int) -> int:
	if tier(i)==1: return 0
	if tier(i)==2: return i-(i-1)%5
	return i-1

static func requisitos(tipo: String,i: int) -> Dictionary:
	if i==0: return RAICES[tipo]
	var t: int = tier(i)
	return {PRINCIPAL[(i-1)/5]:t+1,"tecnica":t}

func precio(i: int) -> int:
	var base: int = int(ORO[tier(i)]*(0.8 if estado.deuda=="pagada" else 1.0))
	var c: Dictionary = personal.activos.get("doctore",{})
	if i>0 and c.get("especialidad","")==RAMAS[(i-1)/5]:
		return base*(100-Personal.valor(c))/100
	return base

func dias(i: int,tipo: String = "") -> int:
	var c: Dictionary = personal.activos.get("doctore",{})
	var extra: int = Personal.valor(c) if c.get("especialidad","")==tipo else 0
	return maxi(1,DIAS[tier(i)]-int(estado.veterano)-int(estado.deuda=="chantaje")-extra)

func bloqueo(g: M.Gladiador,i: int) -> String:
	var nodos: Array = H.arbol(g.tipo)
	if g not in e.gladiadores or i<0 or i>=nodos.size(): return "Nodo inválido"
	if nodos[i][0] in g.aprendidas: return "Aprendida"
	if g.en_estudio==nodos[i][0]: return "En curso · %d d" % g.dias_ocupado
	if nivel()<2: return "Barracas Nv. 2"
	if not estado.contratado: return "Falta Doctore"
	if nodos[0][0] not in g.aprendidas and i>0: return "Falta insignia"
	if tier(i)>1 and nodos[anterior(i)][0] not in g.aprendidas: return "Falta "+etiqueta(anterior(i))
	if g.salud.baja(): return "Baja médica"
	if not g.libre(): return "No disponible"
	if datos.get("evento_pendiente",-1)>=0 or datos.get("fin_arena",false): return "Jornada pendiente"
	if ocupadas()>=plazas(): return "Sin cupos"
	var req: Dictionary = requisitos(g.tipo,i)
	for k: String in req:
		if g.arbol_talentos.get(k,0)<req[k]: return "Faltan talentos"
	if e.dinero<precio(i): return "Falta oro"
	return ""

func iniciar(g: M.Gladiador,i: int) -> bool:
	if bloqueo(g,i)!="": return false
	e.dinero -= precio(i)
	preload("res://scripts/core/legado.gd").iniciar(g,datos.get("personal",{}).get("doctore",{}))
	g.en_estudio = H.arbol(g.tipo)[i][0]
	g.ocupacion = "ocupado"
	g.razon_ocupacion = "entrenamiento"
	g.dias_ocupado = dias(i,g.tipo)
	return true

static func completar(g: M.Gladiador,dia: int=0) -> String:
	var nombre: String = g.en_estudio
	if g.estado=="muerto" or nombre in g.aprendidas:
		g.en_estudio=""
		g.carrera.erase("tutor")
		return ""
	preload("res://scripts/core/legado.gd").graduar(g,dia)
	g.en_estudio = ""
	g.aprendidas.append(nombre)
	g.normalizar_ranuras()
	return g.nombre+" aprendió "+nombre+(" · sin ranura libre" if nombre in g.desactivadas else "")

func candidatos() -> Array:
	var ids: Array = []
	if estado.contratado:
		if not estado.veterano: ids.append(VETERANO)
		if estado.deuda=="": ids.append(DEUDA)
	return ids

func resolver(id: int,op: int) -> String:
	if id not in candidatos() or op<0 or op>=OPCIONES[id].size(): return ""
	if op==0:
		var pago: int = 350 if id==VETERANO else 200
		if e.dinero<pago: return ""
		e.dinero -= pago
		if id==VETERANO: estado.veterano = true
		else:
			estado.deuda = "pagada"
			personal.afinidad("doctore",20)
	elif id==DEUDA and op==1:
		estado.deuda = "chantaje"
		personal.afinidad("doctore",-20)
		e.modificar_honra(-5)
		for g: M.Gladiador in e.gladiadores:
			if g.estado!="muerto": g.ajustar_condicion(-15,0)
	return OPCIONES[id][op]
