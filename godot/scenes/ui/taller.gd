extends RefCounted

const Forja = preload("res://scripts/core/forja.gd")
const E = preload("res://scripts/core/equipamiento.gd")

static func atributos(id: String,d: Dictionary) -> String:
	var base: String = "%s · %.3f peso" % [d.get("modificacion","Original"),d.peso]
	if E.ranura(id)=="weapon":
		return base+" · %d ATQ · %+d AGI · %+d CRIT" % [d.attack,d.agilidad,d.critico_bonus]
	return base+" · %d DEF · %d HP" % [d.defense,d.hp]

static func construir(ui: Control, id: String, indice: int) -> void:
	var datos: Dictionary = GameState.datos
	var nivel: int = GameState.jornada.nivel("herrero")
	var nav: HBoxContainer = ui.fila(ui.centro)
	ui.boton(nav,"Volver al herrero",ui.visitar.bind("herrero"))
	ui.boton(nav,"Ver materiales",ui.abrir_categoria.bind("Materiales"))
	ui.boton(nav,"Inventario",ui.abrir_categoria.bind("Armas"))
	ui.texto(ui.centro,"FORJA   ·   Herrero Nv. %d" % nivel,ui.GOLD,24)
	if ui.pendiente():
		ui.boton(ui.centro,"Resolver evento pendiente",ui.mostrar.bind(3,3))
		return
	if id:
		for copia: Dictionary in Forja.ejemplares(datos,id):
			if copia.indice==indice:
				detalle(ui,id,copia,nivel)
				return
	ui.linea_curso(ui.centro,"Elige una pieza del inventario. Para trabajar una pieza equipada, quítala en Barracas. Las reliquias están protegidas.",ui.GOLD)
	var total: int = 0
	for clave: String in datos.get("inventario",{}):
		var grupo: Array[Dictionary] = Forja.ejemplares(datos,clave)
		for copia: Dictionary in grupo:
			total += 1
			var r: HBoxContainer = ui.fila(ui.caja(ui.centro,"Papiro"))
			ui.insignia(r,clave)
			ui.linea_curso(r,"%s × %d\n%s" % [E.Arsenal.modelo(clave).modelo,copia.cantidad,atributos(clave,copia.datos)],ui.INK)
			if grupo.size()>1:
				var primero: bool = copia==grupo.front()
				ui.boton(r,"Siguiente al equipar" if primero else "Equipar primero",ui.trabajar.bind(clave,copia.indice,"Priorizar")).disabled = primero
			ui.boton(r,"Ver pieza",ui.abrir_forja.bind(clave,copia.indice))
	if not total: ui.texto(ui.centro,"Sin piezas disponibles. Compra equipo o devuelve una pieza a la bolsa.")

static func detalle(ui: Control,id: String,copia: Dictionary,nivel: int) -> void:
	var e: E.M.Equipo = GameState.equipo
	var pieza: Dictionary = copia.datos
	var nombre: String = E.Arsenal.modelo(id).modelo
	var ficha: VBoxContainer = ui.caja(ui.centro,"Papiro")
	ui.texto(ficha,nombre+"   ·   "+atributos(id,pieza),ui.INK,19)
	var opciones: Array[String] = Forja.opciones(id,pieza)
	if opciones.is_empty():
		ui.linea_curso(ficha,"Modificación permanente · "+Forja.MODS.get(pieza.get("modificacion",""),"Pieza sin cambios disponibles"),ui.INK)
	else:
		ui.linea_curso(ficha,"Una modificación permanente por pieza · Herrero Nv. %d · %d oro y una unidad del material indicado" % [E.DATOS[id].tier,Forja.coste(id)],ui.INK)
		for mod: String in opciones:
			var r: HBoxContainer = ui.fila(ficha)
			var material: String = Forja.material(id,mod)
			var disponibles: int = e.materiales.get(material,0)
			ui.linea_curso(r,Forja.MODS[mod],ui.INK)
			ui.linea_curso(r,"%s · %d disponibles" % [material,disponibles],ui.INK)
			ui.boton(r,mod,ui.trabajar.bind(id,copia.indice,mod)).disabled = nivel<E.DATOS[id].tier or disponibles<1 or e.dinero<Forja.coste(id)
		if E.lateral(id): ui.linea_curso(ficha,"La DEF de esta pieza protege solo la extremidad equipada.",ui.INK)
	var acciones: HBoxContainer = ui.fila(ui.centro)
	ui.boton(acciones,"Ver otras piezas",ui.abrir_forja.bind("",-1))
	ui.boton(acciones,"Desmontar · +1 "+Forja.retorno(id),ui.confirmar_desmontaje.bind(id,copia.indice))
