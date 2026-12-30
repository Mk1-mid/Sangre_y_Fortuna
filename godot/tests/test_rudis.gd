extends SceneTree

const R=preload("res://scripts/core/retiro.gd")
const M=R.M
const V=R.V
const J=preload("res://scripts/core/jornada.gd")
var s: Variant
var perfil: String

func _initialize() -> void:
	create_timer(60).timeout.connect(quit.bind(1))
	probar.call_deferred()

func medico(g: M.Gladiador,grado: int,tipo: String) -> void:
	var exp: Variant=g.salud.expediente
	var parte: Dictionary={"torso":70 if grado>=3 else 0}
	var h: Array=g.salud.historial
	h.append({"zona":"torso","gravedad":grado,"dia":1,"rival":"Secutor","arma":"Lanza","tipo":"Perforante","resultado":"Victoria","maximo":95})
	exp.abrir(2,tipo,"torso",90,{"nombre":"Marco","rama_medica":1},parte,h)
	exp.profesional(3,{"nombre":"Aulo Cornelio","rama_medica":1})
	exp.cerrar(4,"alta",{"torso":0},false)

func vinculos() -> void:
	var g: M.Gladiador=M.Gladiador.new({})
	for i: int in 5:
		medico(g,[2,3,3,4,2][i],["curacion","curacion","cirugia","cirugia","integral"][i])
		assert(V.puntos(g.salud.expediente.ingresos.back(),g.salud.historial)==[5,8,12,15,6][i])
	assert(V.resumen(g)["Aulo Cornelio"].valor==46 and V.resumen(g).Marco.valor==0)
	assert(V.rango(19)=="Conocido" and V.rango(20)=="Médico habitual" and V.rango(50)=="Médico de confianza" and V.rango(75)=="Vínculo extraordinario")
	for i: int in 7: medico(g,4,"cirugia")
	assert(V.resumen(M.Gladiador.new(g.serializar()))["Aulo Cornelio"].valor==100)

func reglas() -> void:
	var g: M.Gladiador=M.Gladiador.new({"nombre":"Aulo"})
	g.combates_totales=30
	assert(R.motivos(g,300).is_empty())
	g.carrera.ingreso=1
	assert(R.motivos(g,100).is_empty() and R.motivos(g,101)==["Servicio"])
	assert(R.probabilidad(40,false)==5 and R.probabilidad(39,false)==8 and R.probabilidad(39,true)==11)
	for i: int in 29: assert(not R.solicitar(g,101+i,99))
	assert(not R.solicitar(g,129,0) and R.solicitar(g,130,99))
	g.combates_totales=15
	for i: int in 3: g.salud.historial.append({"gravedad":4,"dia":i+1})
	assert(R.motivos(g,130)==["Desgaste"])
	g.combates_ganados=20
	g.carrera.prestigio=75
	assert("Gloria" in R.motivos(g,130))

func candidato() -> M.Gladiador:
	assert(s.cargar(perfil))
	var g: M.Gladiador=s.equipo.gladiadores[0]
	assert(g.carrera.has("solicitud"))
	return g

