extends SceneTree

const M = preload("res://scripts/core/models.gd")
const E = preload("res://scripts/core/equipamiento.gd")
const D = preload("res://scripts/core/duelo.gd")
const Combate = preload("res://scripts/combat/combat_manager.gd")

func _initialize() -> void:
	probar.call_deferred()

func probar() -> void:
	create_timer(10).timeout.connect(quit.bind(1))
	var s: Variant = root.get_node("GameState")
	var perfil: String = "paridad_%d" % Time.get_ticks_usec()
	assert(s.nueva(perfil,preload("res://tests/plantilla.gd").DUELO))
	assert(s.equipo.dinero == 600 and not s.progreso.cobrar("dinero_1"))
	assert(M.Equipo.new({"dinero":5000}).oro_ganado_acumulado == 0)
	s.equipo.honra = 100
	assert(s.precio(["1","Daga",51],true) == 25)
	s.equipo.honra = 0
	assert(s.precio(["1","Daga",51],true) == 25)
	s.equipo.ingresar(500)
	s.equipo.dinero -= 800
	assert(s.guardar() and s.cargar(perfil))
	assert(s.equipo.dinero == 300 and s.progreso.cobrar("dinero_1"))
	var g: M.Gladiador = s.equipo.gladiadores[0]
	var p: Variant = s.progreso
	assert(p.valor("auto_nivel_up") == 0)
	g.ganar_xp(131)
	assert(p.valor("auto_nivel_up") == 2)
	p.registrar(g,true,3,"Thraex")
	p.registrar(g,false,3,"Thraex")
	for i: int in 4: p.registrar(g,true,3,"Thraex")
	assert(p.valor("side_ascetismo") == 5 and not p.activa("auto_racha_10"))
	p.registrar(g,true,3,"Thraex")
	assert(p.activa("auto_racha_10") and not p.cobrar("auto_racha_10"))
	for i: int in 5: p.registrar(g,true,3,"Thraex")
	assert(p.cobrar("auto_racha_10"))
	g.combates_ganados = 25
	g.nivel = 20
	s.equipo.ingresar(15000)
	for rama: String in ["gloria","poder","dinero"]:
		var base: String = "cadena_"+rama+"_"
		assert(not p.cobrar(base+"2"))
		assert(p.cobrar(base+"1") and p.cobrar(base+"2"))
	s.datos.inventario = {}
	for id: String in E.DATOS:
		if int(id)>38: continue # Conservar la prueba de la colección T2 original.
		if E.DATOS[id].get("tier",0) != 2: continue
		s.datos.inventario[id] = 1
		E.aplicar(s.datos,s.equipo.gladiadores[1] if id=="4" else g,id)
	assert(s.guardar() and s.cargar(perfil))
	assert(s.progreso.valor("side_coleccionista") == 7 and s.progreso.cobrar("side_coleccionista"))
	g = s.equipo.gladiadores[0]
	var d: D = D.new(g,0,0)
	assert(is_equal_approx(d.proteccion,0.10) and is_equal_approx(d.bloqueo,0.06))
	var arena: Combate = Combate.new()
	root.add_child(arena)
	arena.iniciar(d,Rect2(0,0,1280,720))
	assert(arena.luchadores[0].costo_ataque == 24.0 and arena.luchadores[0].ia.bono_bloqueo == d.bloqueo)
	arena.free()
	assert(D.recompensa(1,1.0)==57 and D.recompensa(2,1.0)==66)
	assert(M.Gladiador.redondear(2.675,100)==2.67 and M.Gladiador.redondear(1.25,10)==1.2)
	for rango: int in 4:
		var sano: M.Gladiador = M.Gladiador.new()
		d = D.new(sano,0,rango)
		d.vida[0] = 48.0
		d.aplicar_salud(sano,0)
		assert(sano.hp_actual == 48 and sano.estado == "herido")
		d.vida[0] = 0
		d.aplicar_salud(sano,0)
		if rango < 2:
			assert(sano.hp_actual == 1 and sano.estado == "herido")
			d = D.new(sano,0,rango)
			d.vida[0] = 0
			d.aplicar_salud(sano,0.9)
			assert(sano.estado == "critico")
			d.aplicar_salud(sano,0)
		assert(sano.estado == "muerto" and sano.hp_actual == 0)
	g.hp_actual = 1
	g.estado = "herido"
	assert(s.jornada.curar(g) and not s.jornada.curar(g))
	assert(g.hp_actual == 1+int(g.hp*0.35) and g.dias_ocupado == 2)
	for i: int in 2:
		s.datos.evento_pendiente = -1
		s.jornada.avanzar()
	assert(g in s.jornada.aptos())
	assert(DirAccess.remove_absolute(root.get_node("SaveManager").ruta(perfil)) == OK)
	print("OK economía, misiones, equipo, XP, lesiones y Médico")
	quit(0)
