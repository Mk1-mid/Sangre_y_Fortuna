extends SceneTree

const B=preload("res://scripts/core/memorial.gd")
const L=preload("res://scripts/core/legado.gd")
const R=preload("res://scripts/core/reliquias.gd")

func _initialize() -> void:
	create_timer(60).timeout.connect(quit.bind(1))
	probar.call_deferred()

func probar() -> void:
	var s: Variant=root.get_node("GameState")
	var perfil: String="atrio_%d"%Time.get_ticks_usec()
	assert(s.nueva(perfil,preload("res://tests/plantilla.gd").DUELO))
	var g: B.M.Gladiador=s.equipo.gladiadores[0]
	var tutor: Dictionary={"uid":"GLD-000320","nombre":"Magnus"}
	s.equipo.literas=3
	tutor.merge({"especialidad":"Ofensiva","nivel":1,"afinidad":60})
	s.datos.personal.doctore=tutor
	s.datos.doctore.contratado=true
	g.arbol_talentos={"fuerza":1,"resistencia":1}
	assert(s.jornada.formacion.iniciar(g,0))
	assert(not g.carrera.has("maestros"))
	assert(s.cerrar_dia(false) and s.cargar(perfil))
	s.datos.evento_pendiente=-1
	assert(s.cerrar_dia(false) and s.cargar(perfil))
	g=s.equipo.gladiadores[0]
	assert(g.aprendidas==["Furia Desatada"])
	assert(g.carrera.maestros.has(tutor.uid))
	var arma: B.M.Weapon=B.M.Weapon.new({"nombre":"Falx Dacia"})
	R.preparar(arma,"101","Magnus","GLD-000501")
	R.preparar(arma,"101",g.nombre,g.uid)
	L.heredar(g,arma,5)
	assert(g.carrera.maestros[tutor.uid].herencias.is_empty())
	R.preparar(arma,"101","Magnus",tutor.uid)
	R.preparar(arma,"101",g.nombre,g.uid)
	L.heredar(g,arma,6)
	L.heredar(g,arma,7)
	assert(g.carrera.maestros[tutor.uid].herencias[arma.nombre]==6)
	s.datos.evento_pendiente=-1
	s.duelo=s.Duelo.new(g,0,0,1)
	s.duelo.vida[1]=0
	assert(s.finalizar()!="" and s.cargar(perfil))
	g=s.equipo.gladiadores[0]
	assert(g.carrera.actas[0][1].begins_with("Primera victoria"))
	assert(not s.datos.fin_arena)
	g=s.equipo.gladiadores[0]
	var f: Dictionary=g.serializar()
	f.carrera.hitos={"viejo":true}
	f.salud={"historial":[{"dia":32,"gravedad":4,"zona":"torso","rival":"Thraex"}],"expediente":{"ingresos":[{"inicio":33,"tipo":"cirugia","zona":"torso","alta":35,"estado":"alta","medicos":[],"estancia":2,"oro":90,"baja":2}],"narrativa":{"marcas":[{"zona":"torso"}]}}}
	assert(B.C.leer(f).has([33,"Cirugía · Torso"]))
	f.carrera.apodos={"transferencia":22}
	f.carrera.favorito="transferencia"
	f.carrera.rudis=[{"dia":145,"decision":"libertad"}]
	f.carrera.prestigio=100
	f.carrera.libertad=145
	f.carrera.reliquias=[arma.nombre]
	f.carrera.actas=[[12,"Primera victoria contra Secutor"],[44,"Encadenó 5 victorias"]]
	f.combates_ganados=45
	f.combates_perdidos=7
	f.combates_totales=52
	f.retiro_dia=145
	f.motivo_retiro="libertad"
	f.procedencia="Capua"
	var e: B.M.Equipo=s.equipo
	assert(B.new(e).etapa==0)
	for i: int in 500:
		var ficha: Dictionary=f.duplicate(true)
		ficha.id_gladiador="GLD-%06d"%(i+3)
		e.retirados.append(ficha)
		if i+1 in [1,3,5,10,20,40]: assert(B.new(e).etapa==[1,3,5,10,20,40].find(i+1)+1)
	e.gladiadores[0].estado="muerto"
	e.retirados[317].carrera.nombramiento=146
	e.retirados[317].nombre="Magnus"
	e.retirados[317].carrera.erase("maestros")
	var inicio: int=Time.get_ticks_usec()
	var archivo: B=B.new(e)
	assert(archivo.total==501 and archivo.salas[3].size()==1 and archivo.salas[4].size()==500)
	assert(archivo.discipulos[tutor.uid].size()==500)
	assert(B.C.leer(f)[2][0]==6)
	assert(B.C.leer({"carrera":{"hitos":{}}}).is_empty())
	print("Índice de 501 placas en ",Time.get_ticks_usec()-inicio," us")
	s.datos.dia=160
	var hub: Variant=load("res://scenes/ui/main_hub.tscn").instantiate()
	root.add_child(hub)
	for ancho: int in [1280,1600]:
		root.size=Vector2i(ancho,ancho*9/16)
		root.content_scale_size=root.size
		hub.ver(0,-17)
		var panel: Variant=hub.centro.get_child(0)
		for i: int in [0,2,3,4,5,1]:
			panel.ver(i,499 if i==1 else 0)
			for paso: int in 3: await process_frame
			assert(hub.centro.get_combined_minimum_size().x<=ancho-32)
		assert(panel.patio.centros.size()>0)
		var click: InputEventMouseButton=InputEventMouseButton.new()
		click.pressed=true
		click.button_index=MOUSE_BUTTON_LEFT
		click.position=Vector2(panel.patio.centros[0],40)
		var primero: int=panel.patio.inicio
		panel.patio._gui_input(click)
		assert(panel.patio.elegida==primero)
		panel.ver(1,0)
		if "--captura" in OS.get_cmdline_user_args():
			await create_timer(0.4).timeout
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("res://.godot/atrio%d.png"%ancho)
	hub.free()
	assert(DirAccess.remove_absolute(root.get_node("SaveManager").ruta(perfil))==OK)
	print("OK Atrium, crónica, linaje e identidad de reliquia")
	quit()
