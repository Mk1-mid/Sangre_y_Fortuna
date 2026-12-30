extends SceneTree

const M = preload("res://scripts/core/models.gd")
const D = preload("res://scripts/core/duelo.gd")
const IA = preload("res://scripts/combat/fighter_ai.gd")
const Motor = preload("res://scripts/combat/combat_manager.gd")
const F = preload("res://scripts/combat/fighter.gd")
const E = preload("res://scripts/combat/state_machine.gd")

func _initialize() -> void:
	probar.call_deferred()

func crear(jugador: String, rival: int, igualar: bool = false) -> Motor:
	var g: M.Gladiador = M.Gladiador.new({"nombre":"Prueba","tipo":jugador})
	var motor: Motor = Motor.new()
	root.add_child(motor)
	var d: D = D.new(g,0,0,rival)
	if igualar:
		d.actores[1] = d.actores[0].duplicate()
		d.vida[1] = d.vida[0]
		d.turno = 0
	motor.iniciar(d,Rect2(60,200,1160,400))
	if igualar:
		var npc: F = motor.luchadores[1]
		npc.habilidades.lista = []
		motor.actualizar(npc)
		d.vida[1] = d.vida[0]
		assert(d.actores[0]==d.actores[1])
	return motor

func comparar_guardia(jugador: String,rival: int,atacante: int,necesarios: int,lateral: bool = false) -> void:
	var motor: Motor = crear(jugador,rival)
	var a: F = motor.luchadores[atacante]
	var b: F = motor.luchadores[1-atacante]
	a.position = b.position-a.frente*85
	b.stamina.valor = 60
	if lateral: b.frente = b.frente.rotated(0.9)
	await physics_frame
	await physics_frame
	var anterior: float = motor.duelo.vida[b.equipo]
	for n: int in necesarios:
		a.maquina.cambiar(E.GOLPEAR,0.1)
		b.maquina.cambiar(E.GUARDIA,0.3)
		a.arma.consumido = false
		motor.resolver(a,b)
		assert(a.arma.consumido and anterior==motor.duelo.vida[b.equipo])
		assert(b.estados.tiene("ruptura")== (n+1==necesarios))
		a.ia.avanzar(0.8)
	assert(not b.bloquea(a.position))
	assert(b.stamina.valor==(60+4*necesarios if b.ia.clase=="Murmillo" and not lateral else 60))
	motor.free()

func comparar_caza(jugador: String,rival: int,cazador: int) -> void:
	var motor: Motor = crear(jugador,rival)
	var a: F = motor.luchadores[cazador]
	var b: F = motor.luchadores[1-cazador]
	for i: int in 12:
		a.decidir(1.0/60,b,motor.limites)
		a.mover(motor.limites)
	assert(a.ia.presion>0 and a.paso.length()>a.rapidez/60)
	assert(b.ia.recuperar(b.frente,1,0.45).dot(b.frente)<-0.5)
	assert(b.ia.critico_extra("tridente",0.8)==5 and b.ia.critico_extra("tridente",0.5)==0)
	assert(b.ia.critico_extra("daga",0.8)==0)
	var evasiones: Array[int] = [0,0]
	for modo: int in 2:
		seed(73)
		for i: int in 1000:
			if b.ia.reaccion(modo==1)==2: evasiones[modo]+=1
	assert(evasiones[1]<evasiones[0])
	var d: D = motor.duelo
	d.actores[b.equipo][6] = 100
	var esquivas: int = 0
	for i: int in 100:
		d.vida[b.equipo] = 200
		if d.impactar(cazador,0,true)=="Esquiva": esquivas+=1
	assert(esquivas>60 and esquivas<100 and d.actores[b.equipo][6]==100)
	a.ia.avanzar(0.7)
	assert(a.ia.presion==0 and d.impactar(cazador)=="Esquiva")
	motor.free()

func replica() -> void:
	var motor: Motor = crear("Hoplomachus",0)
	var a: F = motor.luchadores[0]
	var b: F = motor.luchadores[1]
	b.maquina.cambiar(E.GOLPEAR,0.01)
	motor.avanzar(0.02)
	assert(a.ia.apertura>0 and is_equal_approx(a.ia.preparacion(0.3,"lanza",0.9),0.21))
	assert(a.ia.preparacion(0.3,"lanza",0.9)==0.3)
	a.ia.oportunidad()
	assert(a.ia.preparacion(0.3,"lanza",0.4)>0.3)
	a.ia.oportunidad()
	a.ia.avanzar(1.1)
	assert(a.ia.preparacion(0.3,"lanza",0.9)==0.3)
	b.position = a.position+Vector2(92,0)
	await physics_frame
	await physics_frame
	a.maquina.cambiar(E.GUARDIA,0.3)
	b.maquina.cambiar(E.GOLPEAR,0.1)
	b.arma.consumido = false
	motor.resolver(b,a)
	assert(a.ia.apertura>0)
	motor.free()

func probar() -> void:
	create_timer(600).timeout.connect(quit.bind(1))
	seed(302)
	var perfiles: Array[Vector3] = []
	for tipo: String in IA.ESTILOS:
		var ia: IA = IA.new(tipo,{})
		var perfil: Vector3 = Vector3(ia.aggro,ia.turtle,ia.evasion)
		assert(perfil not in perfiles)
		perfiles.append(perfil)
	assert(perfiles.size()==5)
	comparar_caza("Secutor",1,0)
	comparar_caza("Retiarius",2,1)
	await comparar_guardia("Thraex",0,0,3)
	await comparar_guardia("Murmillo",3,1,3)
	await comparar_guardia("Thraex",2,0,2)
	await comparar_guardia("Murmillo",3,1,1,true)
	await replica()
	for par: Array in [[2,1],[1,2],[0,3],[3,0],[4,0],[0,4]]:
		seed(300+par[0])
		var motor: Motor = crear(D.TIPOS[par[0]][0],par[1],true)
		for frame: int in 5400:
			await physics_frame
			motor.avanzar(1.0/60)
			if motor.duelo.terminado(): break
		assert(motor.duelo.terminado(),str(par))
		assert(motor.duelo.vencedor in [0,1])
		motor.free()
	seed(304)
	var largo: Motor = crear("Hoplomachus",0)
	for frame: int in 5400:
		await physics_frame
		largo.avanzar(1.0/60)
		if largo.duelo.terminado(): break
	assert(largo.duelo.terminado())
	largo.free()
	print("OK perfiles, persecución, bloqueo frontal, flanqueo, réplica y siete duelos")
	quit(0)
