extends SceneTree

const D = preload("res://scripts/core/duelo.gd")
const M = D.M
const E = preload("res://scripts/core/equipamiento.gd")
const Motor = preload("res://scripts/combat/combat_manager.gd")

func _initialize() -> void:
	create_timer(25).timeout.connect(quit.bind(1))
	probar.call_deferred()

func lesionar(m: Motor,zona: String,valor: float) -> void:
	var t: D.Trauma = m.duelo.traumas[0]
	t.puntos[zona] = valor
	t.ultima = zona
	t.mezcla = Vector3i(100,0,0)
	m.resolver_lesion(m.luchadores[0],{})

func probar() -> void:
	var l: D.Lesiones = D.Lesiones.new()
	var t: D.Trauma = D.Trauma.new()
	for n: int in 5:
		var umbral: int = [0,20,40,60,85][n]
		if n>0: assert(l.grado(umbral-0.01)==n-1)
		for zona: String in t.puntos: t.puntos[zona]=umbral
		l.actualizar(t)
		for zona: String in t.puntos: assert(l.grados[zona]==n)
		assert(is_equal_approx(l.critico,[1,0.97,0.92,0.85,0.75][n]))
		assert(is_equal_approx(l.esquiva,[1,0.94,0.83,0.66,0.60][n]))
		assert(is_equal_approx(l.movilidad,[1,0.94,0.86,0.74,0.65][n]))
		assert(is_equal_approx(l.regeneracion,[1,0.95,0.90,0.82,0.75][n]))
		assert(l.bloqueo==[1,0.95,0.88,0.75,0][n])
		assert(l.dano(false)==[1,0.97,0.93,0.88,0][n])
		assert(l.dano(true)==[1,0.95,0.90,0.80,0][n])
	assert(l.coste(true,0.2)==1.25)
	var azar: RandomNumberGenerator = RandomNumberGenerator.new()
	var clave: int = 0
	while true:
		azar.seed = clave
		if azar.randf()<0.15: break
		clave+=1
	for i: int in 3:
		var estado: String = ["sangrado","vulnerabilidad","aturdimiento"][i]
		for repetido: bool in [false,true]:
			var e: D.Estados = D.Estados.new()
			l = D.Lesiones.new()
			t = D.Trauma.new()
			t.ultima="torso"
			t.puntos.torso=60
			t.mezcla=Vector3i.ZERO
			t.mezcla[i]=100
			if repetido: e.aplicar(estado)
			azar.seed=clave
			l.resolver(t,e,{},azar)
			t.puntos.torso=90
			l.resolver(t,e,{},azar)
			assert(e.aplicaciones.get(estado,0)==1)
	for n: int in 6:
		var manos: D.Manos = D.Manos.new()
		l.grados.brazo_der=4
		assert(manos.actualizar(l,"13",true,n))
		assert(is_equal_approx(manos.eficacia,0.65+0.05*n))
		assert(manos.recargo==[0.20,0.17,0.14,0.10,0.05,0][n])
	var s: Variant = root.get_node("GameState")
	var nombre: String = "lesiones_%d"%Time.get_ticks_usec()
	assert(s.nueva(nombre,preload("res://tests/plantilla.gd").DUELO))
	for par: Array in [["2",""],["8",""],["3","19"],["13","1"]]:
		var g: M.Gladiador = M.Gladiador.new({"tipo":"Hoplomachus" if par[0]=="2" else "Murmillo","fuerza":50})
		if par[0]=="13": g=s.equipo.gladiadores[0]
		var inv: Dictionary = {"inventario":{"1":1,"2":1,"3":1,"8":1,"13":1,"19":1}}
		E.aplicar(inv,g,par[0])
		if par[1]!="": E.aplicar(inv,g,par[1],false,par[1]=="1")
		assert(g.weapon and inv.inventario[par[0]]==0)
		g.dominio.ambidestreza=20
		var d: D = D.new(g,0,3,0)
		var m: Motor = Motor.new()
		root.add_child(m)
		m.iniciar(d,Rect2(0,0,1160,400))
		var f: Motor.F = m.luchadores[0]
		var alcance: float = f.alcance
		lesionar(m,"cabeza",60)
		assert(is_equal_approx(f.estados.activos.aturdimiento.resta,0.35))
		f.estados.activos.clear()
		if par[0]=="8":
			# Un contacto de la Arena cruza el umbral y descarta el hacha bimanual.
			d.traumas[0].puntos.brazo_der=84.99
			d.actores[0][6]=0
			d.actores[1][5]=0
			var semilla: int = 0
			while true:
				d.anatomia.azar.seed=semilla
				if d.anatomia.elegir("espada_corta")=="brazo_der": break
				semilla+=1
			d.anatomia.azar.seed=semilla
			m.contacto(m.luchadores[1],f,false)
			assert(f.lesiones.grados.brazo_der==4)
		else:
			lesionar(m,"brazo_izq" if par[0]=="2" else "brazo_der",85)
		if par[0]=="2":
			assert(is_equal_approx(f.alcance*1.05,alcance) and not f.manos.izquierda)
		else:
			assert(f.ataque_impedido() and not f.permite_guardia())
			m.avanzar(0)
			assert(f.manos.espera==0.6)
			for paso: int in 36: f.decidir(1.0/60,m.luchadores[1],m.limites)
			assert(f.manos.espera==0 and not f.ataque_impedido())
		if par[0]=="8": assert(f.tipo_arma=="desarmado" and f.alcance==52)
		if par[0]=="3":
			assert(g.escudo and not f.habilidades.escudo and f.modelo=="3")
			d.actores[0][6]=0
			d.actores[1][5]=0
			d.actores[1][2]=50
			var sin: Array = d.actores[0].duplicate()
			sin[3]-=g.escudo.defense
			seed(44)
			var golpe: Dictionary = D.Calculo.resolver(d.actores[1],sin)
			var factor: float = D.Fisico.factor(D.Fisico.perfil("","Murmillo"),D.Fisico.resistencia({}))
			var vida: float = d.vida[0]
			seed(44)
			d.impactar(1)
			assert(is_equal_approx(vida-d.vida[0],golpe.dano*factor))
		if par[0]=="13":
			assert(f.modelo=="1" and f.secundaria==null and f.alcance==f.ALCANCES.daga)
			assert(is_equal_approx(f.costo_ataque,19))
			d.actores[1][6]=0
			d.actores[1][3]=0
			d.actores[0][5]=0
			seed(333)
			randf()
			var esperado: float = int(d.actores[0][2]*d.proporcion_izquierda*randf_range(0.8,1.2))*0.9*d.factor_izquierda
			seed(333)
			var antes: float = d.vida[1]
			d.impactar(0)
			assert(is_equal_approx(antes-d.vida[1],esperado))
			lesionar(m,"brazo_izq",85)
			assert(d.terminado() and d.vencedor==1 and d.vida[0]>0 and not d.victoria_jugador())
			s.duelo=d
			var oro: int = s.equipo.dinero
			assert(s.finalizar()!="" and s.equipo.dinero==oro and g.combates_perdidos==1)
			assert(s.cargar(nombre))
			g=s.equipo.gladiadores[0]
			assert(g.hp_actual>0 and g.weapon.arquetipo=="hacha" and g.izquierda.arquetipo=="daga")
		m.free()
	assert(DirAccess.remove_absolute(root.get_node("SaveManager").ruta(nombre))==OK)
	print("OK lesiones, estados únicos, manos, desarmado, derrota técnica y equipo persistente")
	quit()
