extends RefCounted

const A = preload("res://scripts/core/armamento.gd")
const L = preload("res://scripts/core/lesiones.gd")
var izquierda: bool = false
var sin_apoyo: bool = false
var secundaria: bool = false
var puno: bool = false
var espera: float = 0
var eficacia: float = 1
var recargo: float = 0
var incapaz: bool = false

func actualizar(l: L,modelo: String,dual: bool,nivel: int) -> bool:
	var der: bool = l.grados.brazo_der==4
	var izq: bool = l.grados.brazo_izq==4
	incapaz = der and izq
	if incapaz or sin_apoyo or not (der or izq): return false
	sin_apoyo = true
	izquierda = der
	secundaria = der and dual
	puno = A.dos_manos(modelo)
	if der:
		espera = 0.6
		eficacia = 0.65+0.05*nivel
		recargo = [0.20,0.17,0.14,0.10,0.05,0][nivel]
	return true

func avanzar(dt: float) -> void:
	espera = maxf(0,espera-dt)
	if espera<0.000001: espera=0
