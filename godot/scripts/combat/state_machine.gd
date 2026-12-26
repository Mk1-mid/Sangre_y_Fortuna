extends RefCounted

enum { BUSCAR, PREPARAR, GOLPEAR, GUARDIA, ESQUIVAR, RECUPERAR }
var estado: int = BUSCAR
var falta: float = 0
var duracion: float = 0

func cambiar(nuevo: int, segundos: float = 0) -> void:
	estado = nuevo
	falta = segundos
	duracion = segundos

func avanzar(dt: float) -> void:
	falta = maxf(0,falta-dt)
	if falta > 0: return
	match estado:
		PREPARAR: cambiar(GOLPEAR,0.13)
		GOLPEAR: cambiar(RECUPERAR,0.34)
		GUARDIA,ESQUIVAR: cambiar(RECUPERAR,0.14)
		RECUPERAR: cambiar(BUSCAR)

