extends SceneTree

const D = preload("res://scripts/core/duelo.gd")
const M = preload("res://scripts/core/models.gd")
const E = preload("res://scripts/combat/state_machine.gd")
const F = preload("res://scripts/combat/fighter.gd")
const Manager = preload("res://scripts/combat/combat_manager.gd")

func _initialize() -> void:
	probar.call_deferred()

func tiempos() -> void:
	var efectos: D.Estados = D.Estados.new()
	var pulsos: Array[Dictionary] = []
	for i: int in 5: efectos.aplicar("sangrado")
	efectos.avanzar(5.2,0,pulsos)
	assert(pulsos.size()==5 and efectos.activos.is_empty())
	for pulso: Dictionary in pulsos: assert(pulso.dano==3)
	pulsos.clear()
	efectos.aplicar("veneno")
	efectos.avanzar(0.95,1,pulsos)
	efectos.aplicar("veneno")
	efectos.aplicar("veneno")
	efectos.avanzar(0.05,1,pulsos)
	assert(pulsos.size()==1 and pulsos[0].dano==2)
	efectos.avanzar(5.95,1,pulsos)
	assert(pulsos.size()==6 and efectos.activos.is_empty())
	assert(efectos.aplicar("aturdimiento") and not efectos.aplicar("aturdimiento"))
	efectos.avanzar(0.45,1,pulsos)
	assert(not efectos.tiene("aturdimiento") and not efectos.aplicar("aturdimiento"))
	efectos.avanzar(1.5,1,pulsos)
	assert(efectos.aplicar("aturdimiento"))

func controles(g: M.Gladiador) -> void:
	var d: D = D.new(g,0,0,0)
	var m: Manager = Manager.new()
	root.add_child(m)
	m.iniciar(d,Rect2(0,0,1280,720))
	var a: F = m.luchadores[0]
	var b: F = m.luchadores[1]
	a.maquina.cambiar(E.GUARDIA,1)
	assert(a.bloquea(b.position))
	a.estados.aplicar("ruptura")
	assert(not a.bloquea(b.position))
	a.maquina.cambiar(E.PREPARAR,0.1)
	a.estados.aplicar("aturdimiento")
	a.decidir(0.2,b,m.limites)
	assert(a.maquina.estado==E.BUSCAR and a.paso==Vector2.ZERO)
	a.estados.limpiar()
	a.estados.aplicar("desarme")
	a.maquina.cambiar(E.GOLPEAR,0.1)
	a.decidir(0.01,b,m.limites)
	assert(a.maquina.estado==E.BUSCAR and a.intentos==0)
	a.estados.limpiar()
	a.stamina.valor = 0
	a.estados.aplicar("veneno")
	a.decidir(0.1,b,m.limites)
	assert(is_equal_approx(a.stamina.valor,32*0.1*0.65*a.stamina.regeneracion))
	a.estados.aplicar("ralentizacion")
	var distancia: float = a.paso.length()
	a.mover(m.limites)
	assert(is_equal_approx(a.paso.length(),distancia*0.7))
	a.estados.aplicar("inmovilizacion")
	a.mover(m.limites)
	assert(a.paso==Vector2.ZERO)
	d.actores[0][2] = 50
	d.actores[0][5] = 0
	d.actores[1][3] = 20
	d.actores[1][6] = 0
	d.vida[1] = 100
	seed(73)
	d.impactar(0)
	var base: float = d.vida[1]
	d.vida[1] = 100
	b.estados.aplicar("vulnerabilidad")
	seed(73)
	d.impactar(0)
	# La vulnerabilidad reduce 4 DEF, es decir, 2 de daño antes del perfil físico.
	assert(is_equal_approx(base-d.vida[1],2*d.factores[0]) and d.actores[1][3]==20)
	a.estados.limpiar()
	for f: F in m.luchadores:
		f.estados.aplicar("sangrado")
		f.estados.aplicar("inmovilizacion")
		d.vida[f.equipo] = 1
	m.avanzar(1.0)
	assert(d.vencedor==d.turno and d.vida[d.turno]==1 and d.causa_final=="sangrado")
	assert(a.estados.activos.is_empty() and b.estados.activos.is_empty())
	m.free()

func probar() -> void:
	create_timer(12).timeout.connect(quit.bind(1))
	tiempos()
	var s: Variant = root.get_node("GameState")
	for victoria: bool in [true,false]:
		var perfil: String = "estados_%d" % Time.get_ticks_usec()
		assert(s.nueva(perfil,preload("res://tests/plantilla.gd").DUELO))
		var g: M.Gladiador = s.equipo.gladiadores[0]
		g.tipo = "Thraex"
		g.aprendidas = ["Filo Envenenado"]
		controles(g)
		var oro: int = s.equipo.dinero
		var d: D = D.new(g,0,0,0)
		s.duelo = d
		var arena: Variant = load("res://scenes/arena/arena.tscn").instantiate()
		root.add_child(arena)
		arena.set_physics_process(false)
		var a: F = arena.manager.luchadores[0]
		var b: F = arena.manager.luchadores[1]
		a.position = Vector2(540,400)
		b.position = Vector2(610,400)
		await physics_frame
		await physics_frame
		a.maquina.cambiar(E.GOLPEAR,0.1)
		b.maquina.cambiar(E.GUARDIA,1)
		arena.manager.resolver(a,b)
		assert(a.arma.consumido and b.estados.activos.is_empty())
		b.maquina.cambiar(E.BUSCAR)
		a.arma.consumido = false
		d.actores[1][6] = 100
		arena.manager.resolver(a,b)
		assert(b.estados.activos.is_empty())
		a.arma.consumido = false
		d.actores[1][6] = 0
		arena.manager.resolver(a,b)
		assert(b.estados.tiene("veneno"))
		arena.actualizar_arte()
		await process_frame
		arena.impacto = 0
		a.maquina.cambiar(E.RECUPERAR,3)
		b.maquina.cambiar(E.RECUPERAR,3)
		if not victoria:
			a.estados.aplicar("sangrado")
			b.estados.limpiar()
		var victima: int = 1 if victoria else 0
		d.vida[victima] = 1
		arena.pausa = true
		arena.simular(2)
		arena.pausa = false
		for i: int in 30: arena.simular(1.0/60)
		arena.velocidad = 2
		for i: int in 14: arena.simular(1.0/60)
		assert(not d.terminado())
		arena.simular(1.0/60)
		assert(d.terminado() and d.vencedor==1-victima)
		assert(arena.remate.contains("Filo Envenenado" if victoria else "Sangrado"))
		assert(arena.remate.contains(d.actores[d.vencedor][0]))
		for i: int in 90: arena.simular(1.0/60)
		assert(d.liquidado and s.finalizar()=="")
		assert(s.equipo.dinero==oro+(100 if victoria else 0))
		assert(g.xp>0 and d.estados[0].activos.is_empty() and d.estados[1].activos.is_empty())
		assert(g.combates_totales==1 and g.combates_ganados==int(victoria))
		assert(s.datos.puntos_liga==(10 if victoria else 5))
		assert(DirAccess.remove_absolute(root.get_node("SaveManager").ruta(perfil))==OK)
		s.duelo = null
		arena.free()
	print("OK ocho estados, contacto, inmunidad, reloj, remates y pago único")
	quit(0)
