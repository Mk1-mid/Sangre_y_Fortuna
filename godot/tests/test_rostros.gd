extends SceneTree
const E=preload("res://scripts/core/equipamiento.gd")
const M=E.M
const Arte=preload("res://scenes/arena/legionario.gd")
var hub: Variant

func _initialize() -> void:
	create_timer(90).timeout.connect(quit.bind(1))
	probar.call_deferred()

func revisar(id: String,vista: Node) -> bool:
	for i: int in 8: await process_frame
	var escala: float=root.size.x/1600.0
	assert(root.content_scale_size==Vector2i(1600,900))
	assert(root.get_stretch_transform().get_scale().is_equal_approx(Vector2.ONE*escala))
	if vista==hub:
		assert(hub.centro.get_combined_minimum_size().x<=hub.centro.get_parent().size.x,id)
		assert(hub.columna.get_global_rect().end.y<=900,id)
	if id=="pronostico":
		var ultima: Control=hub.centro.find_child("UltimoTratamiento",true,false)
		assert(ultima and ultima.get_global_rect().end.y<=hub.centro.get_parent().get_global_rect().end.y)
	for b: BaseButton in vista.find_children("*","BaseButton",true,false):
		if not b.is_visible_in_tree(): continue
		assert(b.size.y*escala>=55.99 and b.size.x*escala>=55.99,id+" "+str(b.get_path())+str(b.size))
		assert(b.get_global_rect().end.x<=1600.1,id+str(b.get_path()))
	if "--captura" in OS.get_cmdline_user_args() and id in ["patio","equipo","hospital","atrium","rudis","arena"]:
		await create_timer(0.26).timeout
		await RenderingServer.frame_post_draw
		var img: Image=root.get_texture().get_image()
		assert(img.get_size()==root.size)
		assert(img.save_png("res://../docs/capturas/f23_%s_%s_%d.png"%["antes" if "--antes" in OS.get_cmdline_user_args() else "despues",id,root.size.x])==OK)
	return true

func validar(g: M.Gladiador) -> bool:
	var previo: Dictionary=g.serializar().duplicate(true)
	var copia: M.Gladiador=M.Gladiador.new(previo.duplicate(true))
	var a: TextureRect=Arte.individual(g,3)
	var b: TextureRect=Arte.individual(copia,3)
	assert(a.texture.get_image().get_data()==b.texture.get_image().get_data())
	assert(a.texture.get_image().get_data()!=Arte.Rasgos.busto(g.uid,[]).get_data())
	assert(Arte.Rasgos.rostro(g.uid).get_data()!=Arte.Rasgos.rostro("GLD-000002").get_data())
	a.free()
	b.free()
	for id: String in ["101","102","103","104","105"]:
		var familia: String=E.DATOS[id].arquetipo
		assert(Arte.arma_pixel(familia,24,id).get_data()!=Arte.arma_pixel(familia,24).get_data())
	var actor: Arte=Arte.new()
	root.add_child(actor)
	actor.preparar(g.tipo,false)
	actor.atuendo=E.apariencia(g)
	for pose: String in Arte.ESTADOS:
		for fase: int in 4:
			actor.posar(pose,fase,"hacha",130,Vector2.RIGHT)
			assert(actor.cuerpo.texture.get_size()==Vector2(96,96) and not actor.marcas.cabeza.visible)
	actor.atuendo.casco=false
	actor.posar("idle",0,"hacha",130,Vector2.LEFT)
	assert(actor.marcas.cabeza.visible)
	assert(g.serializar()==previo)
	actor.free()
	return true

func probar() -> void:
	var s: Variant=root.get_node("GameState")
	for ancho: int in [1600,1280]:
		root.size=Vector2i(ancho,ancho*9/16)
		await process_frame
		var e: M.Equipo=M.Equipo.new({"dinero":2400,"literas":4,"espacios_totales":8})
		for nombre: String in ["Ferox","Velox","Cassius","Titus","Magnus","Cayo"]:
			var i: int=e.gladiadores.size()
			e.gladiadores.append(M.Gladiador.new({"nombre":nombre,"tipo":["Murmillo","Retiarius","Thraex","Secutor","Hoplomachus","Murmillo"][i],"fuerza":38}))
		preload("res://scripts/core/identidad.gd").asegurar(e)
		var marca: Dictionary={"zona":"cabeza","tipo":"Cortante","reincidente":true,"cirugia":false,"reliquia":false}
		e.gladiadores[0].salud.expediente.narrativa["marcas"]=[marca]
		for j: int in 10:
			e.retirados.append({"nombre":"Aulo","tipo":"Murmillo","salud":{"expediente":{"narrativa":{"marcas":[marca] if j%3==0 else []}}},"id_gladiador":"GLD-%06d"%(j+7),"retiro_dia":120,"motivo_retiro":"libertad","carrera":{"favorito":"transferencia" if j==0 else "","ingreso":1,"libertad":120}})
		s.asignar(e,{"dia":145,"facilities":{"medico_nivel":5},"inventario":{}})
		var g: M.Gladiador=e.gladiadores[0]
		for id: String in ["13","35","26","69","70","88","92","103"]:
			s.datos.inventario[id]=1
			E.aplicar(s.datos,g,id,false,id in ["70","92","103"])
		assert(validar(g))
		hub=load("res://scenes/ui/main_hub.tscn").instantiate()
		root.add_child(hub)
		var vistas: Dictionary={-4:"patio",-2:"equipo",1:"talentos",-3:"habilidades",-6:"maestrias",-11:"salud",-13:"carrera",-8:"personal"}
		for pagina: int in vistas:
			hub.ver(0,pagina)
			assert(await revisar(vistas[pagina],hub))
		g.carrera.pendientes=["transferencia"]
		hub.mostrar(0)
		assert(await revisar("apodo",hub))
		g.carrera.erase("pendientes")
		g.carrera.solicitud={"dia":145,"motivos":["Servicio"]}
		hub.ver(0,-16)
		assert(await revisar("rudis",hub))
		g.carrera.erase("solicitud")
		for i: int in range(1,6):
			var p: M.Gladiador=e.gladiadores[i]
			p.hp_actual=24
			p.estado="herido"
			p.salud=preload("res://scripts/core/lesiones.gd").Salud.new({"puntos":{"torso":62,"brazo_der":91}})
			assert(s.jornada.curar(p))
		hub.mostrar(0,-5)
		assert(await revisar("hospital",hub))
		g.salud=preload("res://scripts/core/lesiones.gd").Salud.new({"puntos":{"brazo_der":91,"torso":62}})
		hub.alternar_terapias(0)
		assert(await revisar("pronostico",hub))
		hub.ver(1,-12)
		assert(await revisar("historial",hub))
		hub.mostrar(0,-17)
		assert(await revisar("atrium",hub))
		s.datos.corona={"dia":145,"campeon":g.nombre,"uid":g.uid,"rival":"Secutor"}
		s.Campana.cerrar(e,s.datos,"Casa Aurelia")
		hub.mostrar(0)
		assert(await revisar("victoria",hub))
		hub.free()
		hub=null
		s.duelo=s.Duelo.new(g,0,0,2)
		var a: Variant=load("res://scenes/arena/arena.tscn").instantiate()
		a.pausa=true
		root.add_child(a)
		await process_frame
		a.siluetas[0].button_pressed=true
		assert(await revisar("arena",a))
		a.free()
		s.duelo=null
	print("OK F2.3 · identidad al 100 % y 80 %")
	quit()
