extends RefCounted

# Parámetros exclusivos del prototipo físico, sin modificar la ficha guardada.
const ATAQUE: float = 18
const BLOQUEO: float = 12
const ESQUIVA: float = 23
const RECARGA: float = 32
var valor: float = 100
var maximo: float = 100
var agotado: bool = false
var gasto: float = 1.0
var regeneracion: float = 1.0

func gastar(costo: float) -> bool:
	costo *= gasto
	if agotado or valor < costo: return false
	valor -= costo
	agotado = valor < BLOQUEO
	return true

func recuperar(dt: float) -> void:
	reponer(RECARGA*dt*regeneracion)

func reponer(cantidad: float) -> void:
	valor = minf(maximo,valor+cantidad)
	if valor >= 42: agotado = false

