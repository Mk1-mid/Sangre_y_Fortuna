extends SceneTree

const J=preload("res://scripts/core/jornada.gd")
const M=J.M
const L=J.Tratamientos.L
const P=preload("res://scripts/core/pronostico.gd")

func _initialize() -> void:
	create_timer(45).timeout.connect(quit.bind(1))
	probar.call_deferred()

func paso(j: J) -> void:
	j.d.evento_pendiente=-1
	j.avanzar()
	j.d.evento_pendiente=-1

func lesionar(g: M.Gladiador,dia: int) -> void:
	var t: L.T=L.T.new()
	t.puntos.torso=80
	t.puntos.brazo_der=100
	for z: String in ["torso","brazo_der"]:
		t.causas[z]={"arma":"Tridente","tipo":"Perforante"}
	g.salud.cerrar(t,dia,"Retiarius","Victoria")

func legado() -> void:
	var datos: Dictionary={"dia":17,"facilities":{"medico_nivel":1}}
	var e: M.Equipo=M.Equipo.new({"dinero":10})
	for nombre: String in ["Aulo","Tito"]:
		e.gladiadores.append(M.Gladiador.new({"nombre":nombre,"ocupacion":"medico","dias_ocupado":1,"razon_ocupacion":"curacion"}))
	var j: J=J.new(e,datos)
	assert(j.hospital.ocupadas()==2 and e.dinero==10)
	var g: M.Gladiador=e.gladiadores[0]
	j.tratamientos.migrar(g)
	assert(g.salud.expediente.ingresos.size()==1 and g.salud.expediente.ingresos[0].legado)
	paso(j)
	assert(g.libre() and g.salud.expediente.ingresos[0].estancia==1 and e.dinero==10)
	e.gladiadores[1].hp_actual=1
	g.hp_actual=1
	assert(j.auxilio.triaje(g))
	paso(j)
	e.dinero=60
	paso(j)
	var r: Dictionary=g.salud.expediente.ingresos.back()
	assert(r.estado=="suspendido" and r.oro==0 and not g.salud.expediente.activo())
	assert(j.curar(g))
	j.nobles[0].afinidad=80
	e.honra=90
	assert(j.politica.favor(j.nobles[0],j.d.dia)!="")
	paso(j)
	assert(g.salud.expediente.ingresos.back().estancia==1)
	assert(not j.curar(e.gladiadores[1]))
	e.dinero=100
	j.d.facilities.medico_nivel=4
	assert(j.curar(e.gladiadores[1]))
	assert(j.politica.favor(j.nobles[0],j.d.dia+7)!="")
	var alta: Dictionary=e.gladiadores[1].salud.expediente.ingresos.back()
	assert(alta.estado=="favor" and alta.estancia==0)
	var natural: M.Gladiador=M.Gladiador.new({"nombre":"Marcio"})
	e.gladiadores.append(natural)
	lesionar(natural,1)
	paso(j)
	assert(natural.salud.expediente.dias_baja==1 and natural.salud.expediente.ingresos.is_empty())
	assert(j.curar(natural))
	paso(j)
	assert(natural.salud.expediente.ingresos.back().seguimiento)
	e.dinero=100
	assert(j.curar(natural))
	paso(j)
	assert(natural.salud.expediente.ingresos[0].continuacion==2)
	assert(natural.salud.expediente.dias_baja==3)
	assert(natural.salud.expediente.ingresos[0].baja==1 and natural.salud.expediente.ingresos[1].baja==1)

