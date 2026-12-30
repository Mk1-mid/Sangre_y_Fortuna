extends SceneTree

const M = preload("res://scripts/core/models.gd")
const D = preload("res://scripts/core/duelo.gd")
const E = preload("res://scripts/core/equipamiento.gd")
const C = preload("res://scripts/core/cicatrices.gd")
const L = preload("res://scenes/arena/legionario.gd")
const T = preload("res://scripts/core/trauma.gd")

func _initialize() -> void:
	create_timer(30).timeout.connect(quit.bind(1))
	probar.call_deferred()

func lesionar(g: M.Gladiador,z: String,tipo: String) -> void:
	for i: int in 3:
		var t: T=T.new()
		t.puntos[z]=95
		t.causas[z]={"arma":"Falx Dacia" if z=="torso" else "Gladius","tipo":tipo,"reliquia":z=="torso"}
		g.salud.cerrar(t,5+i,"Secutor","Victoria")
		if i==2 and z=="torso":
			g.salud.expediente.abrir(7,"cirugia",z,90,{"nombre":"Aulo"},g.salud.puntos,g.salud.historial)
		var copia: M.Gladiador=M.Gladiador.new(g.serializar())
		g.salud.sanar(z,100)
		copia.salud.sanar(z,100)
		assert(g.salud.expediente.narrativa==copia.salud.expediente.narrativa)
		var previas: int=g.salud.expediente.narrativa.get("marcas",[]).size()
		g.salud.sanar(z,10)
		assert(g.salud.expediente.narrativa.get("marcas",[]).size()==previas)
	assert(g.salud.expediente.narrativa.marcas.back().zona==z)
	assert(g.salud.expediente.narrativa.marcas.back().reincidente)

func probar() -> void:
	assert(C.probabilidad(2,3)==0 and C.probabilidad(3,1)==35 and C.probabilidad(4,1)==75 and C.probabilidad(3,3)==100)
	var e: M.Equipo=M.Equipo.new({"gladiadores":[{"nombre":"Ferox"},{"nombre":"Ferox"}]})
	assert(e.gladiadores[0].uid!=e.gladiadores[1].uid and e.gladiadores[0].carrera.is_empty())
	var w: M.Weapon=M.Weapon.new({})
	for titular: M.Gladiador in e.gladiadores: E.R.preparar(w,"103",titular.nombre,titular.uid)
	assert(w.cronica.ids_propietarios==["GLD-000001","GLD-000002"] and w.cronica.propietarios.size()==2)
	var s: Variant=root.get_node("GameState")
	var perfil: String="memoria_%d"%Time.get_ticks_usec()
	assert(s.nueva(perfil,preload("res://tests/plantilla.gd").DUELO))
	var g: M.Gladiador=s.equipo.gladiadores[0]
	assert(g.uid=="GLD-000001" and g.carrera.ingreso==1)
	seed(311)
	var oficial: D = D.new(g,0,0,1)
	oficial.actores[0][5]=100
	oficial.actores[1][6]=0
	oficial.vida[1]=1
	oficial.manos[0].izquierda=true
	oficial.impactar(0)
	assert(oficial.parte.remate_izquierdo and oficial.parte.criticos==1 and oficial.parte.causado==1)
	g.hp_actual=80
	s.duelo=D.new(g,0,0,1)
	s.duelo.recibir(0,7,"golpe")
	s.duelo.recibir(1,9,"golpe")
	s.duelo.vencedor=0
	s.duelo.causa_final="incapacidad"
	assert(s.finalizar()!="" and s.finalizar()=="")
	assert(g.carrera.herido==1 and g.carrera.tecnicas==1 and g.carrera.causado==9 and g.carrera.recibido==7)
	assert(s.cerrar_dia(true))
	g=s.equipo.gladiadores[0]
	lesionar(g,"brazo_der","Cortante")
	lesionar(g,"pierna_izq","Contundente")
	lesionar(g,"torso","Perforante")
	assert(g.salud.expediente.narrativa.marcas.back().cirugia)
	assert(s.guardar() and s.cargar(perfil))
	g=s.equipo.gladiadores[0]
	assert(g.uid=="GLD-000001" and g.carrera.mejor==1 and g.salud.expediente.narrativa.marcas.back().reliquia)
	var sprite: L=L.new()
	sprite.preparar(g.tipo,false)
	sprite.atuendo=E.apariencia(g)
	sprite.posar("idle",0,"daga",90,Vector2.RIGHT)
	assert(sprite.marcas.brazo_der.visible and sprite.marcas.torso.visible)
	sprite.atuendo.brazo_der="90"
	sprite.posar("run",1,"daga",90,Vector2.RIGHT)
	assert(not sprite.marcas.brazo_der.visible)
	sprite.free()
	s.datos.dia=9
	s.perfil="Casa Aurelia"
	var hub: Variant=load("res://scenes/ui/main_hub.tscn").instantiate()
	root.add_child(hub)
	for ancho: int in [1280,1600]:
		root.size=Vector2i(ancho,ancho*9/16)
		root.content_scale_size=root.size
		for pagina: int in [-13,-11,-14]:
			hub.ver(0,pagina)
			for i: int in 5: await process_frame
			assert(hub.centro.get_combined_minimum_size().x<=ancho-32)
			for l: Label in hub.centro.find_children("*","Label",true,false):
				if l.autowrap_mode!=TextServer.AUTOWRAP_OFF and l.text!="": assert(l.size.y>=16,l.text)
			if pagina==-14:
				var puntos: Array[Node]=hub.centro.find_children("*","TextureButton",true,false)
				assert(puntos.size()>=3)
				puntos[0].pressed.emit()
			if "--captura" in OS.get_cmdline_user_args():
				await create_timer(0.35).timeout
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png("res://.godot/memoria%d_%d.png"%[ancho,-pagina])
	hub.free()
	assert(DirAccess.remove_absolute(root.get_node("SaveManager").ruta(perfil))==OK)
	print("OK memoria, homónimos, reliquias, alta, recarga, capas y ficha en 1280 y 1600")
	quit()
