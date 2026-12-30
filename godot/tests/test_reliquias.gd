extends SceneTree

const E = preload("res://scripts/core/equipamiento.gd")
const M = preload("res://scripts/core/models.gd")
const D = preload("res://scripts/core/duelo.gd")
const Motor = preload("res://scripts/combat/combat_manager.gd")

func _initialize() -> void:
	create_timer(15).timeout.connect(quit.bind(1))
	probar.call_deferred()

func contacto(id: String) -> bool:
	var g: M.Gladiador = M.Gladiador.new({"tipo":E.clases(id)[0]})
	var inv: Dictionary = {"inventario":{"13":1}}
	inv.inventario[id] = 1
	var izq: bool = id=="103"
	if izq: E.aplicar(inv,g,"13")
	E.aplicar(inv,g,id,false,izq)
	var m: Motor = Motor.new()
	root.add_child(m)
	var d: D = D.new(g,0,0,0)
	m.iniciar(d,Rect2(0,0,1160,400))
	var a: Motor.F = m.luchadores[0]
	var b: Motor.F = m.luchadores[1]
	var avisos: Array[String] = []
	m.habilidad.connect(func(_i: int, nombre: String) -> void: avisos.append(nombre))
	d.actores[1][6] = 0
	d.actores[1][3] = 40
	d.vida[0] = 10
	d.vida[1] = 1000
	a.stamina.valor = 20
	if id=="101":
		b.frente = Vector2.LEFT
		b.maquina.cambiar(Motor.F.Estado.GUARDIA,1)
	# Una esquiva no consume el efecto. Repetir la misma tirada tras activarlo.
	d.actores[1][6] = 100
	m.contacto(a,b,izq)
	assert(m.activadas[0].is_empty())
	d.actores[1][6] = 0
	d.actores[0][5] = 100 if id=="104" else 0
	seed(3006)
	m.contacto(a,b,izq)
	assert(d.vida[1]<1000 and m.activadas[0].has(id),id)
	var primero: float = 1000-d.vida[1]
	if id in ["101","105"]: assert(b.estados.tiene("ruptura"))
	if id=="104": assert(b.estados.tiene("vulnerabilidad"))
	if izq: assert(a.stamina.valor==38)
	d.actores[0][5] = 100 if id=="104" else 0
	seed(3006)
	m.contacto(a,b,izq)
	var segundo: float = 1000-d.vida[1]-primero
	if id=="102": assert(is_equal_approx(primero,segundo*1.2))
	if id=="105": assert(primero>segundo)
	assert(avisos.count(E.R.EFECTOS[id])==1)
	m.free()
	return true

func probar() -> void:
	seed(306)
	for id: String in E.R.EFECTOS:
		if not contacto(id):
			quit(1)
			return
	var s: Variant = root.get_node("GameState")
	var perfil: String = "reliquias_%d" % Time.get_ticks_usec()
	assert(s.nueva(perfil,preload("res://tests/plantilla.gd").DUELO))
	var g: M.Gladiador = s.equipo.gladiadores[0]
	s.duelo = D.new(g,0,3,0)
	s.duelo.vida[1] = 0
	assert("Falx Dacia" in s.finalizar() and s.finalizar()=="")
	for i: int in 4: assert(E.tributo(s.datos,s.equipo)!="")
	assert(E.tributo(s.datos,s.equipo)=="")
	assert(not s.comerciar(E.C.ITEMS[102],true))
	E.aplicar(s.datos,g,"103")
	assert(g.weapon.es_historica and g.weapon.max_nivel_mejora==0)
	s.duelo = D.new(g,0,0,1)
	s.duelo.vida[1] = 0
	assert(s.finalizar()!="" and s.finalizar()=="")
	assert(g.weapon.cronica.victorias==1)
	E.aplicar(s.datos,g,"103",true)
	assert(s.guardar() and s.cargar(perfil))
	var hub: Variant = load("res://scenes/ui/main_hub.tscn").instantiate()
	root.add_child(hub)
	for ancho: int in [1280,1600]:
		root.size = Vector2i(ancho,720)
		root.content_scale_size = root.size
		hub.mostrar(1,3)
		await process_frame
		await process_frame
		assert(hub.centro.get_combined_minimum_size().x<=ancho-32)
	var nuevo: M.Gladiador = M.Gladiador.new({"tipo":"Secutor","nombre":"Titus"})
	s.equipo.gladiadores.append(nuevo)
	E.aplicar(s.datos,nuevo,"103")
	assert(s.guardar() and s.cargar(perfil))
	var h: Dictionary = s.equipo.gladiadores.back().weapon.cronica
	assert(h.propietarios==["Ferox","Titus"] and h.victorias==1 and "Retiarius" in h.derrotados[0])
	hub.seleccionado = s.equipo.gladiadores.size()-1
	for ancho: int in [1280,1600]:
		root.size = Vector2i(ancho,720)
		root.content_scale_size = root.size
		hub.mostrar(0,-2)
		await process_frame
		await process_frame
		assert(hub.centro.get_combined_minimum_size().x<=ancho-32)
	nuevo = s.equipo.gladiadores.back()
	nuevo.estado = "muerto"
	E.recuperar_reliquias(s.datos,nuevo)
	assert(nuevo.weapon==null and s.datos.reservas["103"].back().cronica.caidos==["Titus"])
	assert(DirAccess.remove_absolute(root.get_node("SaveManager").ruta(perfil))==OK)
	print("OK cinco reliquias, activación única, tributo, inventario y sucesión")
	quit()
