extends SceneTree

const M=preload("res://scripts/core/models.gd")
const E=preload("res://scripts/core/equipamiento.gd")
var a: Variant

func _initialize() -> void:
	create_timer(60).timeout.connect(quit.bind(1))
	probar.call_deferred()

func foto(nombre: String) -> bool:
	a.actualizar_arte()
	a.camara.force_update_scroll()
	await process_frame
	assert(root.content_scale_size==Vector2i(1600,900))
	assert(root.get_stretch_transform().get_scale().is_equal_approx(Vector2.ONE*root.size.x/1600.0))
	if "--captura" in OS.get_cmdline_user_args():
		await create_timer(0.28).timeout
		await RenderingServer.frame_post_draw
		var img: Image=root.get_texture().get_image()
		assert(img.get_size()==root.size)
		assert(img.save_png("res://../docs/capturas/f24_%s_%d.png"%[nombre,root.size.x])==OK)
	return true

func probar() -> void:
	var s: Variant=root.get_node("GameState")
	for ancho: int in [1600,1280]:
		root.size=Vector2i(ancho,ancho*9/16)
		await process_frame
		var g: M.Gladiador=M.Gladiador.new({"nombre":"Ferox","tipo":"Murmillo","id_gladiador":"GLD-000001","fuerza":40,"hp":200,"hp_actual":200})
		for id: String in ["13","19","26","35"]: E.aplicar({"inventario":{id:1}},g,id,false)
		s.duelo=s.Duelo.new(g,0,0,2)
		a=load("res://scenes/arena/arena.tscn").instantiate()
		a.pausa=true
		root.add_child(a)
		await process_frame
		a.azar_visual.seed=54
		a.manager.luchadores[0].position=a.size/2-Vector2(78,9)
		a.manager.luchadores[1].position=a.size/2+Vector2(78,9)
		a.actualizar_arte()
		a.seguir(1)
		var zoom: float=a.camara.zoom.x
		var hp: float=a.duelo.vida[0]
		a.contacto(0,"Bloqueo")
		assert(a.efectos.back().tipo==3 and a.manchas.is_empty())
		a.contacto(0,"Esquiva")
		assert(a.efectos.back().polvo)
		for k: int in 3:
			a.efectos.clear()
			a.duelo.traumas[0].mezcla=[Vector3i(90,10,0),Vector3i(10,90,0),Vector3i(0,0,100)][k]
			a.contacto(0,"−10")
			assert(a.efectos[0].tipo==k)
		a.efectos.clear()
		a.duelo.traumas[0].mezcla=Vector3i(90,10,0)
		a.manager.luchadores[1].maquina.cambiar(a.E.GOLPEAR,0.13)
		a.duelo.vida[0]-=34
		hp-=34
		a.contacto(0,"¡Crítico! −34")
		var pausa: float=a.impacto
		a.simular(0.02)
		assert(a.impacto==pausa and pausa>=0.09)
		a.pausa=false
		a.simular(0.03)
		a.pausa=true
		assert(a.reloj==0 and a.impacto<pausa)
		a.seguir(0.17)
		assert(a.camara.zoom.x>zoom)
		a.escenario.entusiasmo-=0.22
		for fx: Dictionary in a.efectos: fx.t=0.125
		assert(await foto("critico"))
		a.impacto=0
		a.manager.luchadores[1].maquina.cambiar(a.E.GUARDIA,0.3)
		a.manager.luchadores[0].estados.aplicar("ruptura","Falx")
		a.actualizar_arte()
		assert(a.impacto>=0.08)
		a.impacto=0
		a.actualizar_arte()
		assert(a.impacto==0)
		a.efectos.clear()
		var t: Variant=a.duelo.traumas[0]
		t.ultima="brazo_der"
		t.puntos.brazo_der=92
		a.manager.resolver_lesion(a.manager.luchadores[0],{})
		a.actualizar_arte()
		assert(a.impacto>=0.11 and a.escenario.entusiasmo>1 and a.caidos.size()==1)
		a.reloj=0.36
		a.restante=0
		a.tiempo_efecto=0
		a.escenario.entusiasmo-=0.36
		a.actualizar_arte()
		assert(a.efectos.back().polvo and a.duelo.vida[0]==hp)
		for fx: Dictionary in a.efectos: fx.t=0.18
		assert(await foto("traspaso"))
		a.efectos.clear()
		a.tiempo_visual+=1.35
		a.duelo.vida[1]=0
		a.contacto(1,"−20")
		a.caida_final=0.38
		a.seguir(0.48)
		assert(a.escenario.entusiasmo>1.5)
		a.escenario.entusiasmo-=0.3
		assert(await foto("remate"))
		a.free()
		s.duelo=null
	print("OK F2.4 · impactos, pausa, transferencia, público y escala real")
	quit()
