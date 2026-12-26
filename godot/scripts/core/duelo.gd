extends RefCounted

const M = preload("res://scripts/core/models.gd")
# Tipo, vida, ataque, defensa, agilidad, crítico, esquiva (enemies.py).
const TIPOS: Array = [
	["Murmillo",120,15,20,10,7.5,0.5],
	["Retiarius",60,22,3,22,11.5,9.9],
	["Secutor",90,18,10,15,7.5,2.9],
	["Thraex",85,25,5,14,8.5,1.8],
	["Hoplomachus",110,16,22,12,6.5,1.2]
]
var actores: Array
var vida: Array[float]
const Calculo = preload("res://scripts/combat/damage_calculator.gd")
var tipos: Array[String]
var talentos: Dictionary
var arma: String
var desactivadas: Array
var bono: Dictionary
var sin_talentos: Array
var turno: int
var dificultad: int
var indice: int
var liquidado: bool = false

func _init(g: M.Gladiador, elegido: int, rango: int, tipo_rival: int = -1) -> void:
	indice = elegido
	dificultad = rango
	var rival: Array = TIPOS[tipo_rival].duplicate() if tipo_rival >= 0 else TIPOS.pick_random().duplicate()
	tipos = [g.tipo,rival[0]]
	talentos = g.arbol_talentos.duplicate()
	arma = g.weapon.arquetipo if g.weapon else ""
	desactivadas = g.desactivadas.duplicate()
	bono = Calculo.bonus(talentos)
	var nivel: int = rango + 1
	if randf() < 0.4 + nivel*0.1:
		rival[2] += 5 + nivel*2
	if randf() < 0.3 + nivel*0.1:
		rival[3] += 3 + nivel*2
	actores = [[g.nombre,g.hp+g.extra_hp(),g.ataque_total(),g.defensa_total(),g.velocidad_total(),g.critico,g.esquiva],rival]
	vida = [float(g.hp_actual+g.extra_hp()),float(rival[1])]
	sin_talentos = actores[0].duplicate()
	var pasivos: Dictionary = Calculo.bonus(talentos,4)
	var claves: Array = ["","HP_MAX","ATK","DEFENSA","SPD","CRITICO","ESQUIVA"]
	for i: int in range(1,7):
		actores[0][i] *= 1.0+pasivos.get(claves[i],0.0)
	vida[0] *= 1.0+bono.get("HP_MAX",0.0)
	turno = 0 if actores[0][4] >= rival[4] else 1

func terminado() -> bool:
	return vida.min() <= 0

func impactar(indice_atacante: int) -> String:
	if terminado(): return ""
	var objetivo: int = 1-indice_atacante
	var golpe: Dictionary = Calculo.resolver(actores[indice_atacante],actores[objetivo])
	vida[objetivo] = maxf(0,vida[objetivo]-golpe.dano)
	return golpe.texto

