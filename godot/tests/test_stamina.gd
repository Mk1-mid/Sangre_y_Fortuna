extends SceneTree

const Energia = preload("res://scripts/combat/stamina.gd")
const H = preload("res://scripts/combat/habilidades.gd")

func _initialize() -> void:
	quit(1)
	var energia: Energia = Energia.new()
	assert(energia.gastar(Energia.ATAQUE))
	assert(energia.gastar(Energia.ESQUIVA))
	assert(energia.gastar(Energia.BLOQUEO))
	assert(energia.valor == 47)
	assert(energia.gastar(40) and energia.agotado)
	assert(not energia.gastar(Energia.BLOQUEO))
	energia.recuperar(1)
	assert(energia.agotado)
	energia.recuperar(2)
	assert(energia.valor == 100 and not energia.agotado)
	var cantidad: int = 0
	for tipo: String in H.CATALOGO:
		for activa: Array in H.CATALOGO[tipo]:
			if activa[2] == "": continue
			var stats: Array = ["Prueba",100,20,5,10,10,5]
			var hab: H = H.new(tipo,stats)
			hab.aplicar(stats)
			var pasivas: Array = stats.duplicate()
			var vida: float = 1.0
			if activa[2] == "SALUD_BAJO":
				vida = activa[3]
			else:
				hab.contadores[activa[2]] = activa[3]-1
			assert(hab.evaluar(1.0).is_empty())
			if vida == 1.0: hab.contadores[activa[2]] += 1
			assert(activa[0] in hab.evaluar(vida))
			hab.aplicar(stats)
			assert(stats != pasivas)
			for i: int in activa[4]: hab.fin_ataque()
			assert(hab.evaluar(vida).is_empty())
			hab.aplicar(stats)
			assert(stats == pasivas)
			cantidad += 1
	assert(cantidad == 10)
	print("OK stamina, 10 activas, duración y uso único")
	quit(0)

