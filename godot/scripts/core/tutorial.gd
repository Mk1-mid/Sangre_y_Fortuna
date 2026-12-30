extends RefCounted

# El estado pertenece al Ludus. Las visitas no conceden premios ni avanzan el día.
static func nuevo() -> Dictionary:
	return {"activo":true}

static func activo(d: Dictionary) -> bool:
	return d.get("tutorial",{}).get("activo",false)

static func paso(d: Dictionary) -> String:
	if not activo(d): return ""
	var t: Dictionary = d.tutorial
	if not t.has("duelo"):
		if not t.has("barracas"): return "barracas"
		if not t.has("compra"): return "compra"
		return "duelo"
	if t.get("lesion",false):
		if not t.has("salud"): return "salud"
		if not t.has("hospital"): return "hospital"
	for clave: String in ["villa","carrera","atrio"]:
		if not t.has(clave): return clave
	return "fin"

static func combate(d: Dictionary,g: Variant) -> void:
	if not activo(d) or d.tutorial.has("duelo"): return
	var t: Dictionary = d.tutorial
	t.duelo = g.uid
	t.lesion = g.estado!="muerto" and (g.estado!="sano" or g.hp_actual<g.hp or g.salud.puntos.values().max()>0)

static func visita(d: Dictionary,tab: int,sub: int,uid: String) -> bool:
	if tab!=0 or not activo(d): return false
	var t: Dictionary = d.tutorial
	var clave: String = ""
	if not t.has("duelo"):
		if sub==-4: clave="barracas"
	else:
		clave = {-11:"salud",-5:"hospital",-1:"villa",-13:"carrera",-17:"atrio"}.get(sub,"")
		if clave in ["salud","carrera"] and uid!=t.duelo: return false
	if clave=="" or t.has(clave): return false
	t[clave] = true
	return true
