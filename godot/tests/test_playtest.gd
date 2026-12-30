extends SceneTree

const J=preload("res://scripts/core/jornada.gd")
const M=J.M
const D=preload("res://scripts/core/duelo.gd")

func _initialize() -> void:
	create_timer(15).timeout.connect(quit.bind(1))
	probar.call_deferred()

func probar() -> void:
	var e: M.Equipo=M.Equipo.new({"dinero":100,"raciones":10})
	var g: M.Gladiador=M.Gladiador.new({"nombre":"Aulo","tipo":"Murmillo"})
	g.hp=100
	g.hp_actual=10
	e.gladiadores.append(g)
	var j: J=J.new(e,{"dia":1,"evento_pendiente":-1})
	assert(j.curar(g) and e.dinero==65 and g.hp_actual==45)
	assert(not j.curar(g) and e.dinero==65)
	j.avanzar(true)
	assert(g.hp_actual==53)
	j.avanzar(true)
	assert(g.hp_actual==61 and g.libre())
	j.avanzar(true)
	assert(g.hp_actual==65)
	assert(j.tratamientos.ingresar(g,"camilla"))
	j.avanzar(true)
	assert(g.hp_actual==73 and g.libre() and e.dinero==65)
	g.combatio_hoy=true
	j.avanzar(true)
	assert(g.hp_actual==73)
	g.ocupacion="mision"
	g.dias_ocupado=2
	var antes: int=e.raciones
	j.avanzar(true)
	assert(e.raciones==antes and g.dias_ocupado==1)
	g.estado="muerto"
	g.ocupacion="disponible"
	assert(j.comensales().is_empty())
	for modo: int in 3:
		var f: M.Gladiador=M.Gladiador.new({"nombre":"Lucio","tipo":"Secutor"})
		f.hp=100
		f.hp_actual=100
		var d: D=D.new(f,0,0,1,modo,10)
		assert(d.etapa==0 and d.oro_base()==[110,105,95][modo])
		d.recibir(0,20,"golpe")
		assert(is_equal_approx(d.vida[0],81.0-modo))
		d.vida[0]=0
		d.aplicar_salud(f,1.0)
		assert(100-f.hp_actual>=[20,46,75][modo] and 100-f.hp_actual<=[40,66,95][modo])
		assert(D.new(f,0,0,1,modo,11).etapa==1)
	var s: Variant=root.get_node("GameState")
	var a: Variant=root.get_node("SaveManager")
	for clase: String in preload("res://scripts/core/fundador.gd").CLASES:
		var perfil: String="Origen_"+str(Time.get_ticks_usec())
		assert(s.nueva(perfil,[{"nombre":"Claudio","tipo":clase}]))
		var fundador: M.Gladiador=s.equipo.gladiadores[0]
		assert(fundador.weapon and fundador.casco and (fundador.escudo!=null)==(clase!="Retiarius"))
		for dia: int in [1,10,11,21,31]:
			var combate: D=D.new(fundador,0,0,2,s.datos.dificultad_campana,dia)
			var motor: Node=preload("res://scripts/combat/combat_manager.gd").new()
			root.add_child(motor)
			motor.iniciar(combate,Rect2(60,200,1160,400))
			assert(motor.luchadores[1].habilidades.lista.size()==(dia-1)/10)
			motor.free()
		assert(DirAccess.remove_absolute(a.ruta(perfil))==OK)
	var nombre: String="Prueba28_"+str(Time.get_ticks_usec())
	assert(s.nueva(nombre,[{"nombre":"Lucio","tipo":"Murmillo","modo":2}]))
	var paciente: M.Gladiador=s.equipo.gladiadores[0]
	assert(paciente.weapon and paciente.casco and paciente.escudo)
	paciente.hp_actual=5
	assert(s.jornada.curar(paciente))
	var hp: int=paciente.hp_actual
	assert(s.guardar() and s.cargar(nombre))
	assert(s.datos.dificultad_campana==2 and s.equipo.gladiadores[0].hp_actual==hp)
	var mando: Variant=root.get_node("Mandos")
	mando.dispositivo="Xbox"
	change_scene_to_file("res://scenes/ui/main_hub.tscn")
	await scene_changed
	var vista: Variant=current_scene
	var creador: Variant=load("res://scenes/ui/creador.gd").new()
	creador.clases=true
	creador.abrir(vista,"Prueba",Callable())
	await process_frame
	var boton: Button=creador.find_child("Dificultad",true,false)
	for modo: int in [2,0,1]:
		boton.pressed.emit()
		await process_frame
		assert(creador.ficha.modo==modo and creador.panel.size.x<=1600 and creador.panel.size.y<=900)
	creador.cerrar()
	await process_frame
	var rutas: Array=[[0,-1,-2,-3,-4,-5,-6,-7,-8,-9,-10,-11,-12,-13,-14,-15,-17,1],[0,1,2,3,vista.RECLUTAR,vista.DESPENSA],[0,1,2,3],[0,1,2,3,4],[0,1]]
	var total: int=0
	for t: int in rutas.size():
		for sub: int in rutas[t]:
			vista.mostrar(t,sub)
			for n: int in 4: await process_frame
			var visitas: Dictionary={}
			for paso: int in 600:
				var foco: Control=root.gui_get_focus_owner()
				assert(mando.disponible(foco),str([t,sub]))
				if visitas.has(foco): break
				visitas[foco]=true
				for valor: float in [1.0,0.0]:
					var gatillo: InputEventJoypadMotion=InputEventJoypadMotion.new()
					gatillo.axis=JOY_AXIS_TRIGGER_RIGHT
					gatillo.axis_value=valor
					root.push_input(gatillo,true)
			for b: BaseButton in vista.find_children("*","BaseButton",true,false):
				if b.disabled or not b.is_visible_in_tree(): continue
				assert(visitas.has(b),str([t,sub,b.get_path(),b.text]))
				total+=1
	print("Mando · botones recorridos ",total)
	unload_current_scene()
	if a.demo:
		assert(a.ruta(nombre).begins_with("user://data/demo/") and not a.fin_demo(10) and a.fin_demo(11))
		s.datos.dia=11
		var hub: Node=load("res://scenes/ui/main_hub.tscn").instantiate()
		root.add_child(hub)
		await process_frame
		assert(root.gui_get_focus_owner() is Button and root.gui_get_focus_owner().text=="Menú de inicio")
		hub.free()
	assert(DirAccess.remove_absolute(a.ruta(nombre))==OK)
	print("OK playtest Ally, tratamiento, ausencias, dificultades, equipo y demo")
	quit()
