extends RefCounted

# Secuencia local al Ludus. Ni la posición ni el nombre identifican al titular.
static func asegurar(e: Variant) -> void:
	var vistos: Dictionary = {}
	# Los retirados siguen siendo titulares en las crónicas y en el linaje.
	for ficha: Dictionary in e.retirados:
		var uid: String=ficha.get("id_gladiador","")
		if uid.begins_with("GLD-"):
			vistos[uid]=true
			e.siguiente_id=maxi(e.siguiente_id,int(uid.substr(4))+1)
	for g: Variant in e.gladiadores:
		if g.uid.begins_with("GLD-"):
			e.siguiente_id = maxi(e.siguiente_id, int(g.uid.substr(4))+1)
	for g: Variant in e.gladiadores:
		if g.uid=="" or vistos.has(g.uid):
			g.uid = "GLD-%06d" % e.siguiente_id
			e.siguiente_id += 1
		vistos[g.uid] = true
		g.salud.titular = g.uid

static func ingreso(e: Variant,g: Variant,dia: int,coste: int) -> void:
	asegurar(e)
	g.carrera = {"ingreso":dia,"coste":coste}
