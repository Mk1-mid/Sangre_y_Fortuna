extends RefCounted

# Parámetros exclusivos del prototipo físico, sin modificar la ficha guardada.
const ATAQUE: float = 18
const BLOQUEO: float = 12
const ESQUIVA: float = 23
const RECARGA: float = 32
var valor: float = 100
var agotado: bool = false

func gastar(costo: float) -> bool:
	if agotado or valor < costo: return false
	valor -= costo
	agotado = valor < BLOQUEO
	return true

func recuperar(dt: float) -> void:
	valor = minf(100,valor+RECARGA*dt)
	if valor >= 42: agotado = false

