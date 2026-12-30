extends Resource

const Familia = preload("res://scripts/core/familia_equipo.gd")
@export var familia: Familia
@export var dano_propio: Vector3i = Vector3i.ZERO

func perfil() -> Vector3i:
	return familia.dano if dano_propio==Vector3i.ZERO else dano_propio
@export var modelo: String = ""
@export var procedencia: String = "roma"
@export var material: String = "sin_especificar"
@export var calidad: String = "comun"
@export var ranura: String = ""
@export_enum("ninguna","una_mano","dos_manos","versatil","secundaria","pareada","antebrazo","proyectil","flexible") var empunadura: String = "ninguna"
@export_range(0,100000) var durabilidad_max: int = 0
