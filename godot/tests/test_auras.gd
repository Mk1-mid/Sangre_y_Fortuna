extends SceneTree

const M = preload("res://scripts/core/models.gd")
const D = preload("res://scripts/core/duelo.gd")
const A = preload("res://scenes/arena/auras.gd")
const E = preload("res://scripts/combat/state_machine.gd")

func _initialize() -> void:
	probar.call_deferred()

func foto(nombre: String) -> void:
	if "--captura" not in OS.get_cmdline_user_args(): return
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png("res://../docs/capturas/arena_"+nombre+".png")==OK)

func probar() -> void:
	create_timer(15).timeout.connect(quit.bind(1))
	assert(A.color_de({"CURACION":0.1})==A.VERDE)
	assert(A.color_nombre("Último Bastión")==A.ACERO)
	assert(A.color_nombre("Momento Mortal")==A.NARANJA)
	assert(A.color_nombre("Desaparición")==A.AZUL)
	assert(A.color_nombre("Furia Gladiatoria")==A.ROJO)
	var s: Variant = root.get_node("GameState")
	var perfil: String = "auras_%d" % Time.get_ticks_usec()
	assert(s.nueva(perfil,preload("res://tests/plantilla.gd").DUELO))
	var g: M.Gladiador = s.equipo.gladiadores[0]
	g.aprendidas = preload("res://scripts/combat/habilidades.gd").originales(g.tipo)
	var d: D = D.new(g,0,0,1)
	s.duelo = d
	var arena: Variant = load("res://scenes/arena/arena.tscn").instantiate()
	root.add_child(arena)
	arena.pausa = true
	var a: Variant = arena.manager.luchadores[0]
	var b: Variant = arena.manager.luchadores[1]
	d.vida[0] = 22
	b.habilidades.contadores.CRITICOS_PROPIOS = 2
	a.position = Vector2(430,430)
	b.position = Vector2(850,430)
	arena.manager.actualizar(a)
	arena.manager.actualizar(b)
	arena.actualizar_arte()
	assert(arena.auras[0]["Furia Desatada"].tono==A.ROJO)
	assert(arena.auras[1]["Ráfaga de Velocidad"].tono==A.AZUL)
	assert(arena.cuerpos[0].cuerpo.material != arena.cuerpos[1].cuerpo.material)
	await create_timer(0.3).timeout
	assert(arena.acciones.get_global_rect().end.x<=arena.size.x)
	arena.tiempo_visual = 0.14
	arena.actualizar_arte()
	await foto("auras")
	for i: int in 3: arena.manager.fin_ataque(a)
	for i: int in 4: arena.manager.fin_ataque(b)
	arena.manager.actualizar(a)
	arena.manager.actualizar(b)
	arena.actualizar_arte()
	assert(arena.auras[1].is_empty() and arena.cuerpos[1].cuerpo.material==null)
	b.position = a.position+Vector2(90,0)
	await physics_frame
	await physics_frame
	d.vida[1] = 1
	d.actores[1][6] = 0
	d.actores[0][5] = 100
	a.maquina.cambiar(E.GOLPEAR,0.1)
	arena.manager.resolver(a,b)
	assert(d.terminado() and a.habilidades.duraciones["Furia Desatada"]==0)
	assert(arena.tono_golpe==A.NARANJA and arena.remate.contains("Furia Desatada"))
	assert(arena.remate.contains("Ferox") and arena.remate.contains("crítico"))
	arena.actualizar_arte()
	assert(arena.auras[0].is_empty())
	arena.pausa = false
	await create_timer(1.3).timeout
	assert(d.liquidado and arena.resultado.begins_with("Victoria"))
	await foto("remate")
	assert(DirAccess.remove_absolute(root.get_node("SaveManager").ruta(perfil))==OK)
	s.duelo = null
	arena.queue_free()
	print("OK auras, identidad de ambos luchadores, expiración y remate con último uso")
	quit(0)
