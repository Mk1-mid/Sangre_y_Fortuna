extends SceneTree

const C = preload("res://scripts/core/catalogo.gd")

func _initialize() -> void:
	prueba.call_deferred()

func pulsar(p: Node, inicio: String) -> void:
	for b: Button in p.find_children("*","Button",true,false):
		if b.text.begins_with(inicio) and not b.disabled:
			b.pressed.emit()
			return
	assert(false,inicio)

func prueba() -> void:
	create_timer(5).timeout.connect(quit.bind(1))
	root.size = Vector2i(1280,720)
	root.content_scale_size = root.size
	var s: Variant = root.get_node("GameState")
	var perfil: String = "equipo_test_%d" % Time.get_ticks_usec()
	var cfg: String = "user://"+perfil+".cfg"
	assert(s.nueva(perfil,preload("res://tests/plantilla.gd").DUELO))
	s.equipo.dinero = 5000
	assert(s.jornada.mejorar("herrero"))
	assert(s.comerciar(C.ITEMS[3],false))
	var hub: Variant = load("res://scenes/ui/main_hub.tscn").instantiate()
	root.add_child(hub)
	hub.mostrar(1,3)
	pulsar(hub,"Equipar a")
	pulsar(hub,"Velox")
	assert(s.cargar(perfil))
	var g: Variant = s.equipo.gladiadores[1]
	assert(g.weapon.nombre == "Tridente Romano" and g.ataque_total() == g.attack+8)
	assert(s.datos.inventario["4"] == 0 and not s.comerciar(C.ITEMS[3],true))
	for id: int in [1,15,27,29]:
		assert(s.comerciar(C.ITEMS[id-1],false))
	hub.ver(1,-2)
	pulsar(hub,"Equipar")
	assert(g.weapon.arquetipo == "daga" and s.datos.inventario["4"] == 1)
	hub.usar(g,"4",false)
	hub.usar(g,"15",false)
	assert(g.defensa_total() == g.defense+5 and g.extra_hp() == 15)
	hub.usar(g,"27",false)
	assert(s.datos.inventario["27"] == 1)
	g.hp_actual -= 20
	hub.usar(g,"27",false)
	assert(g.hp_actual == g.hp and s.datos.inventario["27"] == 0)
	hub.usar(g,"29",false)
	g.aprendidas = preload("res://scripts/combat/habilidades.gd").originales(g.tipo)
	hub.ver(1,-3)
	pulsar(hub,"Equipada")
	await process_frame
	await process_frame
	assert(hub.centro.get_combined_minimum_size().x <= 1248)
	assert(s.cargar(perfil))
	g = s.equipo.gladiadores[1]
	assert(g.desactivadas.size() == 1 and g.ataque_total() == g.attack+18)
	for n: int in 2:
		s.duelo = s.Duelo.new(g,1,0,0)
		var arena: Variant = load("res://scenes/arena/arena.tscn").instantiate()
		arena.archivo_opciones = cfg
		root.add_child(arena)
		var f: Variant = arena.manager.luchadores[0]
		assert(f.alcance == 186 and f.habilidades.lista.size() == 4)
		assert(arena.linea_ataque == (n == 0))
		if n == 0:
			arena.acciones.get_child(2).button_pressed = false
		arena.queue_free()
	s.duelo.vida[1] = 0
	s.finalizar()
	assert(s.cargar(perfil))
	g = s.equipo.gladiadores[1]
	assert(g.pociones.is_empty() and g.weapon.arquetipo == "tridente")
	assert(DirAccess.remove_absolute(cfg) == OK)
	assert(DirAccess.remove_absolute(root.get_node("SaveManager").ruta(perfil)) == OK)
	print("OK Velox, inventario, alcance, pociones, selección y preferencias")
	quit(0)
