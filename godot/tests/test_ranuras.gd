extends SceneTree

const M = preload("res://scripts/core/models.gd")
const E = preload("res://scripts/core/equipamiento.gd")
const Arte = preload("res://scenes/arena/legionario.gd")

func _initialize() -> void:
	probar.call_deferred()

func foto(nombre: String) -> void:
	await process_frame
	await process_frame
	if "--captura" not in OS.get_cmdline_user_args(): return
	await create_timer(0.35).timeout
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png("res://../docs/capturas/"+nombre+".png")==OK)

func comprobar_catalogo() -> void:
	assert(E.C.ITEMS.size()==E.DATOS.size())
	for i: int in E.C.ITEMS.size():
		var item: Array = E.C.ITEMS[i]
		assert(item[0]==str(i+1) and E.id_de(item[1])==item[0])
	for tipo: String in E.CLASES:
		var g: M.Gladiador = M.Gladiador.new({"tipo":tipo})
		for tier: int in range(1,5):
			var disponibles: Dictionary = {}
			for item: Array in E.C.ITEMS:
				var id: String = item[0]
				if E.DATOS[id].get("tier",0)!=tier or item[3]>tier: continue
				if E.bloqueo(g,id)=="": disponibles[E.ranura(id)] = true
			assert(disponibles.has_all(["weapon","casco","armor"]),tipo+str(tier))
			assert(disponibles.has("escudo")==(tipo!="Retiarius"))
	for id: String in ["36","19","37","38"]:
		var g: M.Gladiador = M.Gladiador.new({"tipo":"Secutor"})
		var datos: Dictionary = {"inventario":{"8":1}}
		datos.inventario[id] = 1
		E.aplicar(datos,g,id)
		assert(g.escudo and datos.inventario[id]==0)
		E.aplicar(datos,g,"8")
		assert(not g.escudo and datos.inventario[id]==1)
		assert(E.aplicar(datos,g,id).contains("dos manos"))

func verificar_perfil(panel: Control) -> void:
	var encontrado: bool = false
	for l: Label in panel.find_children("*","Label",true,false):
		if l.text=="Cortante 70 % · Contundente 30 %":
			encontrado = true
			var ancho: float = l.get_theme_font("font").get_string_size(l.text,HORIZONTAL_ALIGNMENT_LEFT,-1,l.get_theme_font_size("font_size")).x
			assert(l.size.x>=ancho)
	assert(encontrado)

func probar() -> void:
	comprobar_catalogo()
	create_timer(20).timeout.connect(quit.bind(1))
	var s: Variant = root.get_node("GameState")
	var perfil: String = "ranuras_%d" % Time.get_ticks_usec()
	var sm: Variant = root.get_node("SaveManager")
	for tipo: String in E.CLASES:
		assert((tipo in E.clases("13")) == (tipo in ["Murmillo","Secutor","Thraex"]))
		assert((tipo in E.clases("8")) == (tipo in ["Murmillo","Secutor"]))
		assert((tipo in E.clases("19")) == (tipo!="Retiarius"))
	for id: String in E.DATOS:
		assert(Arte.pieza(id).get_width()>0)
	var viejo: Dictionary = M.Equipo.new({"dinero":5000}).serializar()
	for tipo: String in ["Murmillo","Retiarius","Thraex"]:
		var ficha: Dictionary = M.Gladiador.new({"tipo":tipo,"nombre":"Ferox" if tipo=="Murmillo" else tipo}).serializar()
		ficha.erase("casco")
		ficha.erase("escudo")
		ficha.armor = {"nombre":"Escudo Imperial","defense":10,"peso":2,"marca":"original"}
		if tipo=="Thraex": ficha.armor.nombre = "Armadura Espartana"
		viejo.gladiadores.append(ficha)
	viejo.inventario = {"8":1,"13":1,"22":1,"25":1,"4":1}
	viejo.facilities = {"herrero_nivel":4}
	var e: M.Equipo = sm.desde_json(JSON.stringify(viejo))
	s.asignar(e,e.serializar())
	s.perfil = perfil
	var g: M.Gladiador = e.gladiadores[0]
	assert(g.escudo and not g.armor and e.gladiadores[2].casco.nombre=="Casco corintio")
	assert(not e.gladiadores[1].escudo and s.datos.inventario["19"]==1)
	E.aplicar(s.datos,e.gladiadores[1],"13")
	assert(s.datos.inventario["13"]==1)
	for id: String in ["25","22","13"]: E.aplicar(s.datos,g,id)
	assert(g.defensa_total()==g.defense+60 and g.extra_hp()==50)
	E.aplicar(s.datos,g,"8")
	assert(not g.escudo and s.datos.inventario["19"]==2 and g.casco and g.armor)
	assert(E.aplicar(s.datos,g,"19").contains("dos manos") and s.datos.inventario["19"]==2)
	assert(s.guardar() and s.cargar(perfil))
	g = s.equipo.gladiadores[0]
	E.aplicar(s.datos,g,"13")
	E.aplicar(s.datos,g,"19")
	assert(s.guardar() and s.cargar(perfil))
	g = s.equipo.gladiadores[0]
	assert(g.escudo.serializar().marca=="original" and s.datos.inventario["19"]==1)
	assert(g.defensa_total()==g.defense+60 and g.weapon.arquetipo=="hacha")
	assert(DirAccess.remove_absolute(sm.ruta(perfil))==OK)
	s.perfil = "Villa Aurelia"
	var hub: Variant = load("res://scenes/ui/main_hub.tscn").instantiate()
	root.add_child(hub)
	hub.mostrar(1,0)
	await foto("mercado")
	verificar_perfil(hub.centro)
	assert(hub.centro.get_combined_minimum_size().x<=1248)
	hub.filtrar("Retiarius")
	for l: Label in hub.find_children("*","Label",true,false):
		assert(not l.text.contains("Hacha"))
	hub.mostrar(1,3)
	hub.abrir_categoria("Armas")
	await foto("inventario")
	assert(hub.centro.get_combined_minimum_size().x<=1248)
	hub.ver(0,-2)
	await foto("equipo")
	verificar_perfil(hub.centro)
	assert(hub.centro.get_combined_minimum_size().x<=1248)
	root.size = Vector2i(1600,720)
	root.content_scale_size = root.size
	hub.mostrar(1,1)
	await foto("armaduras")
	assert(hub.centro.get_combined_minimum_size().x<=1568)
	root.size = Vector2i(1280,720)
	root.content_scale_size = root.size
	hub.queue_free()
	s.duelo = s.Duelo.new(g,0,0,1)
	var arena: Variant = load("res://scenes/arena/arena.tscn").instantiate()
	root.add_child(arena)
	arena.pausa = true
	var actor: Arte = arena.cuerpos[0]
	assert(actor.yelmo.visible and actor.peto.visible and actor.escudo.visible)
	await foto("arena_equipo")
	actor.atuendo = {"armor":"","escudo":false,"casco":false}
	actor.posar("idle",0,"hacha_grande",152,Vector2.RIGHT)
	assert(not actor.escudo.visible and not actor.peto.visible and not actor.yelmo.visible)
	print("OK migración, restricciones, reservas, tres piezas, equipo visible y filtros")
	quit(0)
