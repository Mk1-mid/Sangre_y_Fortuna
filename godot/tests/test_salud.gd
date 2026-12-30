extends SceneTree

const D = preload("res://scripts/core/duelo.gd")
const M = D.M
const L = D.Lesiones

func _initialize() -> void:
	create_timer(45).timeout.connect(quit.bind(1))
	probar.call_deferred()

func foto(nombre: String) -> void:
	await process_frame
	await process_frame
	if "--captura" in OS.get_cmdline_user_args():
		await create_timer(0.4).timeout
		await RenderingServer.frame_post_draw
		assert(root.get_texture().get_image().save_png("res://.godot/"+nombre+str(root.size.x)+".png")==OK)

func probar() -> void:
	seed(306)
	var legado: M.Gladiador = M.Gladiador.new({"nombre":"Priscus"})
	assert(legado.salud.puntos.size()==6 and legado.salud.maximo()==0 and legado.apto())
	for nivel: int in range(1,6):
		var paciente: L.Salud = L.Salud.new({"puntos":{"torso":80}})
		paciente.recuperar(false,"medico","curacion",true,nivel)
		assert(paciente.puntos.torso==80-[0,20,23,26,30,35][nivel])
	var salud: L.Salud = L.Salud.new({"puntos":{"cabeza":50,"pierna_der":43}})
	salud.recuperar(false,"disponible",null,false,1)
	assert(salud.puntos.cabeza==40 and salud.baja() and salud.bajas.size()==1)
	salud.recuperar(false,"disponible",null,true,1)
	assert(salud.puntos.cabeza==35 and not salud.baja())
	salud.recuperar(false,"ocupado","entrenamiento",true,1)
	salud.recuperar(false,"ocupado","cantera",false,1)
	assert(salud.puntos.cabeza==31.5)
	var s: Variant = root.get_node("GameState")
	var perfil: String = "salud_%d"%Time.get_ticks_usec()
	assert(s.nueva(perfil,preload("res://tests/plantilla.gd").DUELO))
	var g: M.Gladiador = s.equipo.gladiadores[0]
	var d: D = D.new(g,0,0,1)
	s.duelo=d
	d.actores[1][2]=35
	d.actores[1][5]=0
	d.actores[0][6]=0
	for zona: String in D.Anatomia.ZONAS: d.traumas[0].puntos[zona]=39
	d.impactar(1)
	var t: D.Trauma = d.traumas[0]
	var original: String = t.ultima
	assert(t.causas[original].arma=="Tridente" and t.causas[original].tipo=="Perforante")
	t.puntos={"cabeza":19,"torso":39,"brazo_der":90,"brazo_izq":61,"pierna_der":45,"pierna_izq":0}
	for zona: String in ["brazo_der","brazo_izq","pierna_der"]:
		t.causas[zona]={"arma":"Tridente","tipo":"Perforante"}
	d.vida[0]=d.actores[0][1]
	d.vida[1]=0
	assert(s.finalizar()!="" and s.finalizar()=="")
	assert(g.hp_actual==g.hp and g.salud.historial.size()==3)
	assert(s.cargar(perfil) and s.datos.dia==2)
	g=s.equipo.gladiadores[0]
	assert(g.salud.puntos.brazo_der==77 and g.salud.puntos.brazo_izq==46 and g.salud.puntos.pierna_der==23)
	assert(g.salud.puntos.torso==0 and g.salud.puntos.cabeza==0 and g.salud.bajas.brazo_der==4)
	var h: Dictionary = g.salud.historial[0]
	assert(h.dia==1 and h.rival=="Retiarius" and h.zona=="brazo_der" and h.arma=="Tridente")
	assert(h.gravedad==4 and h.resultado=="Victoria" and h.tipo=="Perforante")
	s.datos.evento_pendiente=-1
	s.datos.facilities={"medico_nivel":2}
	s.equipo.instalaciones={"granja":{"nivel":1}}
	assert(s.jornada.nivel("granja")==1)
	assert(not g.apto() and g not in s.jornada.aptos() and not s.jornada.asignar("granja",g,1))
	s.equipo.literas=3
	s.jornada.formacion.estado.contratado=true
	assert(s.jornada.formacion.bloqueo(g,0)=="Baja médica")
	assert(not s.jornada.formacion.iniciar(g,0))
	var hub: Variant = load("res://scenes/ui/main_hub.tscn").instantiate()
	root.add_child(hub)
	for ancho: int in [1280,1600]:
		root.size=Vector2i(ancho,ancho*9/16)
		root.content_scale_size=root.size
		await process_frame
		for pagina: int in [-11,-12,-5]:
			hub.ver(0,pagina)
			await foto({-11:"salud",-12:"historial",-5:"medico"}[pagina])
			assert(hub.centro.get_combined_minimum_size().x<=ancho-32)
			if pagina==-12:
				var armas: int = 0
				for l: Label in hub.centro.find_children("*","Label",true,false):
					if l.text=="Tridente" and l.size.y>=20: armas+=1
				assert(armas==3)
			for b: Button in hub.centro.find_children("*","Button",true,false): assert(b.size.y>=56)
	hub.free()
	assert(s.jornada.curar(g) and g.hp_actual==g.hp)
	s.jornada.avanzar()
	assert(g.salud.puntos.brazo_der==54 and g.salud.puntos.brazo_izq==23 and g.salud.baja())
	s.datos.evento_pendiente=-1
	s.jornada.avanzar()
	assert(g.apto() and g.salud.puntos.brazo_der==31)
	var siguiente: D = D.new(g,0,0,0)
	assert(siguiente.lesiones[0].grados.brazo_der==1)
	g.salud.cerrar(siguiente.traumas[0],4,"Murmillo","Victoria")
	assert(g.salud.puntos.brazo_der==31 and g.salud.historial.size()==3)
	assert(s.guardar() and s.cargar(perfil))
	assert(s.equipo.gladiadores[0].salud.historial.size()==3)
	assert(DirAccess.remove_absolute(root.get_node("SaveManager").ruta(perfil))==OK)
	print("OK salud, historial, baja, trauma residual, jornadas y Enfermería")
	quit()
