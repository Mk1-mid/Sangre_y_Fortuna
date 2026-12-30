extends SceneTree

const C=preload("res://scripts/core/campana.gd")
var s: Variant

func _initialize() -> void:
	create_timer(60).timeout.connect(quit.bind(1))
	probar.call_deferred()

func disputar(gana: bool,nivel: int) -> void:
	s.datos.evento_pendiente=-1
	s.duelo=s.Duelo.new(s.equipo.gladiadores[0],0,nivel,1)
	if gana:
		s.duelo.vida[1]=0
	else:
		s.duelo.causa_final="incapacidad"
		s.duelo.vencedor=1
	assert(s.finalizar()!="" and s.finalizar()=="")

func probar() -> void:
	s=root.get_node("GameState")
	var perfil: String="Roma_%d"%Time.get_ticks_usec()
	for op: String in ["libre","sucesion","nueva"]:
		var nombre: String="Casa de los Laureles" if op=="sucesion" and "--captura" in OS.get_cmdline_user_args() and not FileAccess.file_exists(root.get_node("SaveManager").ruta("Casa de los Laureles")) else perfil+op
		assert(s.nueva(nombre,preload("res://tests/plantilla.gd").DUELO))
		s.datos.puntos_liga=420
		disputar(true,3)
		assert(not s.datos.has("corona") and s.cargar(nombre))
		assert(C.disponible(s.datos))
		disputar(false,3)
		assert(s.cargar(nombre) and C.disponible(s.datos))
		disputar(true,1)
		assert(s.cargar(nombre) and C.disponible(s.datos))
		s.datos.dia=145
		var veterano: Dictionary=s.equipo.gladiadores[1].serializar()
		veterano.nombre="Magnus"
		veterano.id_gladiador="GLD-000003"
		veterano.retiro_dia=120
		veterano.motivo_retiro="doctore"
		veterano.carrera.prestigio=100
		veterano.combates_ganados=37
		veterano.combates_totales=42
		veterano.carrera.mejor=9
		s.equipo.retirados.append(veterano)
		s.equipo.siguiente_id=5
		var caido: Variant=C.B.M.Gladiador.new({"id_gladiador":"GLD-000004","nombre":"Valerio","estado":"muerto","hp_actual":0})
		s.equipo.gladiadores.append(caido)
		var despedida: Variant=s.Duelo.new(s.equipo.gladiadores[0],0,3,1)
		despedida.ceremonial=true
		despedida.vida[1]=0
		C.registrar(s.datos,s.equipo.gladiadores[0],despedida)
		assert(not s.datos.has("corona"))
		s.equipo.gladiadores[0].carrera.prestigio=95
		disputar(true,3)
		assert(s.datos.has("corona") and not C.pendiente(s.datos))
		if op=="libre":
			assert(s.cerrar_dia(true))
			s.duelo=null
		else: assert(s.cargar(nombre))
		assert(C.pendiente(s.datos) and not s.cerrar_dia(false))
		var acta: Dictionary=s.datos.corona.duplicate(true)
		assert(acta.caidos==1 and acta.retirados==1 and "Magnus" in acta.records[0])
		assert(acta.dias==145 and acta.oro==s.equipo.dinero and acta.reliquias.size()==2)
		assert(s.cargar(nombre) and s.datos.dia==146 and s.datos.corona==JSON.parse_string(JSON.stringify(acta)))
		if op=="sucesion":
			var hub: Variant=load("res://scenes/ui/main_hub.tscn").instantiate()
			root.add_child(hub)
			for ancho: int in [1280,1600]:
				root.size=Vector2i(ancho,ancho*9/16)
				root.content_scale_size=root.size
				hub.mostrar(0)
				var panel: Variant=hub.centro.get_child(0)
				panel.elegir(op)
				panel.campo.text="Lucio"
				for frame: int in 5: await process_frame
				assert(hub.centro.get_combined_minimum_size().x<=ancho-32)
				assert(panel.confirmar.get_global_rect().end.y<=ancho*9/16)
				if "--captura" in OS.get_cmdline_user_args():
					await create_timer(0.35).timeout
					await RenderingServer.frame_post_draw
					root.get_texture().get_image().save_png("res://.godot/roma%d.png"%ancho)
			hub.free()
		assert(not s.continuar_era("nueva",nombre) and not s.continuar_era("sucesion"," "))
		assert(s.continuar_era(op,perfil))
		assert(not s.continuar_era("libre"))
		if op=="nueva":
			assert(s.datos.dia==1 and not s.datos.has("corona") and s.equipo.dinero==600)
			assert(DirAccess.remove_absolute(root.get_node("SaveManager").ruta(perfil))==OK)
		assert(s.cargar(nombre) and s.datos.corona.estado==op)
		if op=="sucesion":
			var archivo: Variant=load("res://scenes/ui/main_hub.tscn").instantiate()
			root.add_child(archivo)
			archivo.mostrar(0,-18)
			await process_frame
			assert(archivo.centro.get_child(0).confirmar==null)
			archivo.free()
		disputar(true,3)
		assert(s.cargar(nombre) and s.datos.corona.oro==acta.oro and s.datos.corona.dia==145)
		assert(DirAccess.remove_absolute(root.get_node("SaveManager").ruta(nombre))==OK)
	print("OK Campeonato de Roma, archivo, recarga y tres destinos")
	quit()
