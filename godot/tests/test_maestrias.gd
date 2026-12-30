extends SceneTree

const M = preload("res://scripts/core/models.gd")
const D = preload("res://scripts/core/duelo.gd")

func _initialize() -> void:
	probar.call_deferred()

func probar() -> void:
	quit(1)
	var g: M.Gladiador = M.Gladiador.new({"nombre":"Velox","tipo":"Retiarius"})
	g.aprendidas = preload("res://scripts/combat/habilidades.gd").originales(g.tipo)
	g.arbol_talentos = {"fuerza":5,"resistencia":5,"agilidad":5,"tecnica":5}
	var original: Dictionary = g.serializar()
	var d: D = D.new(g,0,0,0)
	var estado: Variant = root.get_node("GameState")
	estado.duelo = d
	var arena: Variant = load("res://scenes/arena/arena.tscn").instantiate()
	root.add_child(arena)
	var motor: Variant = arena.manager
	var a: Variant = motor.luchadores[0]
	var b: Variant = motor.luchadores[1]
	var stats: Array = d.actores[0]
	assert(arena.destellos[0].nombre == "Furia Gladiatoria")
	assert(is_equal_approx(stats[2],g.attack*1.54*1.05))
	motor.actualizar(a)
	assert(arena.destellos.size() == 1)
	d.vida[0] = stats[1]*0.5
	motor.actualizar(a)
	assert(is_equal_approx(stats[2],g.attack*1.29*1.05))
	d.vida[0] = stats[1]*0.3
	motor.actualizar(a)
	assert(is_equal_approx(stats[3],g.defense*1.24))
	d.vida[0] -= 1
	motor.actualizar(a)
	assert(arena.destellos[1].nombre == "Escudo Ancestral")
	assert(is_equal_approx(stats[3],g.defense*1.54))
	for n: int in 2:
		motor.registrar(b,a,"Esquiva")
	assert(is_equal_approx(stats[6],g.esquiva*1.08*1.12))
	motor.registrar(b,a,"Esquiva")
	assert(arena.destellos[2].nombre == "Reflejo Táctico")
	assert(arena.avisos[0] == "Confianza de Campeón")
	assert(is_equal_approx(stats[6],g.esquiva*1.48*1.37))
	motor.fin_ataque(a)
	motor.actualizar(a)
	assert(is_equal_approx(stats[6],g.esquiva*1.08*1.37))
	d.vida[1] = 0
	motor.actualizar(a)
	motor.actualizar(a)
	assert(arena.destellos.size() == 4)
	assert(arena.destellos[3].nombre == "Maestría del Guerrero")
	assert(g.serializar() == original)
	estado.duelo = null
	arena.queue_free()
	print("OK maestrías, umbrales, duración, VFX y combinación con arquetipo")
	quit(0)
