extends RefCounted

const UMBRALES: Array[int] = [0,2,5,9,14,20]
const RANGOS: Array[String] = ["Inexperto","Aprendiz","Practicante","Veterano","Experto","Maestro"]
const DUAL: String = "ambidestreza"
var inicial: Dictionary
var usos: Dictionary = {}
var impulsos: Dictionary = {}

func _init(registro: Dictionary) -> void:
	inicial = registro.duplicate()

static func nivel(registro: Dictionary,familia: String) -> int:
	for i: int in range(5,0,-1):
		if int(registro.get(familia,0))>=UMBRALES[i]: return i
	return 0

static func resumen(registro: Dictionary,familia: String) -> String:
	var n: int = nivel(registro,familia)
	var progreso: String = "%d/%d" % [registro.get(familia,0),UMBRALES[n+1]] if n<5 else "20/20"
	var efecto: String = "+%d ms de apertura" % (n*20) if familia==DUAL else "−%d %% de stamina" % n
	if n==5 and familia!=DUAL: efecto += " · +4 al primer impacto"
	return "%s · Nv. %d %s · %s · %s" % [familia.capitalize(),n,RANGOS[n],progreso,efecto]

func coste(familia: String) -> float:
	return 1.0-nivel(inicial,familia)*0.01

func ventana() -> float:
	return 0.45+nivel(inicial,DUAL)*0.02

func registrar(familia: String,izquierda: bool) -> void:
	if familia.is_empty(): return
	usos[familia] = true
	if izquierda: usos[DUAL] = true

func impulso(familia: String) -> bool:
	if impulsos.has(familia) or nivel(inicial,familia)<5: return false
	impulsos[familia] = true
	return true

func liquidar(registro: Dictionary) -> void:
	for familia: String in usos:
		registro[familia] = mini(20,int(registro.get(familia,0))+1)
	usos.clear()
