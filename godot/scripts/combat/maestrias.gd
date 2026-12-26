extends RefCounted

const Calculo = preload("res://scripts/combat/damage_calculator.gd")
const NOMBRES: Dictionary = {
	"fuerza":"Furia Gladiatoria",
	"resistencia":"Escudo Ancestral",
	"agilidad":"Reflejo Táctico",
	"tecnica":"Maestría del Guerrero"
}
const INDICES: Dictionary = {"fuerza":2,"resistencia":3,"agilidad":6}
var activas: Dictionary = {}
var esquivas: int = 0
var reflejo: bool = false
var pasivos: Dictionary

func _init(arbol: Dictionary) -> void:
	pasivos = Calculo.bonus(arbol,4)

func esquivar() -> void:
	esquivas += 1
	if esquivas == 3:
		esquivas = 0
		reflejo = true

func fin_ataque() -> void:
	reflejo = false

# Reconstruir antes de aplicar las habilidades del arquetipo evita acumular
# porcentajes o multiplicar el bono de nivel 5 por los niveles 1 a 4.
func actualizar(duelo: Variant, base: Array) -> Array[String]:
	var nuevas: Array[String] = []
	var hp: float = duelo.vida[0]
	var maximo: float = duelo.actores[0][1]
	var condiciones: Dictionary = {
		"fuerza":hp > maximo*0.50,
		"resistencia":hp > 0 and hp < maximo*0.30,
		"agilidad":reflejo,
		"tecnica":duelo.terminado()
	}
	for rama: String in NOMBRES:
		if duelo.talentos.get(rama,0) < 5: continue
		var activa: bool = condiciones[rama]
		if activa and not activas.get(rama,false):
			nuevas.append(NOMBRES[rama])
		activas[rama] = activa
		# GameState.finalizar ya aplica XP_BONUS en victorias y derrotas.
		if rama == "tecnica": continue
		var indice: int = INDICES[rama]
		var stat: String = Calculo.RAMAS[rama][4][0]
		var bonos: Dictionary = duelo.bono if activa else pasivos
		base[indice] = duelo.sin_talentos[indice]*(1.0+bonos.get(stat,0.0))
	return nuevas
