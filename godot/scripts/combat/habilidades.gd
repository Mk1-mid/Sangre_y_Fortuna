extends RefCounted

# src/habilidades.py: nombre, modificadores, condición, umbral y acciones propias.
const CATALOGO: Dictionary = {
	"Murmillo": [
		["Entrenamiento de Fuerza",{"FUERZA":0.14},"",0,0],
		["Golpe Certero",{"CRITICO":0.1},"",0,0],
		["Defensa Entrenada",{"DEFENSA":0.08,"ESQUIVA":0.05,"AGILIDAD":0.03},"",0,0],
		["Furia Desatada",{"FUERZA":0.25,"AGILIDAD":0.15},"SALUD_BAJO",0.25,4],
		["Último Aliento",{"DEFENSA":0.18,"CRITICO":0.1},"CRITICOS_RECIBIDOS",2,5]
	],
	"Retiarius": [
		["Agilidad Natural",{"AGILIDAD":0.15},"",0,0],
		["Reflejos Felinos",{"ESQUIVA":0.12},"",0,0],
		["Ataque Ligero",{"CRITICO":0.12,"FUERZA":0.05},"",0,0],
		["Confianza de Campeón",{"ESQUIVA":0.25,"CRITICO":0.2},"ESQUIVAS_CONSECUTIVAS",3,5],
		["Ráfaga de Velocidad",{"AGILIDAD":0.3,"CRITICO":0.15},"CRITICOS_PROPIOS",2,4]
	],
	"Hoplomachus": [
		["Armadura Mejorada",{"DEFENSA":0.15},"",0,0],
		["Constitución",{"HP_MAX":0.18},"",0,0],
		["Escudo Mental",{"DEFENSA":0.08,"ESQUIVA":0.03},"",0,0],
		["Barrera Inquebrantable",{"DEFENSA":0.35},"CRITICOS_RECIBIDOS",3,6],
		["Último Bastión",{"DEFENSA":0.4,"CRITICO":-0.3},"SALUD_BAJO",0.2,5]
	],
	"Thraex": [
		["Golpe Letal",{"CRITICO":0.12},"",0,0],
		["Sombra Silenciosa",{"ESQUIVA":0.12,"CRITICO":0.08},"",0,0],
		["Filo Envenenado",{"CRITICO":0.06,"FUERZA":0.05},"",0,0],
		["Momento Mortal",{"CRITICO":0.4,"FUERZA":0.2},"CRITICOS_PROPIOS",2,3],
		["Desaparición",{"ESQUIVA":0.5,"AGILIDAD":0.2},"SALUD_BAJO",0.3,3]
	],
	"Secutor": [
		["Protección Divina",{"DEFENSA":0.1,"ESQUIVA":0.05},"",0,0],
		["Bendición",{"HP_MAX":0.1,"DEFENSA":0.05,"AGILIDAD":0.03},"",0,0],
		["Justicia Divina",{"CRITICO":0.08,"FUERZA":0.05},"",0,0],
		["Salvación Sagrada",{"DEFENSA":0.2,"CRITICO":0.15},"SALUD_BAJO",0.4,5],
		["Escudo Sagrado",{"DEFENSA":0.25,"ESQUIVA":0.12},"ESQUIVAS_CONSECUTIVAS",2,4]
	]
}
const CAMPOS: Array = ["","HP_MAX","FUERZA","DEFENSA","AGILIDAD","CRITICO","ESQUIVA"]
var lista: Array
var base: Array
var usadas: Dictionary = {}
var duraciones: Dictionary = {}
var contadores: Dictionary = {"ESQUIVAS_CONSECUTIVAS":0,"CRITICOS_PROPIOS":0,"CRITICOS_RECIBIDOS":0}

func _init(tipo: String, stats: Array) -> void:
	lista = CATALOGO[tipo]
	base = stats.duplicate()

func aplicar(stats: Array) -> void:
	var suma: Dictionary = {}
	for h: Array in lista:
		if h[2] != "" and duraciones.get(h[0],0) <= 0: continue
		for clave: String in h[1]:
			suma[clave] = suma.get(clave,0.0)+h[1][clave]
	for i: int in range(1,CAMPOS.size()):
		stats[i] = base[i]*(1.0+suma.get(CAMPOS[i],0.0))

func evaluar(fraccion: float) -> Array[String]:
	var nuevas: Array[String] = []
	if fraccion <= 0: return nuevas
	for h: Array in lista:
		if h[2] == "" or usadas.has(h[0]): continue
		var cumple: bool = fraccion <= h[3] if h[2] == "SALUD_BAJO" else contadores[h[2]] >= h[3]
		if cumple:
			duraciones[h[0]] = h[4]
			usadas[h[0]] = true
			nuevas.append(h[0])
	return nuevas

func fin_ataque() -> void:
	for nombre: String in duraciones:
		duraciones[nombre] = maxi(0,duraciones[nombre]-1)

