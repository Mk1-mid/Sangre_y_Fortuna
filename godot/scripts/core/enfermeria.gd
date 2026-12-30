extends RefCounted

const M = preload("res://scripts/core/models.gd")
const PRECIOS: Array[int] = [0,400,900,1800,3200,0]
var equipo: M.Equipo
var datos: Dictionary

func _init(e: M.Equipo,d: Dictionary) -> void:
	equipo=e
	datos=d
	if not datos.has("facilities"): datos.facilities={}

func nivel() -> int:
	return clampi(datos.facilities.get("medico_nivel",1),1,5)

func ocupadas() -> int:
	var total: int=0
	for g: M.Gladiador in equipo.gladiadores:
		if g.ocupacion=="medico": total+=1
	return total

func precio() -> int:
	return PRECIOS[nivel()]

func mejorar() -> bool:
	if datos.get("evento_pendiente",-1)>=0 or precio()==0 or equipo.dinero<precio(): return false
	equipo.dinero-=precio()
	datos.facilities.medico_nivel=nivel()+1
	return true

func admite(g: M.Gladiador) -> bool:
	return g in equipo.gladiadores and g.libre() and ocupadas()<nivel() and datos.get("evento_pendiente",-1)<0
