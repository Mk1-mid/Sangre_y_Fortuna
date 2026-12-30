extends SceneTree

const R = preload("res://scripts/core/reclutamiento.gd")
const M = preload("res://scripts/core/models.gd")

func _initialize() -> void:
	probar.call_deferred()

func buscar(hub: Control, inicio: String) -> Button:
	for b: Button in hub.find_children("*","Button",true,false):
		if b.text.begins_with(inicio): return b
	return null

func probar() -> void:
	create_timer(15).timeout.connect(quit.bind(1))
	var s: Variant = root.get_node("GameState")
	var perfil: String = "reclutas_%d" % Time.get_ticks_usec()
	assert(s.nueva(perfil,preload("res://tests/plantilla.gd").DUELO))
	var lista: Array = R.disponibles(s.equipo)
	assert(lista.size()==4 and R.plazas(s.equipo)==2)
	for oferta: Dictionary in lista:
		assert(oferta.ficha.nivel in [1,2] and oferta.ficha.edad>=18 and oferta.ficha.weapon)
		assert(R.precio(s.equipo,oferta) in [172,198])
	var primera: Dictionary = lista[0]
	var costo: int = R.precio(s.equipo,primera)
	assert(s.cargar(perfil) and R.disponibles(s.equipo)==lista)
	var hub: Variant = load("res://scenes/ui/main_hub.tscn").instantiate()
	root.add_child(hub)
	for ancho: int in [1600,1280]:
		root.size = Vector2i(ancho,720)
		root.content_scale_size = root.size
		hub.mostrar(1)
		buscar(hub,"Reclutar").pressed.emit()
		await process_frame
		await process_frame
		assert(hub.centro.get_combined_minimum_size().x <= ancho-32)
	buscar(hub,"Reclutar   ·").pressed.emit()
	await process_frame
	var nombre_optativo: Variant = root.get_node("Mandos").editor
	assert(nombre_optativo.entrada.text==primera.ficha.nombre)
	nombre_optativo.volver()
	var patio: Variant = hub.find_child("Patio",true,false)
	assert(patio.activos.has(2) and patio.seleccionado==2 and patio.actores[2].yelmo.visible)
	assert(s.equipo.dinero==600-costo and s.reclutar(primera.id)==-1)
	assert(s.cargar(perfil) and R.disponibles(s.equipo).size()==3)
	var nuevo: M.Gladiador = s.equipo.gladiadores[2]
	assert(nuevo.nombre==primera.ficha.nombre and nuevo.edad==primera.ficha.edad)
	assert(nuevo.potencial==primera.ficha.potencial and nuevo.weapon.nombre==primera.ficha.weapon.nombre)
	var uid: String = nuevo.uid
	hub.renombrar(nuevo)
	var editor: Variant = root.get_node("Mandos").editor
	editor.entrada.text = "Pepe"
	editor.confirmar()
	assert(s.cargar(perfil))
	nuevo = s.equipo.gladiadores[2]
	assert(nuevo.nombre=="Pepe" and nuevo.uid==uid)
	nuevo.ganar_xp(nuevo.xp_para_siguiente_nivel())
	assert(s.progreso.valor("auto_nivel_up")==1)
	assert(s.reclutar(lista[1].id)==3)
	var saldo: int = s.equipo.dinero
	assert(s.reclutar(lista[2].id)==-1 and s.equipo.dinero==saldo)
	hub.mostrar(1,hub.RECLUTAR)
	assert(buscar(hub,"Sin plazas").disabled and not s.ampliar_barracas())
	s.equipo.dinero = 1000
	assert(s.ampliar_barracas() and R.plazas(s.equipo)==2 and s.equipo.dinero==0)
	assert(s.reclutar(lista[2].id)==-1)
	s.datos.puntos_liga = 500
	assert(s.cerrar_dia(false) and s.cargar(perfil))
	assert(s.equipo.literas==3 and s.reclutar(lista[2].id)==-1)
	for oferta: Dictionary in R.disponibles(s.equipo):
		assert(int(oferta.ficha.nivel) in [4,5],str(oferta.ficha.nivel))
	for g: M.Gladiador in s.equipo.gladiadores:
		g.ocupacion = "ocupado"
		g.razon_ocupacion = "cantera"
	assert(not R.emergencia(s.equipo))
	for g: M.Gladiador in s.equipo.gladiadores:
		g.ocupacion = "medico"
		g.razon_ocupacion = "curacion"
	assert(R.emergencia(s.equipo) and R.plazas(s.equipo)==2)
	s.equipo.gladiadores[0].estado = "muerto"
	s.equipo.gladiadores[0].hp_actual = 0
	assert(R.plazas(s.equipo)==3)
	for vista: int in [0,-4]:
		hub.mostrar(0,vista)
		assert(buscar(hub,"Sin luchadores"))
	for g: M.Gladiador in s.equipo.gladiadores:
		g.estado = "muerto"
		g.hp_actual = 0
	hub.mostrar(0,-4)
	assert(R.plazas(s.equipo)==6)
	buscar(hub,"Sin luchadores").pressed.emit()
	assert(R.disponibles(s.equipo).size()==5)
	buscar(hub,"Reclutar   ·   0 oro").pressed.emit()
	assert(s.cargar(perfil) and not R.emergencia(s.equipo) and s.equipo.dinero==0)
	assert(s.equipo.gladiadores.size()==5 and R.disponibles(s.equipo).size()==4)
	s.equipo.dinero = 5000
	assert(s.ampliar_barracas() and s.ampliar_barracas() and not s.ampliar_barracas())
	assert(s.equipo.espacios_totales==10 and s.equipo.dinero==1500)
	for i: int in 9:
		s.equipo.gladiadores.append(M.Gladiador.new({"nombre":"Tito","tipo":"Hoplomachus"}))
	hub.mostrar(0,-4)
	await process_frame
	await process_frame
	patio = hub.find_child("Patio",true,false)
	assert(patio.activos.size()==10 and R.plazas(s.equipo)==0)
	for actor: Node2D in patio.actores.values():
		assert(Rect2(Vector2.ZERO,patio.size).has_point(actor.position))
	assert(DirAccess.remove_absolute(root.get_node("SaveManager").ruta(perfil))==OK)
	print("OK reclutas, rotación, liga, equipo, guardado, literas, emergencia y patio")
	quit(0)
