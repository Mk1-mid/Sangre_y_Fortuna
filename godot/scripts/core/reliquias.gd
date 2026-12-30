extends RefCounted

const A = preload("res://scripts/core/armamento.gd")
const M = preload("res://scripts/core/models.gd")
const EFECTOS: Dictionary = {
	"101":"Perfora escudos", "102":"Venganza rival", "103":"Favor de los dioses",
	"104":"Filo perfecto", "105":"Furia gigante"
}
const LEYENDAS: Dictionary = {
	"101":"La hoja que abrió el muro de los legionarios.",
	"102":"Un juramento de revancha grabado en el asta.",
	"103":"Ofrenda de un campeón al templo del Nilo.",
	"104":"Llegó por mar sin firma de herrero.",
	"105":"Su dueño juró quebrar la coraza de un gigante."
}
const REGLAS: Dictionary = {
	"101":"Primer bloqueo rival · atraviesa el 40 % del golpe y rompe la guardia.",
	"102":"Primer impacto con la mitad de vida o menos · +20 % de daño.",
	"103":"Primer impacto con menos de media stamina · recupera 18.",
	"104":"Primer crítico · causa vulnerabilidad.",
	"105":"Primer impacto contra DEF ≥ 20 · ignora 25 % de DEF y rompe la guardia."
}

static func preparar(w: M.Weapon, id: String, titular: String = "", uid: String = "", equipada: bool = false) -> void:
	if not EFECTOS.has(id): return
	w.es_historica = true
	w.rareza = "historica"
	w.max_nivel_mejora = 0
	if w.efecto_especial == null: w.efecto_especial = {"nombre":EFECTOS[id]}
	var h: Dictionary = w.cronica
	h.merge({"procedencia":A.modelo(id).procedencia,"historia":LEYENDAS[id],
		"propietarios":[],"victorias":0,"derrotados":[],"caidos":[]})
	if not h.has("ids_propietarios"): h.ids_propietarios = []
	while h.ids_propietarios.size()<h.propietarios.size(): h.ids_propietarios.append("")
	if titular=="": return
	if not h.propietarios.is_empty() and h.propietarios.back()==titular:
		if equipada and h.ids_propietarios.back()=="": h.ids_propietarios[-1]=uid
		if uid=="" or h.ids_propietarios.back()==uid: return
	h.propietarios.append(titular)
	h.ids_propietarios.append(uid)

static func victoria(g: M.Gladiador, rival: String, dia: int) -> void:
	for w: M.Weapon in [g.weapon,g.izquierda]:
		if not w or w.cronica.is_empty(): continue
		w.cronica.victorias += 1
		w.cronica.derrotados.append("D%d · %s" % [dia,rival])

static func ficha(id: String, h: Dictionary) -> String:
	var nombres: Array = h.get("propietarios",[]).duplicate()
	var ids: Array = h.get("ids_propietarios",[])
	for i: int in mini(nombres.size(),ids.size()):
		if ids[i]!="": nombres[i]+=" ("+str(ids[i])+")"
	var derrotados: Array = h.get("derrotados",[])
	var caidos: Array = h.get("caidos",[])
	return "%s · %s\n%s · %s\nPortadores · %s\nVictorias %d · %s%s" % [
		h.get("procedencia",A.modelo(id).procedencia),h.get("historia",LEYENDAS[id]),
		EFECTOS[id],REGLAS[id]," → ".join(nombres) if nombres else "Sin estrenar",
		h.get("victorias",0),", ".join(derrotados) if derrotados else "Sin rivales registrados",
		"\nCaídos · "+", ".join(caidos) if caidos else ""]
