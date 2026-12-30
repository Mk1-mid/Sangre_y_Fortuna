extends SceneTree

const M = preload("res://scripts/core/models.gd")
const E = preload("res://scripts/core/equipamiento.gd")

func _initialize() -> void:
	probar.call_deferred()

func foto(nombre: String) -> void:
	if "--captura" not in OS.get_cmdline_user_args(): return
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png("res://../docs/capturas/"+nombre+".png")==OK)

func probar() -> void:
	create_timer(20).timeout.connect(quit.bind(1))
	var s: Variant = root.get_node("GameState")
	var e: M.Equipo = M.Equipo.new({"dinero":5000,"espacios_totales":6,"literas":3})
	for nombre: String in ["Ferox","Velox","Titus","Druso","Marco","Flavio","Caído"]:
		e.gladiadores.append(M.Gladiador.new({"nombre":nombre,"tipo":"Retiarius" if nombre=="Velox" else "Murmillo"}))
	e.gladiadores[0].edad = 25
	e.gladiadores[0].potencial = "Prometedor"
	e.gladiadores[0].hambriento = true
	e.gladiadores[0].moral = 35
	e.gladiadores[0].fatiga = 90
	e.gladiadores[2].ocupacion = "ocupado"
	e.gladiadores[2].razon_ocupacion = "entrenamiento"
	e.gladiadores[2].dias_ocupado = 2
	e.gladiadores[4].estado = "herido"
	e.gladiadores[4].hp_actual = 45
	e.gladiadores[5].ocupacion = "ocupado"
	e.gladiadores[5].razon_ocupacion = "cantera"
	e.gladiadores[6].estado = "muerto"
	s.asignar(e,{"inventario":{"13":1,"4":1,"22":1,"19":1,"25":1,"8":1,"34":1},"dia":7})
	s.perfil = "Villa Aurelia"
	for id: String in ["13","22","19","25"]: E.aplicar(s.datos,e.gladiadores[0],id)
	E.aplicar(s.datos,e.gladiadores[1],"4")
	E.aplicar(s.datos,e.gladiadores[2],"8")
	E.aplicar(s.datos,e.gladiadores[3],"34")
	var antes: String = JSON.stringify([e.serializar(),s.datos])
	var hub: Variant = load("res://scenes/ui/main_hub.tscn").instantiate()
	root.add_child(hub)
	for ancho: int in [1280,1600]:
		root.size = Vector2i(ancho,720)
		root.content_scale_size = root.size
		hub.visitar("barracas")
		await create_timer(0.35).timeout
		var p: Variant = hub.find_child("Patio",true,false)
		assert(p.activos==[0,1,2,3] and p.reposo==[4] and p.actores.size()==5)
		assert(p.armas[1]=="tridente" and p.actores[0].peto.visible and p.actores[0].yelmo.visible and p.actores[0].escudo.visible)
		assert(p.actores[0].scale==Vector2(2,2))
		assert(p.get_global_rect().end.y<=hub.columna.get_child(-1).global_position.y,str([p.get_global_rect(),hub.columna.get_child(-1).global_position]))
		p.set_process(false)
		p.tiempo = 1.17
		p.actualizar()
		assert(not p.rastros.is_empty())
		p.tiempo = 1.38
		p.actualizar()
		assert(p.impactos.has(0))
		p.tiempo = 1.43
		p.actualizar()
		await foto("patio_"+str(ancho))
		var click: InputEventMouseButton = InputEventMouseButton.new()
		click.pressed = true
		click.button_index = MOUSE_BUTTON_LEFT
		click.position = p.actores[1].position-Vector2(0,40)
		p._gui_input(click)
		assert(hub.seleccionado==1 and p.seleccionado==1)
		for b: Button in hub.find_children("*","Button",true,false):
			assert(not b.text.contains("Caído"))
			if b.text.contains("Cantera"): b.pressed.emit()
		assert(hub.seleccionado==5)
		for paso: int in 120: p._process(0.05)
		assert(JSON.stringify([e.serializar(),s.datos])==antes)
	e.gladiadores.resize(2)
	hub.visitar("barracas")
	await process_frame
	var pareja: Variant = hub.find_child("Patio",true,false)
	pareja.set_process(false)
	pareja.tiempo = 12.0
	pareja.actualizar()
	assert(pareja.actores[0].scale.x<0 and pareja.actores[1].scale.x>0)
	pareja.tiempo = 20.0
	pareja.actualizar()
	assert(pareja.actores[0].scale.x>0 and pareja.actores[1].scale.x<0)
	for destino: int in [-2,-3,-6,1]:
		hub.mostrar(0,destino)
		await process_frame
		hub.mostrar(0,-4)
		await process_frame
		assert(hub.seleccionado==0)
	e.gladiadores.resize(1)
	hub.visitar("barracas")
	await process_frame
	var solo: Variant = hub.find_child("Patio",true,false)
	assert(solo.puestos()==1 and solo.activos==[0])
	e.gladiadores.clear()
	hub.visitar("barracas")
	await process_frame
	assert(hub.find_child("Patio",true,false).actores.is_empty())
	print("OK patio, estados, equipo, selección, práctica ambiental y dos formatos")
	quit(0)
