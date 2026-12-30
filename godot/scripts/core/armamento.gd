extends RefCounted

const Modelo = preload("res://scripts/core/modelo_equipo.gd")
const Familia = preload("res://scripts/core/familia_equipo.gd")
const DESARMADO = preload("res://data/familias/desarmado.tres")
const MODELOS: Dictionary = {
	"1": preload("res://data/modelos/1.tres"),
	"2": preload("res://data/modelos/2.tres"),
	"3": preload("res://data/modelos/3.tres"),
	"4": preload("res://data/modelos/4.tres"),
	"5": preload("res://data/modelos/5.tres"),
	"6": preload("res://data/modelos/6.tres"),
	"7": preload("res://data/modelos/7.tres"),
	"8": preload("res://data/modelos/8.tres"),
	"9": preload("res://data/modelos/9.tres"),
	"10": preload("res://data/modelos/10.tres"),
	"11": preload("res://data/modelos/11.tres"),
	"12": preload("res://data/modelos/12.tres"),
	"13": preload("res://data/modelos/13.tres"),
	"14": preload("res://data/modelos/14.tres"),
	"15": preload("res://data/modelos/15.tres"),
	"16": preload("res://data/modelos/16.tres"),
	"17": preload("res://data/modelos/17.tres"),
	"18": preload("res://data/modelos/18.tres"),
	"19": preload("res://data/modelos/19.tres"),
	"20": preload("res://data/modelos/20.tres"),
	"21": preload("res://data/modelos/21.tres"),
	"22": preload("res://data/modelos/22.tres"),
	"23": preload("res://data/modelos/23.tres"),
	"24": preload("res://data/modelos/24.tres"),
	"25": preload("res://data/modelos/25.tres"),
	"26": preload("res://data/modelos/26.tres"),
	"32": preload("res://data/modelos/32.tres"),
	"33": preload("res://data/modelos/33.tres"),
	"34": preload("res://data/modelos/34.tres"),
	"35": preload("res://data/modelos/35.tres"),
	"36": preload("res://data/modelos/36.tres"),
	"37": preload("res://data/modelos/37.tres"),
	"38": preload("res://data/modelos/38.tres"),
	"39": preload("res://data/modelos/39.tres"),
	"40": preload("res://data/modelos/40.tres"),
	"41": preload("res://data/modelos/41.tres"),
	"42": preload("res://data/modelos/42.tres"),
	"43": preload("res://data/modelos/43.tres"),
	"44": preload("res://data/modelos/44.tres"),
	"45": preload("res://data/modelos/45.tres"),
	"46": preload("res://data/modelos/46.tres"),
	"47": preload("res://data/modelos/47.tres"),
	"48": preload("res://data/modelos/48.tres"),
	"49": preload("res://data/modelos/49.tres"),
	"50": preload("res://data/modelos/50.tres"),
	"51": preload("res://data/modelos/51.tres"),
	"52": preload("res://data/modelos/52.tres"),
	"53": preload("res://data/modelos/53.tres"),
	"54": preload("res://data/modelos/54.tres"),
	"55": preload("res://data/modelos/55.tres"),
	"56": preload("res://data/modelos/56.tres"),
	"57": preload("res://data/modelos/57.tres"),
	"58": preload("res://data/modelos/58.tres"),
	"59": preload("res://data/modelos/59.tres"),
	"60": preload("res://data/modelos/60.tres"),
	"61": preload("res://data/modelos/61.tres"),
	"62": preload("res://data/modelos/62.tres"),
	"63": preload("res://data/modelos/63.tres"),
	"64": preload("res://data/modelos/64.tres"),
	"65": preload("res://data/modelos/65.tres"),
	"66": preload("res://data/modelos/66.tres"),
	"67": preload("res://data/modelos/67.tres"),
	"68": preload("res://data/modelos/68.tres"),
	"69": preload("res://data/modelos/69.tres"),
	"70": preload("res://data/modelos/70.tres"),
	"71": preload("res://data/modelos/71.tres"),
	"72": preload("res://data/modelos/72.tres"),
	"73": preload("res://data/modelos/73.tres"),
	"74": preload("res://data/modelos/74.tres"),
	"75": preload("res://data/modelos/75.tres"),
	"76": preload("res://data/modelos/76.tres"),
	"77": preload("res://data/modelos/77.tres"),
	"78": preload("res://data/modelos/78.tres"),
	"79": preload("res://data/modelos/79.tres"),
	"80": preload("res://data/modelos/80.tres"),
	"81": preload("res://data/modelos/81.tres"),
	"82": preload("res://data/modelos/82.tres"),
	"83": preload("res://data/modelos/83.tres"),
	"84": preload("res://data/modelos/84.tres"),
	"85": preload("res://data/modelos/85.tres"),
	"86": preload("res://data/modelos/86.tres"),
	"87": preload("res://data/modelos/87.tres"),
	"88": preload("res://data/modelos/88.tres"),
	"89": preload("res://data/modelos/89.tres"),
	"90": preload("res://data/modelos/90.tres"),
	"91": preload("res://data/modelos/91.tres"),
	"92": preload("res://data/modelos/92.tres"),
	"93": preload("res://data/modelos/93.tres"),
	"94": preload("res://data/modelos/94.tres"),
	"95": preload("res://data/modelos/95.tres"),
	"96": preload("res://data/modelos/96.tres"),
	"97": preload("res://data/modelos/97.tres"),
	"98": preload("res://data/modelos/98.tres"),
	"99": preload("res://data/modelos/99.tres"),
	"100": preload("res://data/modelos/100.tres"),
	"101": preload("res://data/modelos/101.tres"),
	"102": preload("res://data/modelos/102.tres"),
	"103": preload("res://data/modelos/103.tres"),
	"104": preload("res://data/modelos/104.tres"),
	"105": preload("res://data/modelos/105.tres"),
}

static func modelo(id: String) -> Modelo:
	return MODELOS.get(id)

static func alcances() -> Dictionary:
	var mapa: Dictionary = {}
	for pieza: Modelo in MODELOS.values():
		if pieza.ranura=="weapon": mapa[pieza.familia.clave] = pieza.familia.alcance
	return mapa

static func dos_manos(id: String) -> bool:
	var pieza: Modelo = modelo(id)
	return pieza!=null and pieza.empunadura=="dos_manos"

static func mano(principal: String, secundaria: String, izquierda: bool) -> Familia:
	if izquierda and dos_manos(principal): return modelo(principal).familia
	var id: String = secundaria if izquierda else principal
	if id.is_empty(): return DESARMADO
	var pieza: Modelo = modelo(id)
	return pieza.familia if pieza else null
