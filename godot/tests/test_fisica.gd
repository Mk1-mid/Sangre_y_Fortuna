extends SceneTree

const M = preload("res://scripts/core/models.gd")
const D = preload("res://scripts/core/duelo.gd")
const Manager = preload("res://scripts/combat/combat_manager.gd")
const E = preload("res://scripts/combat/state_machine.gd")

func _initialize() -> void:
	probar.call_deferred()

func sincronizar() -> void:
	await physics_frame
	await physics_frame

func probar() -> void:
	create_timer(100).timeout.connect(quit.bind(1))
	seed(98762)
	var bonus: Dictionary = D.Calculo.bonus({"fuerza":5,"resistencia":5,"agilidad":5,"tecnica":5})
	var esperado: Dictionary = {"ATK":0.54,"DEFENSA":0.54,"SPD":0.30,"CRITICO":0.25,"ESQUIVA":0.48,"HP_MAX":0.10,"XP_BONUS":0.20}
	for clave: String in esperado:
		assert(is_equal_approx(bonus[clave],esperado[clave]))
	var g: M.Gladiador = M.Gladiador.new({"nombre":"Ferox","tipo":"Murmillo"})
	var duelo: D = D.new(g,0,0,1)
	var motor: Manager = Manager.new()
	root.add_child(motor)
	motor.iniciar(duelo,Rect2(80,300,1100,200))
	var a: Variant = motor.luchadores[0]
	var b: Variant = motor.luchadores[1]
	assert(a.ia.turtle > a.ia.aggro and b.ia.evasion > b.ia.turtle)
	assert(a.alcance < b.alcance)
	a.position = Vector2(400,400)
	b.position = Vector2(580,400)
	duelo.actores[0][6] = 0
	duelo.actores[1][6] = 0
	await sincronizar()
	a.maquina.cambiar(E.GOLPEAR,0.1)
	motor.resolver(a,b)
	assert(duelo.vida[1] == 60 and not a.arma.consumido)
	b.maquina.cambiar(E.GOLPEAR,0.1)
	a.maquina.cambiar(E.GUARDIA,0.4)
	motor.resolver(b,a)
	assert(duelo.vida[0] == 100 and b.arma.consumido)
	assert(duelo.critico_o_bloqueo)
	a.frente = Vector2.LEFT
	b.arma.consumido = false
	motor.resolver(b,a)
	var hp: float = duelo.vida[0]
	assert(hp < 100)
	motor.resolver(b,a)
	assert(duelo.vida[0] == hp)
	var ataque: Array = [null,100,20,0,0,100,0]
	var defensa: Array = [null,100,0,100,0,0,0]
	assert(D.Calculo.resolver(ataque,defensa).dano == 1)
	defensa[6] = 100
	assert(D.Calculo.resolver(ataque,defensa).dano == 0)
	a.frente = Vector2.RIGHT
	a.maquina.cambiar(E.ESQUIVAR,0.24)
	a.escape = Vector2.UP
	for i: int in 10:
		a.decidir(1.0/60,b,motor.limites)
		a.mover(motor.limites)
		await physics_frame
	await sincronizar()
	b.arma.consumido = false
	motor.resolver(b,a)
	assert(not b.arma.consumido and duelo.vida[0] == hp)
	motor.queue_free()
	await process_frame
	g.arbol_talentos.fuerza = 3
	g.weapon = M.Weapon.new({"nombre":"Daga","attack":3,"arquetipo":"daga"})
	duelo = D.new(g,0,0,1)
	assert(is_equal_approx(duelo.actores[0][2],23*1.24))
	for ronda: int in 5:
		# Cada duelo reproduce su propia secuencia, independiente de la duración del anterior.
		seed(98762+ronda)
		duelo = D.new(g,0,0,1)
		motor = Manager.new()
		root.add_child(motor)
		motor.iniciar(duelo,Rect2(80,300,1100,200))
		assert(motor.luchadores[0].alcance == 90)
		for tick: int in 1050:
			await physics_frame
			motor.avanzar(1.0/60)
			if duelo.terminado(): break
		assert(duelo.terminado())
		motor.queue_free()
		await process_frame
	print("OK alcance, guardia frontal, esquiva física, impacto único, talentos y 5 duelos")
	quit(0)
