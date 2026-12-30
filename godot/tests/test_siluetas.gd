extends SceneTree

const E = preload("res://scripts/core/equipamiento.gd")
const M = E.M

func _initialize() -> void:
	create_timer(40).timeout.connect(quit.bind(1))
	probar.call_deferred()

func foto(id: String) -> void:
	await process_frame
	await process_frame
	if "--captura" in OS.get_cmdline_user_args():
		await create_timer(0.35).timeout
		await RenderingServer.frame_post_draw
		assert(root.get_texture().get_image().save_png("res://.godot/"+id+str(root.size.x)+".png")==OK)

func lesionar(a: Variant,i: int,zona: String,n: float) -> void:
	var t: Variant = a.duelo.traumas[i]
	t.ultima=zona
	t.puntos[zona]=n
	t.mezcla=Vector3i(100,0,0)
	a.manager.resolver_lesion(a.manager.luchadores[i],{})
	a.actualizar_arte()

func probar() -> void:
	seed(305)
	var s: Variant = root.get_node("GameState")
	var perfil: String = "silueta_%d"%Time.get_ticks_usec()
	assert(s.nueva(perfil,preload("res://tests/plantilla.gd").DUELO))
	for ancho: int in [1280,1600]:
		root.size=Vector2i(ancho,ancho*9/16)
		root.content_scale_size=root.size
		await process_frame
		var g: M.Gladiador = M.Gladiador.new(s.equipo.gladiadores[0].serializar())
		g.fuerza=40
		g.hp=160
		g.hp_actual=160
		var bolsa: Dictionary = {"inventario":{"13":1,"19":1,"1":1,"26":1,"35":1}}
		for id: String in ["13","26","35","19" if ancho==1280 else "1"]:
			E.aplicar(bolsa,g,id,false,id=="1")
		var antes: String = JSON.stringify(g.serializar())
		s.equipo.gladiadores[0]=g
		s.duelo=s.Duelo.new(g,0,0,2)
		var a: Variant = load("res://scenes/arena/arena.tscn").instantiate()
		a.pausa=true
		root.add_child(a)
		await process_frame
		a.manager.luchadores[0].position=a.size/2-Vector2(104,0)
		a.manager.luchadores[1].position=a.size/2+Vector2(104,0)
		a.actualizar_arte()
		for figura: BaseButton in a.siluetas:
			assert(figura.size.y>=56 and figura.size.x>=56 and Rect2(Vector2.ZERO,a.size).encloses(figura.get_rect()))
		lesionar(a,0,"pierna_der",27)
		lesionar(a,0,"torso",45)
		lesionar(a,0,"brazo_izq",61)
		lesionar(a,1,"cabeza",64)
		assert(a.tambaleo[1]>0)
		lesionar(a,0,"brazo_der",90)
		a.duelo.vida[0]=a.duelo.actores[0][1]*0.4
		a.contacto(0,"−18")
		a.manager.luchadores[0].manos.avanzar(0.3)
		a.reloj=0.3
		a.actualizar_arte()
		assert(a.caidos.size()==1 and a.alertas_lesion[0].texto=="Cambio de mano")
		assert(a.siluetas[0].grados.brazo_der==4 and not a.cuerpos[0].escudo.visible)
		a.siluetas[0].button_pressed=true
		await foto("lesion")
		a.siluetas[0].button_pressed=false
		a.reloj=1
		a.manager.luchadores[0].manos.avanzar(0.3)
		a.actualizar_arte()
		assert(a.caidos.size()==1)
		lesionar(a,0,"brazo_izq",90)
		a.contacto(0,"−7")
		assert(a.caidos.size()==2 and "incapacidad técnica" in a.remate and a.duelo.vida[0]>0)
		assert(JSON.stringify(g.serializar())==antes)
		a.pausa=false
		for paso: int in 65: a.simular(1.0/60)
		a.pausa=true
		assert(a.resultado.begins_with("Derrota") and g.hp_actual>0 and g.weapon,str([a.resultado,g.hp_actual,g.weapon,a.caida_final]))
		a.actualizar_arte()
		await foto("tecnica")
		a.free()
	assert(DirAccess.remove_absolute(root.get_node("SaveManager").ruta(perfil))==OK)
	print("OK siluetas, cambio de mano, piezas caídas e incapacidad a 1280×720 y 1600×900")
	quit()
