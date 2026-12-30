extends SceneTree

const M = preload("res://scripts/core/models.gd")
const D = preload("res://scripts/core/duelo.gd")
const H = preload("res://scripts/combat/habilidades.gd")
const F = preload("res://scripts/core/formacion.gd")
const Motor = preload("res://scripts/combat/combat_manager.gd")
const Luchador = preload("res://scripts/combat/fighter.gd")

func _initialize() -> void:
	probar.call_deferred()

func rutas(tipo: String) -> void:
	var equipo: M.Equipo = M.Equipo.new({"dinero":10000,"literas":3,"gladiadores":[{"tipo":tipo,"aprendidas":[]}]})
	var g: M.Gladiador = equipo.gladiadores[0]
	var f: F = F.new(equipo,{})
	g.arbol_talentos = {"fuerza":5,"resistencia":5,"agilidad":5,"tecnica":5}
	assert(f.contratar())
	var inicio: int = equipo.dinero
	var dias: int = 0
	var arbol: Array = H.arbol(tipo)
	assert(arbol.size()==16)
	for i: int in 16:
		var h: Array = arbol[i]
		if i>0 and F.tier(i)==1:
			assert(not f.iniciar(g,i+1) and not f.iniciar(g,i+3))
			g.aprendidas.append(h[0])
			g.aprendidas.append(arbol[i+3][0])
			assert(f.bloqueo(g,i+2)=="Falta T2A" and f.bloqueo(g,i+4)=="")
			g.aprendidas.erase(arbol[i+3][0])
			g.aprendidas.erase(h[0])
		if i>0 and F.etiqueta(i)=="T3A": assert(f.bloqueo(g,i+2)=="Falta T2B")
		assert(f.iniciar(g,i) and g.en_estudio==h[0])
		dias += g.dias_ocupado
		F.completar(g)
		g.ocupacion = "disponible"
		g.dias_ocupado = 0
		assert(not f.iniciar(g,i))
		var hab: H = H.new(tipo,["Prueba",100,10,10,10,5,5])
		hab.lista = [h]
		hab.escudo = true
		hab.arma = "tridente" if tipo=="Retiarius" else "lanza"
		match H.categoria(tipo,h):
			"Activa":
				var energia: H.Energia = H.Energia.new()
				assert(hab.elegir_activa(1,energia)==h[0])
				assert(energia.valor==100-H.coste(h[0]) and hab.enfriamientos[h[0]]>0)
			"Reactiva":
				assert(hab.reaccion(h[0]) and not hab.reaccion(h[0]))
			"Pasiva": assert(h[2]=="")
			"Insignia": assert(i==0)
	assert(inicio-equipo.dinero==4400 and dias==89)
	assert(g.aprendidas.size()==16 and g.equipadas().size()==7)
	var copia: M.Equipo = M.Equipo.new(equipo.serializar())
	assert(copia.gladiadores[0].aprendidas==g.aprendidas)
	assert(copia.gladiadores[0].equipadas()==g.equipadas())
	for legado: Array in H.heredadas(tipo):
		var antiguo: M.Gladiador = M.Gladiador.new({"tipo":tipo,"en_estudio":legado[0]})
		F.completar(antiguo)
		assert(antiguo.equipadas()==[legado])
		assert(antiguo.cambiar_habilidad(legado[0]) and antiguo.cambiar_habilidad(legado[0]))

func combate(tipo: String,nombres: Array) -> Motor:
	var g: M.Gladiador = M.Gladiador.new({"tipo":tipo,"aprendidas":nombres})
	var motor: Motor = Motor.new()
	root.add_child(motor)
	motor.iniciar(D.new(g,0,0,0),Rect2(0,0,1280,720))
	return motor

func probar() -> void:
	create_timer(20).timeout.connect(quit.bind(1))
	var unicas: Dictionary = {}
	for tipo: String in H.PLANES:
		rutas(tipo)
		for h: Array in H.arbol(tipo): unicas[h[0]] = true
	assert(unicas.size()==80)
	var m: Motor = combate("Thraex",["Corte profundo","Superviviente","Tolerancia al dolor"])
	var a: Luchador = m.luchadores[0]
	var b: Luchador = m.luchadores[1]
	a.position = Vector2(500,360)
	b.position = Vector2(580,360)
	b.maquina.cambiar(Luchador.Estado.RECUPERAR,1)
	m.duelo.actores[1][6] = 0
	await physics_frame
	await physics_frame
	m.avanzar(0.01)
	assert(a.habilidades.activa("Corte profundo"))
	a.maquina.cambiar(Luchador.Estado.GOLPEAR,0.1)
	m.resolver(a,b)
	assert(b.estados.activos.sangrado.nivel==2)
	a.estados.aplicar("vulnerabilidad")
	assert(is_equal_approx(a.estados.activos.vulnerabilidad.resta,2.6))
	m.duelo.recibir(0,1000,"golpe")
	assert(m.duelo.vida[0]==1)
	m.duelo.recibir(0,1,"golpe")
	assert(m.duelo.vencedor==1)
	m.free()
	m = combate("Retiarius",["Lanzamiento de red","Red envenenada"])
	a = m.luchadores[0]
	b = m.luchadores[1]
	assert(a.habilidades.elegir_activa(1,a.stamina)=="Lanzamiento de red")
	m.conectar(a,b,true,false)
	assert(b.estados.tiene("inmovilizacion"))
	m.fin_ataque(a)
	assert(a.habilidades.elegir_activa(1,a.stamina)=="Red envenenada")
	m.conectar(a,b,true,false)
	assert(b.estados.tiene("veneno") and b.estados.tiene("ralentizacion"))
	m.free()
	m = combate("Murmillo",["Represalia","Muro de escudos","Golpe de escudo"])
	a = m.luchadores[0]
	assert(a.habilidades.elegir_activa(1,a.stamina)=="")
	a.habilidades.contadores.BLOQUEOS = 1
	m.actualizar(a)
	assert(a.habilidades.activa("Represalia") and not a.habilidades.activa("Muro de escudos"))
	a.habilidades.contadores.BLOQUEOS = 2
	m.actualizar(a)
	assert(a.habilidades.activa("Muro de escudos"))
	m.free()
	print("OK 80 habilidades, 30 rutas, requisitos, costes, legado, redes, guardia y sangrado")
	quit(0)
