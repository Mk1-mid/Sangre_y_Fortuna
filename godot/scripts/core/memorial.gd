extends RefCounted

const A=preload("res://scripts/core/apodos.gd")
const V=preload("res://scripts/core/vinculos.gd")
const M=preload("res://scripts/core/models.gd")
const C=preload("res://scripts/core/cronica.gd")
const F: String="Sin registro"
const ETAPAS: Array=["Patio de la memoria","Primera placa","Muro con inscripciones","Nichos y lámparas","Columnas y bustos","Atrio monumental","Salón imperial de los campeones"]
const SALAS: Array=["Caídos","Retirados","Libertos","Antiguos maestros","Leyendas del Ludus","Récords"]
var salas: Array=[[],[],[],[],[],[]]
var discipulos: Dictionary={}
var total: int=0
var etapa: int=0
var records: Dictionary={}

func _init(e: M.Equipo) -> void:
	var todos: Array=e.retirados.duplicate()
	for g: M.Gladiador in e.gladiadores: todos.append(g.serializar())
	for f: Dictionary in todos:
		var c: Dictionary=f.get("carrera",{})
		var muerto: bool=f.get("estado","")=="muerto"
		var retirado: bool=f.has("retiro_dia")
		if muerto or retirado: total+=1
		if muerto: salas[0].append(f)
		if retirado: salas[1].append(f)
		if c.has("libertad"): salas[2].append(f)
		if c.has("nombramiento") or (f.get("motivo_retiro","")=="doctore" and not f.has("reserva_doc")): salas[3].append(f)
		if A.P.valor(c)==100: salas[4].append(f)
		for uid: String in c.get("maestros",{}):
			if not discipulos.has(uid): discipulos[uid]=[]
			discipulos[uid].append(f.nombre+" · "+f.id_gladiador)
		for k: String in ["combates_ganados","combates_totales","mejor","prestigio"]:
			var puntos: int=int(f.get(k,c.get(k,0)))
			if puntos>records.get(k,{}).get("valor",0): records[k]={"valor":puntos,"f":f}
	for r: Dictionary in records.values():
		if r.f not in salas[5]: salas[5].append(r.f)
	for n: int in [1,3,5,10,20,40]: etapa+=int(total>=n)

static func nombre(f: Dictionary) -> String:
	var k: String=f.get("carrera",{}).get("favorito","")
	return f.nombre+(" «%s»"%A.REGLAS[k][1] if A.REGLAS.has(k) else "")

func placa(f: Dictionary,dia: int) -> Array[String]:
	var c: Dictionary=f.get("carrera",{})
	var g: M.Gladiador=M.Gladiador.new(f.duplicate(true))
	var fin: int=f.get("retiro_dia",c.get("caida",0 if g.estado=="muerto" else dia))
	var dias: String=str(fin-int(c.ingreso)) if c.has("ingreso") and fin>=int(c.ingreso) else F
	var destino: String="Fallecido" if g.estado=="muerto" else "En activo"
	if f.has("retiro_dia"): destino=C.RUDIS.get(f.motivo_retiro,"Retirado")
	elif c.has("libertad") and g.estado!="muerto": destino="Gladiador libre"
	var exp: Variant=g.salud.expediente
	var medico: String=f.get("medico_destacado",V.mencion(g))
	var lista: Array[String]=[
		"%s   ·   %s   ·   %s   ·   %s"%[g.uid,g.tipo,f.get("procedencia",c.get("procedencia","Fundador" if c.get("fundador_inicial",false) else F)),destino],
		"Días en el Ludus  %s     /     %d victorias · %d derrotas     /     Prestigio  %s"%[dias,g.combates_ganados,g.combates_perdidos,c.get("prestigio",0 if c.has("ingreso") else F)],
		"Cicatrices  %s     /     Cirugías  %s     /     Médico  %s"%[exp.narrativa.get("marcas",[]).size() if c.has("ingreso") or exp.narrativa.has("marcas") else F,exp.resumen(g.salud.historial).cirugias if exp.ingresos or c.has("ingreso") else F,medico if medico else F],
		"Reliquias   ·   "+(", ".join(c.reliquias) if c.get("reliquias",[]) else F)]
	if discipulos.has(g.uid): lista.append("Discípulos   ·   "+", ".join(discipulos[g.uid]))
	return lista
