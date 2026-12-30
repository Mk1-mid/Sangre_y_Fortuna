extends SceneTree

const D = preload("res://scripts/core/duelo.gd")
const M = preload("res://scripts/core/models.gd")
const E = preload("res://scripts/core/equipamiento.gd")
const Motor = preload("res://scripts/combat/combat_manager.gd")
const A = D.Anatomia
const T = D.Trauma

func _initialize() -> void:
	create_timer(15).timeout.connect(quit.bind(1))
	probar.call_deferred()

func probar() -> void:
	var a: A = A.new()
	a.azar.seed = 312
	seed(50)
	var esperado: int = randi()
	seed(50)
	for familia: String in A.PERFILES:
		var cuenta: Array[int] = [0,0,0,0,0,0]
		for i: int in 10000: cuenta[A.ZONAS.find(a.elegir(familia))]+=1
		for i: int in 6: assert(absi(cuenta[i]-100*A.PERFILES[familia][i])<200)
	for etiqueta: String in A.DIRIGIDOS:
		var aciertos: int = 0
		for i: int in 10000:
			if a.elegir("lanza",etiqueta) in A.DIRIGIDOS[etiqueta][1]: aciertos+=1
		assert(absi(aciertos-100*A.DIRIGIDOS[etiqueta][0])<200)
	assert(randi()==esperado)
	var t: T = T.new()
	var c: Vector3i = Vector3i(100,0,0)
	var inicial: float = 100*pow(0.4,2.5)
	assert(is_equal_approx(t.aplicar("brazo_der",100,100,c,"",0),inicial))
	assert(is_equal_approx(t.aplicar("brazo_der",100,100,c,"",0.5),100*pow(0.5,2.5)-inicial))
	assert(t.aplicar("brazo_der",100,100,c,"",0.99)==0)
	assert(is_equal_approx(t.aplicar("brazo_izq",100,100,c,"",0.99),inicial))
	assert(t.aplicar("brazo_der",100,100,c,"",1.0)==40)
	assert(t.aplicar("brazo_der",100,100,c,"",2.0)==40)
	assert(t.aplicar("brazo_der",100,100,c,"",2.1)<=10)
	assert(t.puntos.brazo_der==100)
	assert(is_equal_approx(t.aplicar("pierna_der",10,100,c,"Rígida",2),100*pow(0.15,2.5)))
	assert(is_equal_approx(t.aplicar("pierna_izq",10,100,Vector3i(0,100,0),"Malla",2),100*pow(0.2337,2.5)))
	assert(is_equal_approx(t.aplicar("torso",10,100,Vector3i(0,0,100),"Cuero",2),100*pow(0.166175,2.5)))
	var g: M.Gladiador = M.Gladiador.new({"tipo":"Murmillo","defense":0,"hp":200,"hp_actual":200})
	var sin: D = D.new(g,0,0,0)
	E.aplicar({"inventario":{"80":1}},g,"80")
	var con: D = D.new(g,0,0,0)
	assert(con.defensa_local=={"brazo_der":9.0})
	assert(con.actores[0][3]==sin.actores[0][3])
	for d: D in [sin,con]:
		assert(d.traumas[0].puntos.size()==6)
		d.recibir(0,1,"veneno")
		d.recibir(0,1,"sangrado")
		d.actores[0][6]=100
		d.impactar(1)
		assert(d.traumas[0].ultima=="")
		d.actores[0][6]=0
		d.actores[1][2]=40
		d.actores[1][5]=0
	for zona: String in A.ZONAS:
		var semilla: int = 0
		while true:
			a.azar.seed=semilla
			if a.elegir("espada_corta")==zona: break
			semilla+=1
		var danos: Array[float] = []
		for d: D in [sin,con]:
			d.anatomia.azar.seed=semilla
			d.vida[0]=200
			seed(123)
			d.impactar(1)
			assert(d.traumas[0].ultima==zona)
			danos.append(200-d.vida[0])
		assert(is_equal_approx(danos[0]-danos[1],4.5*con.factores[1] if zona=="brazo_der" else 0.0))
	var motor: Motor = Motor.new()
	root.add_child(motor)
	motor.iniciar(con,Rect2(0,0,1160,400))
	var rival: Motor.F = motor.luchadores[1]
	rival.frente=Vector2.LEFT
	rival.maquina.cambiar(Motor.F.Estado.GUARDIA,1)
	motor.contacto(motor.luchadores[0],rival,false)
	assert(con.traumas[1].ultima=="")
	motor.avanzar(0)
	assert(con.reloj==0)
	motor.avanzar(0.02)
	assert(is_equal_approx(con.reloj,0.02))
	print("OK anatomía, 180000 selecciones, defensa local, ventana, evasión, guardia y pulsos")
	quit()
