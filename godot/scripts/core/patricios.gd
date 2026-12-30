extends RefCounted

const M = preload("res://scripts/core/models.gd")
const NOMBRES: Array = ["Quinto Fabio","Cayo Julio","Marco Licinio","Aulo Cornelio","Sexto Pompeyo","Lucio Valerio","Tito Flavio","Numerio Claudio","Servio Sulpicio","Publio Emilio"]
const CIUDADES: Array = ["Roma","Capua","Pompeya","Nápoles","Benevento","Tarento","Ostia","Brindisi"]
const LUCHADORES: Array = ["Brutus","Crixus","Spartacus","Atticus","Priscus","Verus","Flamma","Tetraites","Ursus","Commodus","Nero","Draco"]
const TIPOS: Array = ["Murmillo","Retiarius","Secutor","Thraex","Hoplomachus"]

static func completar(mundo: Dictionary, nivel: int) -> Array:
	var nobles: Array = mundo.get("patricios",[])
	if nobles.is_empty():
		var nombres: Array = NOMBRES.duplicate()
		nombres.shuffle()
		for i: int in randi_range(5,7):
			var banda: Array = [[55,75],[35,60],[10,35]].pick_random()
			var honra: int = randi_range(banda[0],banda[1])
			nobles.append({"nombre":nombres[i]+" de "+CIUDADES.pick_random(),"honra":honra,
				"afinidad":randi_range(0,20) if honra >= 55 else randi_range(-10,15),
				"victorias":0,"derrotas":0,"dinero_acumulado":0,"gladiadores":[]})
	mundo.patricios = nobles
	if not mundo.has("historial_npc"): mundo.historial_npc = []
	for p: Dictionary in nobles:
		if not p.get("gladiadores",[]).is_empty(): continue
		var nombres: Array = LUCHADORES.duplicate()
		nombres.shuffle()
		p.gladiadores = []
		for i: int in randi_range(2,4):
			var g: M.Gladiador = M.Gladiador.new({"nombre":nombres[i],"tipo":TIPOS.pick_random()})
			var objetivo: int = clampi(nivel+randi_range(-1,1),1,M.Gladiador.NIVEL_MAX)
			while g.nivel < objetivo:
				g.ganar_xp(g.xp_para_siguiente_nivel())
			g.hp_actual = g.hp
			p.gladiadores.append(g.serializar())
	return nobles

static func poder(p: Dictionary) -> int:
	var suma: int = floori(p.victorias/3.0)
	for g: Dictionary in p.gladiadores:
		suma += int(g.nivel)
	return suma

static func simular(mundo: Dictionary) -> String:
	var nobles: Array = mundo.patricios
	for p: Dictionary in nobles:
		if randf() < 0.5:
			p.dinero_acumulado += randi_range(50,150)+poder(p)*5
		if randf() < 0.4:
			var mejor: int = 0
			for i: int in p.gladiadores.size():
				var g: Dictionary = p.gladiadores[i]
				var actual: Dictionary = p.gladiadores[mejor]
				if g.nivel+g.combates_ganados > actual.nivel+actual.combates_ganados:
					mejor = i
			var estrella: M.Gladiador = M.Gladiador.new(p.gladiadores[mejor])
			estrella.ganar_xp(randi_range(20,60))
			p.gladiadores[mejor] = estrella.serializar()
	if nobles.size() < 2 or randf() >= 0.35: return ""
	var sorteo: Array = nobles.duplicate()
	sorteo.shuffle()
	var a: Dictionary = sorteo[0]
	var b: Dictionary = sorteo[1]
	var gana_a: bool = poder(a)+randf_range(0.5,1.5) >= poder(b)+randf_range(0.5,1.5)
	var ganador: Dictionary = a if gana_a else b
	var perdedor: Dictionary = b if gana_a else a
	var bolsa: int = randi_range(100,300)
	ganador.victorias += 1
	perdedor.derrotas += 1
	ganador.dinero_acumulado += bolsa
	var frase: String = "%s derrotó a %s (+%d oro)" % [ganador.nombre,perdedor.nombre,bolsa]
	mundo.historial_npc.append(frase)
	mundo.historial_npc = mundo.historial_npc.slice(-30)
	return frase
