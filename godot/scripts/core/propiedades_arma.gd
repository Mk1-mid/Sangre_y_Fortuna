extends RefCounted

const E = preload("res://scripts/core/equipamiento.gd")
const LANZAS: Dictionary = {
	"55":[176,0.92],"56":[198,1.0],"57":[184,0.90],
	"58":[216,1.12],"59":[190,0.88],"60":[228,1.18]
}
const TASAS: Dictionary = {
	"sica":[8,12,16,20],"falx":[5,8,12,16],"maza":[3,5,8,10],
	"martillo":[3,6,9,12],"hacha":[3,6,9,12],"hacha_grande":[3,6,9,12]
}
const EFECTOS: Dictionary = {
	"sica":"gancho","falx":"ruptura","maza":"aturdimiento","martillo":"vulnerabilidad",
	"hacha":"sangrado","hacha_grande":"sangrado","tridente":"sangrado"
}

static func tasa(id: String,izquierda: bool = false) -> float:
	var datos: Dictionary = E.DATOS.get(id,{})
	var familia: String = datos.get("arquetipo","")
	var porcentaje: int = 12 if id=="42" else 0
	if TASAS.has(familia): porcentaje = TASAS[familia][datos.tier-1]
	return porcentaje*0.01*(0.6 if izquierda else 1.0)

static func activar(id: String,izquierda: bool,bloqueo: bool,frontal: bool) -> String:
	var chance: float = tasa(id,izquierda)
	if chance<=0: return ""
	var familia: String = E.DATOS[id].arquetipo
	if bloqueo!=(familia in ["sica","falx"]) or (familia=="sica" and not frontal): return ""
	return EFECTOS[familia] if randf()<chance else ""

static func gancho(id: String) -> float:
	return 0.2+0.05*E.DATOS[id].tier

static func preparacion(id: String) -> float:
	if LANZAS.has(id): return LANZAS[id][1]
	return {"espada_corta":0.95,"falx":1.15}.get(E.DATOS.get(id,{}).get("arquetipo",""),1.0)

static func detalle(id: String) -> String:
	if LANZAS.has(id): return "Alcance %d · Preparación %+.0f %%" % [LANZAS[id][0],(preparacion(id)-1)*100]
	if tasa(id)>0: return "%s %.0f %%" % [EFECTOS[E.DATOS[id].arquetipo].capitalize(),tasa(id)*100]
	return {"40":"−10 % coste de ataque","41":"+10 % daño contra inmovilizados",
		"43":"+8 % recuperación","44":"+5 puntos de crítico en punta",
		"45":"+15 % daño contra sangrado","46":"Recarga izquierda 1,2 s"}.get(id,"")
