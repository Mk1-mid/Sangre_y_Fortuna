extends RefCounted

const A = preload("res://scripts/core/armamento.gd")
const MAZA = preload("res://data/familias/maza.tres")
const NOMBRES: Array[String] = ["Cortante","Perforante","Contundente"]
# Resistencias relativas en puntos porcentuales, en el mismo orden que el perfil.
const LIGERA: Vector3i = Vector3i(-8,0,4)
const MEDIA: Vector3i = Vector3i(5,-8,0)
const RIGIDA: Vector3i = Vector3i(8,2,-8)
const RESISTENCIAS: Dictionary = {
	"Textil":LIGERA,"Cuero":Vector3i(-4,-2,3),"Malla":MEDIA,
	"Laminada":Vector3i(6,-3,-4),"Rígida":RIGIDA,"Madera":LIGERA
}
const PIEZAS: Dictionary = {
	"14":"Textil","15":"Cuero","16":"Malla","17":"Laminada","18":"Rígida",
	"19":"Rígida","20":"Laminada","21":"Rígida","22":"Rígida","23":"Rígida",
	"24":"Laminada","25":"Rígida","26":"Rígida","33":"Laminada","34":"Rígida",
	"35":"Rígida","36":"Madera","37":"Laminada","38":"Rígida",
	"69":"Textil",
	"70":"Cuero",
	"71":"Rígida",
	"72":"Cuero",
	"73":"Malla",
	"74":"Rígida",
	"75":"Cuero",
	"76":"Laminada",
	"77":"Rígida",
	"78":"Cuero",
	"79":"Laminada",
	"80":"Rígida",
	"81":"Textil",
	"82":"Cuero",
	"83":"Rígida",
	"84":"Cuero",
	"85":"Malla",
	"86":"Rígida",
	"87":"Cuero",
	"88":"Laminada",
	"89":"Rígida",
	"90":"Cuero",
	"91":"Laminada",
	"92":"Rígida",
	"93":"Madera",
	"94":"Madera",
	"95":"Cuero",
	"96":"Laminada",
	"97":"Laminada",
	"98":"Laminada",
	"99":"Laminada",
	"100":"Rígida"
}

static func proteccion(id: String) -> String:
	var v: Vector3i = RESISTENCIAS[PIEZAS[id]]
	return "%s · Corte %+d%% · Punta %+d%% · Golpe %+d%%" % [PIEZAS[id],v.x,v.y,v.z]
const RIVALES: Dictionary = {"Murmillo":RIGIDA,"Hoplomachus":RIGIDA,"Secutor":MEDIA,"Thraex":LIGERA,"Retiarius":LIGERA}
const BASICAS: Dictionary = {"Hoplomachus":"lanza","Retiarius":"tridente","Thraex":"daga"}

static func perfil(id: String, clase: String, arma: String = "") -> Vector3i:
	var modelo: A.Modelo = A.modelo(id)
	if modelo: return modelo.perfil()
	var clave: String = arma if arma!="" and arma!="desconocido" else BASICAS.get(clase,"espada_corta")
	if clave=="desarmado": return A.DESARMADO.dano
	if clave=="maza": return MAZA.dano
	for pieza: A.Modelo in A.MODELOS.values():
		if pieza.familia.clave==clave: return pieza.familia.dano
	return Vector3i.ZERO

static func resistencia(atuendo: Dictionary) -> Vector3:
	var total: Vector3 = Vector3.ZERO
	for clave: String in ["armor","id_casco","id_escudo"]:
		var id: String = atuendo.get(clave,"")
		var base: Vector3i = LIGERA if id=="" else RESISTENCIAS.get(PIEZAS.get(id,""),Vector3i.ZERO)
		total += Vector3(base)*(0.6 if clave=="armor" else 0.2)
	return total

static func factor(mezcla: Vector3i, defensa: Vector3) -> float:
	return clampf(1.0-Vector3(mezcla).dot(defensa)/10000.0,0.92,1.08)

static func etiqueta(id: String) -> String:
	var mezcla: Vector3i = A.modelo(id).perfil()
	var partes: PackedStringArray = []
	for i: int in 3:
		if mezcla[i]>0: partes.append("%s %d %%" % [NOMBRES[i],mezcla[i]])
	return " · ".join(partes)
