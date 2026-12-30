extends RefCounted

const Nombres = preload("res://scripts/core/reclutamiento.gd")
const CLASES: Array[String] = ["Murmillo","Retiarius","Secutor","Thraex","Hoplomachus"]
const LIMITES: Dictionary = {"piel":6,"pelo":7,"corte":4,"barba":4,"tela":6,"cuerpo":3,"marca":3}

static func sortear() -> Dictionary:
	var azar: RandomNumberGenerator = RandomNumberGenerator.new()
	azar.randomize()
	var aspecto: Dictionary = {}
	for k: String in LIMITES: aspecto[k] = azar.randi_range(0,LIMITES[k]-1)
	return {"nombre":Nombres.NOMBRES[azar.randi()%Nombres.NOMBRES.size()],"tipo":CLASES[azar.randi()%5],"aspecto":aspecto}

static func valido(s: String) -> bool:
	return s.strip_edges()!="" and s.length()<=20 and s==s.strip_escapes()

static func normalizar(d: Dictionary) -> Dictionary:
	var limpio: Dictionary = {}
	for k: String in LIMITES: limpio[k] = clampi(int(d.get(k,0)),0,LIMITES[k]-1)
	return limpio
