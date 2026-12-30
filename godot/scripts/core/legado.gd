extends RefCounted

static func iniciar(g: Variant,doc: Dictionary) -> void:
	g.carrera.erase("tutor")
	if doc.get("uid","")!="":
		g.carrera.tutor={"id":doc.uid,"nombre":doc.nombre}

static func graduar(g: Variant,dia: int) -> void:
	var c: Dictionary=g.carrera
	var tutor: Dictionary=c.get("tutor",{})
	c.erase("tutor")
	if tutor.is_empty() or dia<=0: return
	if not c.has("maestros"): c.maestros={}
	if not c.maestros.has(tutor.id):
		c.maestros[tutor.id]={"nombre":tutor.nombre,"dia":dia,"curso":g.en_estudio,"herencias":{}}
	for w: Variant in [g.weapon,g.izquierda]: heredar(g,w,dia)

static func heredar(g: Variant,w: Variant,dia: int) -> void:
	if not w or not w.es_historica: return
	var ids: Array=w.cronica.get("ids_propietarios",[])
	if ids.is_empty() or ids.back()!=g.uid: return
	var maestros: Dictionary=g.carrera.get("maestros",{})
	for id: String in maestros:
		if id in ids and not maestros[id].herencias.has(w.nombre):
			maestros[id].herencias[w.nombre]=dia
