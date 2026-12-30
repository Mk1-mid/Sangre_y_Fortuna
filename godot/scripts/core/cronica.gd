extends RefCounted

const A=preload("res://scripts/core/apodos.gd")
const D=preload("res://scripts/core/dominio.gd")
const RUDIS: Dictionary={"libertad":"Recibió la libertad","fin_contrato":"Terminó su contrato libre","contrato":"Firmó como gladiador libre","victoria":"Ganó su despedida y recibió la libertad","despedida":"Despedida con libertad","rechazar":"Solicitud rechazada","doctore":"Aceptó la libertad y el oficio de Doctore"}

static func combate(g: Variant,d: Variant,dia: int) -> void:
	var c: Dictionary=g.carrera
	if not c.has("actas"): c.actas=[]
	var lista: Array=c.actas
	if d.victoria_jugador() and g.combates_ganados==1: lista.append([dia,"Primera victoria contra "+c.ultimo])
	if c.racha in [3,5,10,20,50,100]: lista.append([dia,"Encadenó %d victorias"%c.racha])
	if d.manos[0].izquierda and d.manos[0].espera<=0: lista.append([dia,"Cambió de mano contra "+c.ultimo])
	for w: Variant in [g.weapon,g.izquierda]:
		if w and w.es_historica and c.armas[w.nombre]==1:
			lista.append([dia,"Empuñó "+w.nombre])
	for k: String in g.dominio:
		if D.nivel(g.dominio,k)==5 and D.nivel(d.dominio.inicial,k)<5:
			lista.append([dia,"Maestría en "+k.capitalize()])
	if g.estado=="muerto": c.caida=dia

static func leer(f: Dictionary) -> Array:
	var c: Dictionary=f.get("carrera",{})
	var lista: Array=c.get("actas",[]).duplicate()
	if c.has("ingreso"): lista.push_front([c.ingreso,"Ingresó en la escuela"])
	var salud: Dictionary=f.get("salud",{})
	for h: Dictionary in salud.get("historial",[]):
		if h.get("gravedad",0)==4: lista.append([h.get("dia",0),"Incapacitación · "+str(h.zona).capitalize()])
	for r: Dictionary in salud.get("expediente",{}).get("ingresos",[]):
		if r.tipo=="cirugia": lista.append([r.inicio,"Cirugía · "+str(r.zona).capitalize()])
	for k: String in c.get("apodos",{}):
		if A.REGLAS.has(k): lista.append([c.apodos[k],"Ganó el apodo «%s»"%A.REGLAS[k][1]])
	for r: Dictionary in c.get("rudis",[]):
		lista.append([r.dia,RUDIS.get(r.decision,"Rudis")])
	if c.has("nombramiento"): lista.append([c.nombramiento,"Asumió el puesto de Doctore"])
	for t: Dictionary in c.get("maestros",{}).values():
		lista.append([t.dia,"Discípulo de %s · %s"%[t.nombre,t.curso]])
		for w: String in t.herencias: lista.append([t.herencias[w],"Heredó %s de %s"%[w,t.nombre]])
	if c.has("caida"): lista.append([c.caida,"Falleció fuera de la Arena" if c.get("fuera_arena",false) else "Cayó en la Arena"])
	lista.sort_custom(func(a: Array,b: Array)->bool: return a[0]<b[0])
	return lista
