extends SceneTree

const M = preload("res://scripts/core/models.gd")
const E = preload("res://scripts/core/equipamiento.gd")
const F = preload("res://scripts/core/forja.gd")
const D = preload("res://scripts/core/dominio.gd")
const Motor = preload("res://scripts/combat/combat_manager.gd")

func _initialize() -> void:
	create_timer(45).timeout.connect(quit.bind(1))
	probar.call_deferred()

func foto(nombre: String) -> void:
	await process_frame
	await process_frame
	if "--captura" in OS.get_cmdline_user_args():
		await create_timer(0.35).timeout
		await RenderingServer.frame_post_draw
		assert(root.get_texture().get_image().save_png("res://.godot/"+nombre+".png")==OK)

func probar() -> void:
	seed(308)
	var s: Variant = root.get_node("GameState")
	var perfil: String = "forja_%d" % Time.get_ticks_usec()
	assert(s.nueva(perfil,preload("res://tests/plantilla.gd").DUELO))
	var g: M.Gladiador = s.equipo.gladiadores[0]
	assert(g.dominio.is_empty())
	var practica: D = D.new({})
	for i: int in 25:
		practica.registrar("hacha",false)
		practica.registrar("hacha",true)
		practica.liquidar(g.dominio)
		practica.liquidar(g.dominio)
		assert(g.dominio.hacha==mini(i+1,20) and g.dominio.ambidestreza==mini(i+1,20))
	assert(D.nivel(g.dominio,"hacha")==5)
	s.datos.inventario = {"13":2,"1":1,"15":1,"101":1,"27":1}
	s.equipo.materiales = {"Mithril":1,"Mineral de Hierro":1,"Cuero":1}
	assert(not s.forjar("13",-1,"Afilar"))
	s.datos.facilities = {"herrero_nivel":4}
	assert(not s.forjar("101",-1,"Desmontar") and not s.forjar("27",-1,"Desmontar"))
	assert(not s.forjar("13",-1,"Equilibrar"))
	assert(s.forjar("13",-1,"Afilar"))
	assert(s.equipo.dinero==480 and s.equipo.materiales.Mithril==0)
	assert(not s.forjar("13",0,"Afilar") and not s.forjar("13",0,"Aligerar"))
	assert(s.forjar("15",-1,"Reforzar"))
	E.aplicar(s.datos,g,"15")
	assert(g.armor.defense==7 and is_equal_approx(g.armor.peso,2.1))
	assert(s.forjar("13",-1,"Priorizar"))
	E.aplicar(s.datos,g,"13")
	assert(g.weapon.attack==20)
	assert(not s.comerciar(E.C.ITEMS[12],true))
	E.aplicar(s.datos,g,"13")
	assert(g.weapon.attack==22 and g.weapon.peso==2.5)
	E.aplicar(s.datos,g,"1",false,true)
	assert(s.guardar() and s.cargar(perfil))
	g = s.equipo.gladiadores[0]
	assert(g.weapon.modificacion=="Afilar" and g.armor.modificacion=="Reforzar")
	assert(g.dominio.hacha==20 and s.equipo.gladiadores[1].dominio.is_empty())
	var hub: Variant = load("res://scenes/ui/main_hub.tscn").instantiate()
	root.add_child(hub)
	for ancho: int in [1280,1600]:
		root.size = Vector2i(ancho,720 if ancho==1280 else 900)
		root.content_scale_size = root.size
		hub.abrir_forja("13",0)
		await foto("forja"+str(ancho))
		assert(hub.centro.get_combined_minimum_size().x<=ancho-32)
		hub.ver(0,-2)
		var acceso: Button = hub.centro.get_child(0).get_child(-1)
		assert(acceso.text=="Dominio")
		acceso.pressed.emit()
		await foto("dominio"+str(ancho))
		assert(hub.centro.get_combined_minimum_size().x<=ancho-32)
	var recuperado: String = F.retorno("13")
	var previo: int = s.equipo.materiales.get(recuperado,0)
	assert(s.forjar("13",0,"Desmontar"))
	assert(s.datos.inventario["13"]==0 and s.equipo.materiales[recuperado]==previo+1)
	assert(not s.forjar("13",0,"Desmontar"))
	hub.hide()
	var m: Motor = Motor.new()
	root.add_child(m)
	s.duelo = s.Duelo.new(g,0,0,0)
	m.iniciar(s.duelo,Rect2(0,0,1160,400))
	var a: Motor.F = m.luchadores[0]
	var b: Motor.F = m.luchadores[1]
	assert(is_equal_approx(a.costo_ataque,23*0.95) and is_equal_approx(a.dominio.ventana(),0.55))
	assert(is_equal_approx(a.coste_izquierda,19*0.65))
	a.stamina.valor = 50
	s.duelo.actores[1][6] = 0
	s.duelo.vida[1] = 500
	m.contacto(a,b,false)
	assert(a.stamina.valor==54)
	m.contacto(a,b,false)
	assert(a.stamina.valor==54)
	b.position = a.position+Vector2(70,0)
	a.ventana_izq = 0.5
	await physics_frame
	await physics_frame
	m.probar_izquierda(a,b)
	assert(a.dominio.usos.has("daga") and a.dominio.usos.has("ambidestreza"))
	for i: int in 300:
		m.avanzar(1.0/60)
		if a.dominio.usos.has("hacha"): break
	assert(a.dominio.usos.has("hacha") and not g.dominio.has("daga"))
	s.duelo.vida[1] = 0
	assert(s.finalizar()!="" and s.finalizar()=="")
	assert(g.dominio.daga==1 and g.dominio.hacha==20)
	assert(s.cargar(perfil) and s.equipo.gladiadores[0].dominio.daga==1)
	assert(DirAccess.remove_absolute(root.get_node("SaveManager").ruta(perfil))==OK)
	print("OK dominio por uso, ambidestreza, impulso, copias, modificaciones, desmontaje y persistencia")
	quit()
