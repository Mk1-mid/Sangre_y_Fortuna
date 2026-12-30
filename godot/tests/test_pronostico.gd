extends SceneTree

const P=preload("res://scripts/core/pronostico.gd")
const J=P.J
const M=P.M
const L=P.T.L
var casos: int=0

func _initialize() -> void:
	create_timer(90).timeout.connect(quit.bind(1))
	probar.call_deferred()

func verificar(tipo: String,nivel: int,rama: int,hambre: bool,interrumpir: bool=false) -> void:
	var e: M.Equipo=M.Equipo.new({"dinero":0 if tipo=="triaje" else 500,"raciones":0 if hambre else 50})
	var g: M.Gladiador=M.Gladiador.new({"nombre":"Livia","tipo":"Thraex","hp_actual":3,"estado":"critico"})
	g.salud=L.Salud.new({"puntos":{"torso":85,"brazo_der":91,"pierna_izq":40,"cabeza":75,"brazo_izq":31}})
	if tipo=="campana": g.salud=L.Salud.new({"puntos":{"cabeza":34,"torso":38}})
	if interrumpir: e.instalaciones={"granja":{"nivel":1}}
	e.gladiadores.append(g)
	var j: J=J.new(e,{"dia":17,"facilities":{"medico_nivel":nivel},"personal":{"medico":{"rama_medica":rama,"afinidad":65,"nombre":"Marco","nivel":2,"especialidad":"Vendas reforzadas"}}})
	var zona: String="brazo_der" if tipo in ["rehab","cirugia"] else ""
	var antes: String=JSON.stringify([e.serializar(),j.d])
	seed(387)
	var azar: int=randi()
	seed(387)
	var a: Dictionary=P.calcular(j,g,tipo,zona)
	assert(not a.is_empty() and randi()==azar and antes==JSON.stringify([e.serializar(),j.d]))
	var oro: int=e.dinero
	if tipo=="triaje": assert(j.auxilio.triaje(g))
	elif tipo not in ["reposo","hambre"]: assert(j.tratamientos.ingresar(g,tipo,zona))
	assert(oro-e.dinero==a.coste)
	var estancia: int=0
	var baja: int=0
	while g.ocupacion=="medico" or g.salud.baja():
		assert(j.d.dia<49)
		if g.ocupacion=="medico":
			estancia+=1
			var actual: Dictionary=P.calcular(j,g,"actual")
			assert(actual.vuelta==a.vuelta and actual.alta==a.alta)
		if g.salud.baja(): baja+=1
		j.avanzar()
		j.d.evento_pendiente=-1
	assert(a.suspendido==interrumpir and a.hp==g.hp_actual and a.trauma==g.salud.puntos)
	assert(a.vuelta==j.d.dia and a.alta==17+estancia and a.fin_baja==17+baja)
	casos+=1

func foto(nombre: String) -> void:
	for frame: int in 5: await process_frame
	if "--captura" in OS.get_cmdline_user_args():
		await create_timer(0.35).timeout
		await RenderingServer.frame_post_draw
		assert(root.get_texture().get_image().save_png("res://.godot/"+nombre+str(root.size.x)+".png")==OK)

func probar() -> void:
	for nivel: int in range(1,6):
		for rama: int in 6:
			for hambre: bool in [false,true]:
				for tipo: String in P.T.NOMBRES:
					if P.T.NIVEL[tipo]<=nivel: verificar(tipo,nivel,rama,hambre)
				verificar("hambre" if hambre else "reposo",nivel,rama,hambre)
				verificar("triaje",nivel,rama,hambre)
	verificar("triaje",1,0,true,true)
	var s: Variant=root.get_node("GameState")
	var e: M.Equipo=M.Equipo.new({"dinero":1000})
	for nombre: String in ["Ferox","Velox","Cassius","Titus","Magnus","Cayo"]:
		var i: int=e.gladiadores.size()
		var g: M.Gladiador=M.Gladiador.new({"nombre":nombre,"tipo":["Murmillo","Retiarius","Thraex","Secutor","Hoplomachus","Murmillo"][i],"hp_actual":24,"estado":"herido"})
		g.salud=L.Salud.new({"puntos":{"cabeza":32,"torso":62,"brazo_der":91,"pierna_izq":55}})
		e.gladiadores.append(g)
	s.perfil="Casa Aurelia"
	s.asignar(e,{"dia":18,"facilities":{"medico_nivel":5}})
	const Equipo=preload("res://scripts/core/equipamiento.gd")
	for i: int in 5:
		var id: String=["35","33","22","34","35"][i]
		Equipo.aplicar({"inventario":{id:1}},e.gladiadores[i],id,false)
		assert(e.gladiadores[i].casco!=null)
		assert(s.jornada.curar(e.gladiadores[i]))
	var hub: Variant=load("res://scenes/ui/main_hub.tscn").instantiate()
	root.add_child(hub)
	for ancho: int in [1280,1600,1920]:
		root.size=Vector2i(ancho,900 if ancho==1600 else 720)
		root.content_scale_size=root.size
		hub.paciente_abierto=-1
		hub.mostrar(0,-5)
		await foto("hospital")
		var sala: Control=hub.centro.find_child("Valetudinarium",true,false)
		assert(sala.camas.size()==5 and sala.actores.size()==5)
		var toque: InputEventMouseButton=InputEventMouseButton.new()
		toque.pressed=true
		toque.button_index=MOUSE_BUTTON_LEFT
		toque.position=sala.camas[2].get_center()
		sala._gui_input(toque)
		await foto("pronostico")
		assert(hub.paciente_abierto==2 and hub.centro.get_combined_minimum_size().x<=ancho-32)
		hub.alternar_terapias(5)
		await foto("comparar")
		assert(hub.centro.get_combined_minimum_size().x<=ancho-32)
		for b: Button in hub.centro.find_children("*","Button",true,false): assert(b.size.y>=56)
	for nivel: int in range(1,6):
		s.datos.facilities.medico_nivel=nivel
		hub.paciente_abierto=-1
		hub.mostrar(0,-5)
		await process_frame
		var heredada: Control=hub.centro.find_child("Valetudinarium",true,false)
		assert(heredada.camas.size()==5 and heredada.actores.size()==5)
	for i: int in 5:
		e.gladiadores[i].ocupacion="disponible"
		e.gladiadores[i].dias_ocupado=0
	for nivel: int in range(1,6):
		s.datos.facilities.medico_nivel=nivel
		hub.mostrar(0,-5)
		await process_frame
		var vacia: Control=hub.centro.find_child("Valetudinarium",true,false)
		assert(vacia.camas.size()==nivel and vacia.actores.is_empty())
	hub.free()
	print("OK pronóstico exacto ",casos," casos · tres formatos y selección de camilla")
	quit()
