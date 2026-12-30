extends SceneTree

const D = preload("res://scripts/core/duelo.gd")
const M = D.M
const J = preload("res://scripts/core/jornada.gd")
const P = preload("res://scripts/core/personal.gd")
const Esp = P.Esp
const L = D.Lesiones

func _initialize() -> void:
	create_timer(20).timeout.connect(quit.bind(1))
	probar.call_deferred()

func pasar(j: J) -> void:
	j.d.evento_pendiente=-1
	j.avanzar()
	j.d.evento_pendiente=-1

func probar() -> void:
	var s: Variant=root.get_node("GameState")
	var perfil: String="medicina_%d"%Time.get_ticks_usec()
	assert(s.nueva(perfil,preload("res://tests/plantilla.gd").DUELO))
	var j: J=s.jornada
	var g: M.Gladiador=j.e.gladiadores[0]
	var p: P=j.formacion.personal
	var antiguo: Dictionary={"nombre":"Marcus","especialidad":P.MEDICINA[1],"nivel":2,"afinidad":70}
	p.activos.medico=antiguo
	var oro: int=j.e.dinero
	assert(s.guardar() and s.cargar(perfil))
	j=s.jornada
	p=j.formacion.personal
	var rama: int=p.activos.medico.rama_medica
	assert(j.e.dinero==oro and p.activos.medico.afinidad==70 and p.activos.medico.especialidad==P.MEDICINA[1])
	assert(s.guardar() and s.cargar(perfil))
	j=s.jornada
	p=j.formacion.personal
	assert(p.activos.medico.rama_medica==rama)
	g=j.e.gladiadores[0]
	var c: Dictionary=p.activos.medico
	var distintos: Dictionary={}
	for dia: int in range(1,37,3):
		j.d.dia=dia
		for oferta: Dictionary in p.candidatos("medico"): distintos[oferta.rama_medica]=true
	assert(distintos.size()==6)
	j.d.dia=1
	for id: int in 6:
		c.rama_medica=id
		for n: int in 3:
			c.nivel=n
			c.afinidad=69
			assert(Esp.valor(c,id)==Esp.VALORES[id][n])
			assert(p.afinidad("medico",1))
			assert(Esp.valor(c,id)==Esp.VALORES[id][n]+Esp.VALORES[id][3])
		var salud: L.Salud=L.Salud.new({"puntos":{"torso":90,"brazo_der":80,"cabeza":80,"pierna_izq":35}})
		j.tratamientos.recuperar(salud,"curacion","")
		g.fatiga=70
		p.alta(g)
		assert(g.bono_medico==-8)
		match id:
			0: assert(salud.puntos.brazo_der==48 and salud.puntos.torso==70)
			1: assert(salud.puntos.torso==62 and salud.puntos.pierna_izq==15)
			2:
				assert(salud.puntos.cabeza==46)
				var d: D=D.new(g,0,0,0)
				var t: D.Trauma=d.traumas[0]
				t.ultima="cabeza"
				t.puntos.cabeza=70
				t.mezcla=Vector3i(0,0,100)
				d.lesiones[0].resolver(t,d.estados[0],{},RandomNumberGenerator.new())
				assert(is_equal_approx(d.estados[0].activos.aturdimiento.resta,0.35*0.75))
				var otro: D=D.new(g,0,0,0)
				assert(otro.estados[0].aplicar("aturdimiento","Habilidad"))
				assert(otro.estados[0].activos.aturdimiento.resta==0.45)
			3:
				var estado: D.Estados=D.new(g,0,0,0).estados[0]
				assert(estado.aplicar("veneno") and is_equal_approx(estado.activos.veneno.resta,3.6))
				assert(estado.aplicar("sangrado") and estado.activos.sangrado.resta==5)
				g.hp_actual=1
				assert(j.curar(g) and g.hp_actual==1+floori(g.hp*0.49))
				pasar(j)
				pasar(j)
			4:
				assert(g.fatiga==45 and salud.puntos.pierna_izq==7)
			5:
				g.hp_actual=1
				oro=j.e.dinero
				g.salud.puntos.cabeza=18
				assert(j.tratamientos.ingresar(g,"campana") and g.hp_actual==1+floori(g.hp*0.50))
				pasar(j)
				assert(j.e.dinero==oro-25 and g.libre() and g.salud.puntos.cabeza==13)
	p.activos.erase("medico")
	g.salud=L.Salud.new({"puntos":{"brazo_der":90,"torso":80}})
	assert(not j.tratamientos.ingresar(g,"campana") and not j.tratamientos.ingresar(g,"rehab","torso"))
	j.d.facilities.medico_nivel=2
	oro=j.e.dinero
	assert(not j.tratamientos.ingresar(g,"cirugia","torso") and not j.tratamientos.ingresar(g,"rehab","cabeza"))
	assert(j.tratamientos.ingresar(g,"rehab","brazo_der") and j.e.dinero==oro-50)
	assert(j.tratamientos.dias_baja(g)==2 and g.dias_ocupado==2)
	pasar(j)
	assert(g.salud.puntos.brazo_der==52 and g.salud.puntos.torso==57)
	pasar(j)
	assert(g.apto())
	g.salud=L.Salud.new({"puntos":{"brazo_der":91,"torso":90}})
	j.d.facilities.medico_nivel=3
	assert(not j.tratamientos.ingresar(g,"integral"))
	var hub: Variant=load("res://scenes/ui/main_hub.tscn").instantiate()
	root.add_child(hub)
	hub.paciente_abierto=0
	for ancho: int in [1280,1600,1920]:
		root.size=Vector2i(ancho,900 if ancho==1600 else 720)
		root.content_scale_size=root.size
		hub.mostrar(0,-5)
		for i: int in 4: await process_frame
		assert(hub.centro.get_combined_minimum_size().x<=ancho-32)
	oro=j.e.dinero
	for b: Button in hub.centro.find_children("*","Button",true,false):
		if b.text=="Ingresar · 90 oro":
			var selector: OptionButton=b.get_parent().get_child(1)
			for i: int in selector.item_count:
				if selector.get_item_metadata(i)=="brazo_der": selector.select(i)
			b.pressed.emit()
			break
	hub.free()
	assert(j.e.dinero==oro-90 and g.zona_medica=="brazo_der")
	assert(s.guardar() and s.cargar(perfil))
	j=s.jornada
	g=j.e.gladiadores[0]
	assert(g.zona_medica=="brazo_der")
	var ficha: Variant=load("res://scenes/ui/main_hub.tscn").instantiate()
	root.add_child(ficha)
	ficha.ver(0,-11)
	await process_frame
	var separado: bool=false
	for etiqueta: Label in ficha.centro.find_children("*","Label",true,false):
		if "Tratamiento restante 2 d" in etiqueta.text and "Baja por trauma ≈ 2 d" in etiqueta.text: separado=true
	assert(separado)
	ficha.free()
	pasar(j)
	assert(g.salud.puntos.brazo_der==40 and g.salud.baja() and g.salud.puntos.torso==64)
	pasar(j)
	assert(g.apto() and g.zona_medica.is_empty())
	j.d.facilities.medico_nivel=4
	oro=j.e.dinero
	g.hp_actual=1
	assert(j.tratamientos.ingresar(g,"integral") and g.hp_actual==g.hp and j.e.dinero==oro-120)
	pasar(j)
	pasar(j)
	g.fatiga=100
	pasar(j)
	assert(g.fatiga==20 and g.libre())
	g.proteccion_medica=-40
	s.duelo=D.new(g,0,0,0)
	s.duelo.vida[1]=0
	assert(s.finalizar()!="" and g.proteccion_medica==0)
	assert(DirAccess.remove_absolute(root.get_node("SaveManager").ruta(perfil))==OK)
	print("OK seis especialidades, afinidad, protección, ingresos, zonas, UI y guardado")
	quit()
