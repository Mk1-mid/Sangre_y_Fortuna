extends SceneTree

const M = preload("res://scripts/core/models.gd")
const D = preload("res://scripts/core/duelo.gd")
const Motor = preload("res://scripts/combat/combat_manager.gd")
const F = preload("res://scripts/combat/fighter.gd")
const Plan = preload("res://scripts/combat/sinergias.gd")
const E = preload("res://scripts/combat/state_machine.gd")

func _initialize() -> void:
	probar.call_deferred()

func montar(tipo: String,lista: Array,rival: int = 0) -> Motor:
	var g: M.Gladiador = M.Gladiador.new({"nombre":"Aulo","tipo":tipo,"aprendidas":lista})
	var m: Motor = Motor.new()
	root.add_child(m)
	m.iniciar(D.new(g,0,0,rival),Rect2(0,0,1280,720))
	m.luchadores[0].position = Vector2(500,360)
	m.luchadores[1].position = Vector2(580,360)
	m.duelo.actores[1][6] = 0
	return m

func decisiones() -> void:
	var m: Motor = montar("Murmillo",["Terremoto","Golpe de escudo","Ariete romano"])
	var a: F = m.luchadores[0]
	var b: F = m.luchadores[1]
	a.habilidades.escudo = true
	b.maquina.cambiar(E.GUARDIA,1)
	assert(Plan.elegir(a,b,1)=="Ariete romano")
	m.conectar(a,b,false,false)
	assert(b.estados.tiene("ruptura"))
	m.fin_ataque(a)
	a.habilidades.enfriamientos.clear()
	b.estados.inmunidad = 1.1
	b.estados.aplicar("ralentizacion")
	var reserva: float = a.stamina.valor
	assert(Plan.elegir(a,b,1)=="" and a.stamina.valor==reserva)
	m.free()
	m = montar("Secutor",["Embestida","Marcado","Quebrantahuesos"],1)
	a = m.luchadores[0]
	b = m.luchadores[1]
	b.position.x = 620
	assert(Plan.elegir(a,b,1)=="Marcado")
	m.preparar(a,b,"Marcado")
	m.fin_ataque(a)
	assert(Plan.elegir(a,b,1)=="Embestida")
	m.free()
	m = montar("Hoplomachus",["Lanza de Marte","Barrido de lanza"])
	a = m.luchadores[0]
	b = m.luchadores[1]
	a.habilidades.distancia = 0.55
	assert(Plan.elegir(a,b,1)=="Barrido de lanza")
	m.conectar(a,b,true,false)
	m.fin_ataque(a)
	assert(b.estados.tiene("ralentizacion") and a.margen_punta>0)
	a.habilidades.distancia = 0.9
	assert(Plan.elegir(a,b,1)=="Lanza de Marte")
	m.free()
	m = montar("Thraex",["Toxina imperial","Corte profundo"])
	a = m.luchadores[0]
	b = m.luchadores[1]
	a.stamina.valor = 20
	assert(Plan.elegir(a,b,1)=="" and a.stamina.valor==20)
	a.stamina.valor = 50
	assert(Plan.elegir(a,b,1)=="Toxina imperial")
	m.free()

func amago() -> void:
	var m: Motor = montar("Thraex",["Amago","Maestro del engaño"])
	var a: F = m.luchadores[0]
	var b: F = m.luchadores[1]
	await physics_frame
	await physics_frame
	m.avanzar(1.0/60)
	assert(a.engano and b.maquina.estado==E.GUARDIA)
	for i: int in 30:
		await physics_frame
		m.avanzar(1.0/60)
		if a.arma.consumido: break
	assert(a.habilidades.activa("Maestro del engaño"))
	m.free()

func recarga() -> void:
	var m: Motor = montar("Murmillo",["Verdugo"])
	var a: F = m.luchadores[0]
	var b: F = m.luchadores[1]
	b.estados.aplicar("vulnerabilidad")
	await physics_frame
	await physics_frame
	a.maquina.cambiar(E.GOLPEAR,0.1)
	b.maquina.cambiar(E.GUARDIA,0.2)
	m.resolver(a,b)
	assert(a.arma.consumido and a.habilidades.disponible("Verdugo"))
	b.maquina.cambiar(E.BUSCAR)
	a.arma.consumido = false
	m.duelo.actores[1][6] = 100
	m.resolver(a,b)
	assert(a.habilidades.disponible("Verdugo"))
	a.arma.consumido = false
	m.duelo.actores[1][6] = 0
	m.resolver(a,b)
	assert(not a.habilidades.disponible("Verdugo") and "Verdugo" in m.bonos_golpe)
	m.free()

func liberacion() -> void:
	var m: Motor = montar("Retiarius",["Lanzamiento de red","Danza del tridente"],2)
	var a: F = m.luchadores[0]
	var b: F = m.luchadores[1]
	b.habilidades.lista = [F.Habilidades.arbol("Secutor")[14]]
	assert(b.habilidades.tiene("Romper cadenas"))
	assert(Plan.elegir(a,b,1)=="Lanzamiento de red")
	m.conectar(a,b,true,false)
	m.fin_ataque(a)
	a.maquina.cambiar(E.RECUPERAR,0.65)
	b.maquina.cambiar(E.RECUPERAR,1)
	m.avanzar(0.01)
	assert(b.estados.activos.inmovilizacion.resta<0.46 and a.margen_punta>0)
	for i: int in 30: m.avanzar(1.0/60)
	assert(not b.estados.tiene("inmovilizacion") and a.margen_punta==0)
	m.free()

func red(velocidad: float) -> void:
	var s: Variant = root.get_node("GameState")
	var g: M.Gladiador = M.Gladiador.new({"nombre":"Aulo","tipo":"Retiarius","aprendidas":["Danza del tridente","Lanzamiento de red"]})
	s.duelo = D.new(g,0,0,0)
	s.duelo.actores[1][6] = 0
	var arena: Variant = load("res://scenes/arena/arena.tscn").instantiate()
	root.add_child(arena)
	arena.set_physics_process(false)
	arena.velocidad = velocidad
	var a: F = arena.manager.luchadores[0]
	var b: F = arena.manager.luchadores[1]
	a.position = Vector2(500,360)
	b.position = Vector2(615,360)
	b.maquina.cambiar(E.RECUPERAR,5)
	await physics_frame
	await physics_frame
	arena.simular(1.0/60)
	assert(a.habilidades.activa("Lanzamiento de red"))
	for n: int in 150:
		await physics_frame
		arena.simular(1.0/60)
		if arena.cadenas[0]!="": break
	assert(arena.cadenas[0]=="Red + Danza del tridente")
	assert(a.position.distance_to(b.position)>=a.alcance*0.75)
	arena.actualizar_arte()
	await process_frame
	arena.free()
	s.duelo = null

func probar() -> void:
	create_timer(18).timeout.connect(quit.bind(1))
	seed(303)
	decisiones()
	liberacion()
	await amago()
	await recarga()
	await red(1)
	await red(2)
	print("OK sinergias de cinco clases, prioridad, stamina, amago y red a ×1 y ×2")
	quit(0)
