extends SceneTree

const M = preload("res://scripts/core/models.gd")
const E = preload("res://scripts/core/equipamiento.gd")
const D = preload("res://scripts/core/duelo.gd")
const Motor = preload("res://scripts/combat/combat_manager.gd")
const Arte = preload("res://scenes/arena/legionario.gd")

func _initialize() -> void:
	probar.call_deferred()

func probar() -> void:
	create_timer(15).timeout.connect(quit.bind(1))
	for par: Array in [["Murmillo","13","13"],["Thraex","1","1"],["Secutor","3","1"],["Retiarius","4","1"]]:
		var g: M.Gladiador = M.Gladiador.new({"tipo":par[0]})
		var datos: Dictionary = {"inventario":{"1":2,"3":1,"4":1,"8":1,"13":2,"19":1}}
		E.aplicar(datos,g,par[1])
		var atq: float = g.ataque_total()
		E.aplicar(datos,g,par[2],false,true)
		assert(g.izquierda and g.ataque_total()==atq)
		g.izquierda.nivel_mejora = 2
		g = M.Gladiador.new(JSON.parse_string(JSON.stringify(g.serializar())))
		assert(g.izquierda.nivel_mejora==2 and not g.escudo)
		var sprite: Arte = Arte.new()
		sprite.preparar(g.tipo,false)
		sprite.atuendo = E.apariencia(g)
		sprite.posar("idle",0,g.weapon.arquetipo,124,Vector2.RIGHT)
		assert(sprite.izquierda.visible and sprite.izquierda.texture and not sprite.escudo.visible)
		sprite.free()
		if par[0]=="Murmillo":
			E.aplicar(datos,g,"19")
			assert(not g.izquierda and g.escudo and datos.inventario["13"]==1)
			E.aplicar(datos,g,"13",false,true)
			assert(not g.escudo and g.izquierda.nivel_mejora==2)
			E.aplicar(datos,g,"8")
			assert(not g.izquierda and datos.inventario["13"]==2)
			assert(E.bloqueo(g,"1",true)!="" and E.bloqueo(g,"19")!="")
		if par[0]=="Retiarius": await golpe(g)
	var h: M.Gladiador = M.Gladiador.new({"tipo":"Hoplomachus"})
	var inv: Dictionary = {"inventario":{"2":1,"19":1,"1":1}}
	E.aplicar(inv,h,"2")
	assert(E.versatil(h))
	var m: Motor = Motor.new()
	root.add_child(m)
	m.iniciar(D.new(h,0,0,1),Rect2(0,0,1160,400))
	assert(is_equal_approx(m.luchadores[0].alcance,194*1.05))
	m.free()
	E.aplicar(inv,h,"19")
	assert(h.escudo and not E.versatil(h))
	E.aplicar(inv,h,"1",false,true)
	assert(h.izquierda and not E.versatil(h))
	E.aplicar(inv,h,"1",true,true)
	assert(E.versatil(h))
	await partida()
	print("OK manos duales, reservas, versátil, alcance, daño y recarga")
	quit()

func partida() -> void:
	var s: Variant = root.get_node("GameState")
	var perfil: String = "dual_%d" % Time.get_ticks_usec()
	assert(s.nueva(perfil,preload("res://tests/plantilla.gd").DUELO))
	s.datos.inventario = {"13":2}
	var g: M.Gladiador = s.equipo.gladiadores[0]
	E.aplicar(s.datos,g,"13")
	E.aplicar(s.datos,g,"13",false,true)
	assert(s.guardar() and s.cargar(perfil))
	g = s.equipo.gladiadores[0]
	assert(g.weapon.arquetipo=="hacha" and g.izquierda.arquetipo=="hacha")
	assert(DirAccess.remove_absolute(root.get_node("SaveManager").ruta(perfil))==OK)
	seed(875)
	var m: Motor = Motor.new()
	root.add_child(m)
	m.iniciar(D.new(g,0,0,0),Rect2(0,0,1160,400))
	var hubo_golpe: bool = false
	for paso: int in 3600:
		await physics_frame
		m.avanzar(1.0/60)
		if m.luchadores[0].gesto_izq>0: hubo_golpe = true
		if m.duelo.terminado(): break
	assert(hubo_golpe and m.duelo.terminado())
	m.free()

func golpe(g: M.Gladiador) -> void:
	var m: Motor = Motor.new()
	root.add_child(m)
	var d: D = D.new(g,0,0,0)
	m.iniciar(d,Rect2(0,0,1160,400))
	var a: Motor.F = m.luchadores[0]
	var b: Motor.F = m.luchadores[1]
	a.ventana_izq = 0.4
	b.position = a.position+Vector2(155,0)
	await physics_frame
	await physics_frame
	m.probar_izquierda(a,b)
	assert(a.recarga_izq==0 and a.stamina.valor==100)
	b.position = a.position+Vector2(85,0)
	await physics_frame
	await physics_frame
	d.actores[1][6] = 0
	d.actores[0][5] = 0
	d.actores[1][3] = 0
	var hp: float = d.vida[1]
	seed(12)
	randf()
	var esperado: float = maxf(1,int(d.actores[0][2]*d.proporcion_izquierda*randf_range(0.8,1.2)))*0.55
	esperado *= 0.965 # Daga contra protección rígida del Murmillo.
	seed(12)
	m.probar_izquierda(a,b)
	assert(is_equal_approx(hp-d.vida[1],esperado))
	assert("Mano izquierda" in m.bonos_golpe)
	assert(is_equal_approx(a.stamina.valor,100-19*0.65))
	a.ventana_izq = 0.4
	m.avanzar(0)
	m.probar_izquierda(a,b)
	assert(a.recarga_izq==1.4 and is_equal_approx(hp-d.vida[1],esperado))
	m.free()
