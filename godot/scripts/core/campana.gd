extends RefCounted

const B=preload("res://scripts/core/memorial.gd")
const E=preload("res://scripts/core/equipamiento.gd")
const Liga=preload("res://scripts/core/reclutamiento.gd")
const RECORDS: Dictionary={"prestigio":"Mayor prestigio","combates_ganados":"Victorias","combates_totales":"Combates","mejor":"Racha ganadora"}

static func disponible(d: Dictionary) -> bool:
	return Liga.liga(d.get("puntos_liga",0))==Liga.LIGAS.size()-1 and not d.has("corona")

static func registrar(d: Dictionary,g: B.M.Gladiador,duelo: Variant) -> void:
	if duelo.ceremonial or duelo.dificultad!=3 or not disponible(d) or not duelo.victoria_jugador(): return
	d.corona={"dia":d.dia,"campeon":B.A.nombre(g),"uid":g.uid,"rival":duelo.actores[1][0]}

static func reliquias(e: B.M.Equipo,d: Dictionary) -> Array[String]:
	var nombres: Array[String]=[]
	for id: String in E.R.EFECTOS:
		var nombre: String=E.Arsenal.modelo(id).modelo
		if d.get("inventario",{}).get(id,0)>0: nombres.append(nombre)
		for g: B.M.Gladiador in e.gladiadores:
			for arma: B.M.Weapon in [g.weapon,g.izquierda]:
				if arma and E.id_de(arma.nombre)==id and nombre not in nombres: nombres.append(nombre)
	return nombres

static func cerrar(e: B.M.Equipo,d: Dictionary,perfil: String) -> void:
	if not d.has("corona") or d.corona.has("estado"): return
	var archivo: B=B.new(e)
	var marcas: Array[String]=[]
	for k: String in RECORDS:
		var r: Dictionary=archivo.records.get(k,{})
		var texto: String="Sin registro"
		if r: texto="%s · %s · %d"%[B.nombre(r.f),r.f.id_gladiador,r.valor]
		marcas.append(RECORDS[k]+"     /     "+texto)
	d.corona.merge({"estado":"pendiente","escuela":perfil,"oro":e.dinero,"honra":e.honra,
		"dias":d.dia-1,"caidos":archivo.salas[0].size(),"retirados":archivo.salas[1].size(),
		"reliquias":reliquias(e,d),"records":marcas})

static func pendiente(d: Dictionary) -> bool:
	return d.get("corona",{}).get("estado","")=="pendiente"

static func resolver(d: Dictionary,op: String,nombre: String) -> bool:
	if not pendiente(d) or op not in ["libre","sucesion","nueva"]: return false
	if op!="libre" and (nombre.is_empty() or nombre.length()>32): return false
	d.corona.estado=op
	if op!="libre": d.corona.destino=nombre
	return true