func probar() -> void:
	legado()
	var s: Variant=root.get_node("GameState")
	var perfil: String="expediente_%d"%Time.get_ticks_usec()
	assert(s.nueva(perfil,preload("res://tests/plantilla.gd").DUELO))
	s.datos.dia=12
	s.datos.facilities.medico_nivel=3
	var j: J=s.jornada
	var g: M.Gladiador=j.e.gladiadores[0]
	var med: Dictionary={"nombre":"Aulo Cornelio","nivel":1,"afinidad":50,"rama_medica":1,"especialidad":"Vendas reforzadas"}
	j.d.personal.medico=med
	lesionar(g,11)
	g.combatio_hoy=true
	paso(j)
	assert(g.salud.expediente.dias_baja==0)
	var oro: int=j.e.dinero
	assert(not j.tratamientos.ingresar(g,"cirugia","cabeza"))
	assert(not P.calcular(j,g,"cirugia","brazo_der").is_empty())
	assert(g.salud.expediente.ingresos.is_empty())
	assert(j.tratamientos.ingresar(g,"cirugia","brazo_der"))
	assert(not j.curar(g) and j.e.dinero==oro-90)
	paso(j)
	assert(s.guardar() and s.cargar(perfil))
	j=s.jornada
	g=j.e.gladiadores[0]
	assert(g.dias_ocupado==1 and g.salud.expediente.activo())
	j.d.personal.medico={"nombre":"Lucio Cornelio","nivel":2,"afinidad":75,"rama_medica":2,"especialidad":"Ungüento de guerra"}
	paso(j)
	var r: Dictionary=g.salud.expediente.ingresos[0]
	assert(r.estado=="alta" and r.oro==90 and r.zona=="brazo_der" and r.lesiones.size()==2)
	assert(r.equipo.size()==2 and r.equipo[0].nombre=="Aulo Cornelio" and r.equipo[1].rama==2)
	assert(r.estancia==2 and r.baja==1 and r.fin_baja==14 and r.alta==15)
	lesionar(g,15)
	j.d.facilities.medico_nivel=4
	assert(j.curar(g))
	paso(j)
	assert(g.libre() and g.salud.baja() and g.salud.expediente.ingresos.back().seguimiento)
	paso(j)
	paso(j)
	assert(g.apto() and g.salud.expediente.ingresos.back().baja==3)
	g.salud.expediente.narrativa["marca_prueba"]={"ingreso":1}
	assert(s.guardar() and s.cargar(perfil))
	j=s.jornada
	g=j.e.gladiadores[0]
	var total: Dictionary=g.salud.expediente.resumen(g.salud.historial)
	assert(total.oro==125 and total.cirugias==1 and total.estancia==3 and total.baja==4)
	assert(total.reincidencias.torso==1 and total.reincidencias.brazo_der==1)
	assert(g.salud.expediente.narrativa.marca_prueba.ingreso==1)
	assert(j.e.gladiadores[1].salud.expediente.ingresos.is_empty())
	g.hp_actual=20
	assert(j.tratamientos.ingresar(g,"campana"))
	s.perfil="Casa Aurelia"
	var hub: Variant=load("res://scenes/ui/main_hub.tscn").instantiate()
	root.add_child(hub)
	for ancho: int in [1280,1600]:
		root.size=Vector2i(ancho,ancho*9/16)
		root.content_scale_size=root.size
		hub.mostrar(0,-5)
		await process_frame
		for b: Button in hub.centro.find_children("*","Button",true,false):
			if b.text=="Historial médico":
				b.pressed.emit()
				break
		for i: int in 5: await process_frame
		assert(hub.sub==-12 and hub.centro.get_combined_minimum_size().x<=ancho-32)
		var filas: int=0
		for l: Label in hub.centro.find_children("*","Label",true,false):
			if "Cornelio" in l.text and " / 100" not in l.text: filas+=1
		assert(filas==3)
		if "--captura" in OS.get_cmdline_user_args():
			await create_timer(0.35).timeout
			await RenderingServer.frame_post_draw
			assert(root.get_texture().get_image().save_png("res://.godot/expediente%d.png"%ancho)==OK)
	hub.free()
	assert(DirAccess.remove_absolute(root.get_node("SaveManager").ruta(perfil))==OK)
	print("OK expediente, ingresos heredados, altas, bajas, reincidencia, guardado e interfaz")
	quit()