func probar() -> void:
	seed(156)
	vinculos()
	reglas()
	s=root.get_node("GameState")
	perfil="rudis_%d"%Time.get_ticks_usec()
	assert(s.nueva(perfil,preload("res://tests/plantilla.gd").DUELO))
	var g: M.Gladiador=s.equipo.gladiadores[0]
	g.combates_totales=48
	g.combates_ganados=39
	g.combates_perdidos=9
	g.carrera.prestigio=92
	s.datos.dia=146
	s.equipo.literas=3
	for i: int in 4: medico(g,4,"cirugia")
	assert(R.solicitar(g,146,0))
	assert(s.guardar())
	g=candidato()
	var uid: String=g.uid
	var honra: int=s.equipo.honra
	var oro: int=s.equipo.dinero
	var hub: Variant=load("res://scenes/ui/main_hub.tscn").instantiate()
	root.add_child(hub)
	for ancho: int in [1280,1600]:
		root.size=Vector2i(ancho,ancho*9/16)
		root.content_scale_size=root.size
		for pagina: int in [-16,-12]:
			hub.ver(0,pagina)
			for paso: int in 6: await process_frame
			assert(hub.centro.get_combined_minimum_size().x<=ancho-32)
			if pagina==-16:
				var panel: Variant=hub.centro.get_child(0)
				assert(panel.confirmar.disabled)
				assert(panel.confirmar.get_global_rect().end.y<=hub.centro.get_parent().get_global_rect().end.y+1)
				panel.seleccionar("doctore")
				assert(not panel.confirmar.disabled)
			if "--captura" in OS.get_cmdline_user_args():
				await create_timer(0.35).timeout
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png("res://.godot/rudis%d_%d.png"%[ancho,-pagina])
	hub.free()
	var original: Dictionary=s.equipo.serializar()
	var datos: Dictionary=s.datos.duplicate(true)
	for op: String in ["rechazar","libertad","doctore","contrato","gana","pierde","interrupcion","reserva","ultimo"]:
		s.asignar(M.Equipo.new(original),datos.duplicate(true))
		s.duelo=null
		g=s.equipo.gladiadores[0]
		if op=="libertad":
			s.datos.inventario={"13":2}
			R.E.aplicar(s.datos,g,"13")
			R.E.aplicar(s.datos,g,"13",false,true)
			assert(s.datos.inventario["13"]==0)
			s.equipo.trabajadores_activos=[{"gladiador":1}]
			s.datos.politica.delegados={"1":"Cayo"}
			s.datos.progreso_ludus.ultimo=1
		if op=="reserva": s.datos.doctore.contratado=true
		if op=="ultimo":
			s.equipo.gladiadores.pop_back()
			s.equipo.dinero=0
			s.equipo.reclutamiento.ofertas=[]
		var accion: String="ceremonia" if op in ["gana","pierde","interrupcion"] else "doctore" if op=="reserva" else "libertad" if op=="ultimo" else op
		assert(s.decidir_rudis(uid,accion),op)
		assert(not s.decidir_rudis(uid,accion))
		match op:
			"rechazar":
				assert(s.equipo.honra==honra-8 and s.equipo.gladiadores[0].moral==50 and s.equipo.gladiadores[1].moral==65)
			"libertad":
				assert(s.equipo.honra==honra+10 and s.equipo.gladiadores.size()==1 and s.equipo.gladiadores[0].moral==75)
				assert(s.cargar(perfil) and s.equipo.retirados[0].id_gladiador==uid)
				assert(s.datos.inventario["13"]==2 and s.datos.reservas["13"].size()==2)
				assert(s.equipo.trabajadores_activos[0].gladiador==0 and s.datos.politica.delegados["0"]=="Cayo" and s.datos.progreso_ludus.ultimo==0)
			"doctore":
				assert(s.cargar(perfil) and s.datos.personal.doctore.nivel==2 and s.datos.personal.doctore.especialidad=="Murmillo")
			"reserva":
				assert(s.equipo.retirados[0].has("reserva_doc"))
				assert(s.decidir_rudis(uid,"promover") and not s.decidir_rudis(uid,"promover"))
			"contrato":
				assert(s.cargar(perfil))
				s.duelo=s.Duelo.new(s.equipo.gladiadores[0],0,0,1)
				s.duelo.vida[1]=0
				assert(s.finalizar()!="" and s.equipo.dinero==oro+80)
				assert(s.cerrar_dia(true))
				for i: int in 29:
					s.datos.evento_pendiente=-1
					assert(s.equipo.gladiadores.size()==2)
					assert(s.cerrar_dia(false))
				assert(s.equipo.gladiadores.size()==1 and s.equipo.retirados[0].carrera.pagado==20)
			"gana","pierde":
				assert(s.duelo.ceremonial)
				s.duelo.vida[1 if op=="gana" else 0]=0
				assert(s.finalizar()!="" and s.finalizar()=="")
				assert(s.equipo.honra==honra+(15 if op=="gana" else 10))
				assert(s.equipo.dinero==oro and s.equipo.retirados[0].hp_actual==100 and s.equipo.retirados[0].combates_totales==48)
				assert(s.cerrar_dia(true) and s.datos.dia==147)
			"interrupcion":
				assert(s.cargar(perfil) and s.equipo.retirados.size()==1 and s.datos.dia==147)
				assert(s.cargar(perfil) and s.datos.dia==147)
			"ultimo":
				assert(s.cargar(perfil) and s.equipo.gladiadores.is_empty())
				assert(s.reclutar(R.R.disponibles(s.equipo)[0].id)==0 and s.equipo.gladiadores[0].uid!=uid)
	assert(DirAccess.remove_absolute(root.get_node("SaveManager").ruta(perfil))==OK)
	print("OK vínculos, solicitudes, cinco decisiones, reservas, 30 días, ceremonia, interrupción y última plaza")
	quit()
