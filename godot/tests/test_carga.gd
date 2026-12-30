extends SceneTree

const M = preload("res://scripts/core/models.gd")
const D = preload("res://scripts/core/duelo.gd")
const Motor = preload("res://scripts/combat/combat_manager.gd")

func _initialize() -> void:
	create_timer(5).timeout.connect(quit.bind(1))
	probar.call_deferred()

func probar() -> void:
	var g: M.Gladiador = M.Gladiador.new({"tipo":"Murmillo"})
	g.fuerza = 10
	g.weapon = M.Weapon.new({"nombre":"Hacha de Pompeya","arquetipo":"hacha","peso":2})
	g.izquierda = M.Weapon.new({"nombre":"Daga Oxidada","arquetipo":"daga","peso":0.5})
	g.pierna_der = M.Armor.new({"peso":0.5})
	g.armor = M.Armor.new()
	for i: int in 5:
		g.armor.peso = [0,3,5,7,7.1][i]
		assert(g.grado_carga()==i)
		if i==4: break
		var m: Motor = Motor.new()
		root.add_child(m)
		var d: D = D.new(g,0,0,0)
		m.iniciar(d,Rect2(0,0,1160,400))
		var a: Motor.F = m.luchadores[0]
		assert(is_equal_approx(a.rapidez,(165+d.actores[0][4]*4)*[1.08,1.0,0.92,0.85][i]))
		assert(a.stamina.gastar(20))
		assert(is_equal_approx(a.stamina.valor,77 if i==3 else 80))
		a.stamina.valor = 0
		a.stamina.recuperar(1)
		assert(is_equal_approx(a.stamina.valor,32*[1.08,1.0,0.92,1.0][i]))
		m.free()
	g.fuerza = 20
	assert(g.grado_carga()==1)
	for id: String in D.Fisico.PIEZAS:
		assert(D.Fisico.proteccion(id)!="")
	print("OK carga por fuerza, dos manos, grebas, movilidad y resistencia")
	quit()
