extends RefCounted

# Pesos de decisión del prototipo, independientes del daño y los críticos.
var aggro: float = 1
var turtle: float = 1
var evasion: float = 1

func _init(tipo: String, talentos: Dictionary) -> void:
	match tipo:
		"Murmillo","Hoplomachus": turtle = 3
		"Secutor": aggro = 3
		"Retiarius","Thraex": evasion = 3
	aggro += talentos.get("fuerza",0)*0.2
	turtle += talentos.get("resistencia",0)*0.2
	evasion += talentos.get("agilidad",0)*0.2
	turtle += talentos.get("tecnica",0)*0.1

func reaccion() -> int:
	var dado: float = randf()*(aggro+turtle+evasion)
	if dado < aggro: return 0
	return 1 if dado < aggro+turtle else 2

