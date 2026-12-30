extends SceneTree

const Arte = preload("res://scenes/arena/legionario.gd")
const D = preload("res://scripts/core/duelo.gd")
const M = preload("res://scripts/core/models.gd")
const F = preload("res://scripts/combat/fighter.gd")
const Coliseo = preload("res://scenes/arena/coliseo.gd")

func _initialize() -> void:
	probar.call_deferred()

func probar() -> void:
	create_timer(15).timeout.connect(quit.bind(1))
	assert(ProjectSettings.get_setting("rendering/textures/canvas_textures/default_texture_filter") == 0)
	for tipo: Array in D.TIPOS:
		var sprite: Arte = Arte.new()
		root.add_child(sprite)
		sprite.preparar(tipo[0],false)
		for pose: String in Arte.ESTADOS:
			for fase: int in 4:
				sprite.posar(pose,fase,"tridente",186,Vector2.RIGHT)
				assert(sprite.cuerpo.texture.get_size() == Vector2(96,96))
				assert(sprite.cuerpo.texture.get_size()*sprite.cuerpo.scale == Vector2(48,48))
				assert(sprite.escudo.texture and sprite.arma.texture)
		var retrato: TextureRect = Arte.retrato(tipo[0])
		sprite.posar("idle",0,"daga",90,Vector2.LEFT)
		assert(retrato.texture.atlas == Arte.cuadro(tipo[0],false,"idle",0)[0])
		assert(retrato.texture.atlas != sprite.cuerpo.texture)
		assert(sprite.scale == Vector2(-2,2))
		retrato.free()
		sprite.free()
	for k: String in F.ALCANCES:
		assert(not Arte.arma_pixel(k,roundi(F.ALCANCES[k]/4.0)).is_empty())
	var col: Coliseo = Coliseo.new()
	for dim: Vector2 in [Vector2(1280,720),Vector2(1600,720),Vector2(1280,960)]:
		col.construir(dim)
		assert(col.publico.size() == 3)
	var s: Variant = root.get_node("GameState")
	s.duelo = D.new(M.Gladiador.new({"nombre":"Ferox","tipo":"Murmillo"}),0,0,1)
	change_scene_to_file("res://scenes/arena/arena.tscn")
	await scene_changed
	var arena: Variant = current_scene
	arena.pausa = true
	var a: Variant = arena.manager.luchadores[0]
	var b: Variant = arena.manager.luchadores[1]
	arena.seguir(1.0)
	var lejos: float = arena.camara.zoom.x
	a.position = arena.size/2+Vector2(120,0)
	b.position = a.position+Vector2(110,0)
	arena.seguir(1.0)
	var cerca: float = arena.camara.zoom.x
	assert(cerca > lejos and arena.camara.position.x > arena.size.x/2)
	assert(arena.mundo(b.position).distance_to(arena.mundo(a.position)) == 55)
	var vida: float = s.duelo.vida[1]
	s.duelo.vida[1] = 0
	arena.seguir(1.0)
	assert(arena.camara.zoom.x > cerca)
	s.duelo.vida[1] = vida
	if "--captura" in OS.get_cmdline_user_args():
		arena.camara.position = arena.size/2
		arena.camara.zoom = Vector2.ONE*0.94
		arena.modulate.a = 1.0
		arena.manager.luchadores[0].position = Vector2(435,345)
		arena.manager.luchadores[1].position = Vector2(845,399)
		arena.actualizar_arte()
		await create_timer(0.35).timeout
		await RenderingServer.frame_post_draw
		assert(root.get_texture().get_image().save_png("res://../docs/capturas/arena_pixel.png") == OK)
		s.duelo = null
		s.perfil = "Ludus"
		s.equipo = M.Equipo.new({"dinero":5000})
		s.equipo.gladiadores.append(M.Gladiador.new({"nombre":"Ferox","tipo":"Murmillo"}))
		s.equipo.gladiadores.append(M.Gladiador.new({"nombre":"Velox","tipo":"Retiarius"}))
		change_scene_to_file("res://scenes/ui/main_hub.tscn")
		await scene_changed
		current_scene.call("mostrar",0,-4)
		await create_timer(0.35).timeout
		await RenderingServer.frame_post_draw
		assert(root.get_texture().get_image().save_png("res://../docs/capturas/ludus_pixel.png") == OK)
	print("OK pixel art: 5 arquetipos, 6 estados, 8 armas, 3 formatos y seguimiento de cámara")
	quit(0)
