extends SceneTree

const C = preload("res://scripts/core/contratos.gd")
const D = preload("res://scripts/core/duelo.gd")
const M = preload("res://scripts/core/models.gd")

func _initialize() -> void:
	probar.call_deferred()

func comprobar_objetivos() -> void:
	var e: M.Equipo = M.Equipo.new()
	var g: M.Gladiador = M.Gladiador.new({"nombre":"Marco","tipo":"Murmillo"})
	e.gladiadores.append(g)
	var nobles: Array = [{"nombre":"Aulo","afinidad":0}]
	var c: C = C.new(e,{},nobles)
	var base: int = c.estado.ofertas[0].oro
	e.honra = 100
	var alto: C = C.new(e,{"puntos_liga":500},nobles)
	assert(alto.estado.ofertas[0].oro > base)
	for tipo: String in ["clase","margen","impacto","inspirado","limpio"]:
		c = C.new(e,{},nobles)
		assert(c.aceptar("1/1"))
		c.estado.activo.tipo = tipo
		c.estado.activo.clase = "Retiarius"
		g.moral = 79
		g.pociones = {"attack":10}
		var d: D = D.new(g,0,0)
		d.vida = [49.0,0.0]
		g.moral = 80
		g.pociones.clear()
		c.registrar(d)
		assert(not c.estado.activo.is_empty())
		c.estado.activo.clase = g.tipo
		d = D.new(g,0,0)
		d.actores[0][5] = 100
		d.actores[1][6] = 0
		d.impactar(0)
		assert(d.critico_o_bloqueo)
		d.vida = [50.0,0.0]
		var antes: int = e.dinero
		c.registrar(d)
		c.registrar(d)
		assert(c.estado.activo.is_empty() and e.dinero == antes+c.estado.ofertas[1].oro)
	c = C.new(e,{},nobles)
	assert(c.aceptar("1/2"))
	for gana: bool in [true,false]:
		var duelo: D = D.new(g,0,0)
		duelo.vida[1 if gana else 0] = 0
		c.registrar(duelo)
	assert(c.estado.activo.progreso == 0)
	assert(c.cerrar(2,0)=="" and c.cerrar(3,0)=="")
	assert(c.cerrar(4,0).contains("vencido") and nobles[0].afinidad == -3)
	assert(c.cerrar(5,0)=="" and nobles[0].afinidad == -3)

func probar() -> void:
	create_timer(15).timeout.connect(quit.bind(1))
	comprobar_objetivos()
	var s: Variant = root.get_node("GameState")
	var perfil: String = "contratos_%d" % Time.get_ticks_usec()
	assert(s.nueva(perfil,preload("res://tests/plantilla.gd").DUELO))
	var hub: Variant = load("res://scenes/ui/main_hub.tscn").instantiate()
	root.add_child(hub)
	for ancho: int in [1600,1280]:
		root.size = Vector2i(ancho,720)
		root.content_scale_size = root.size
		hub.mostrar(3,4)
		await process_frame
		await process_frame
		assert(hub.centro.get_combined_minimum_size().x <= ancho-32)
	var firmas: Array[Button] = []
	for b: Button in hub.find_children("*","Button",true,false):
		if b.text == "Firmar": firmas.append(b)
	assert(firmas.size()==3)
	firmas[2].pressed.emit()
	assert(s.cargar(perfil) and not s.aceptar_contrato("1/0"))
	var contrato: Dictionary = s.datos.contratos.activo
	assert(contrato.tipo=="racha" and contrato.vence==3)
	assert(s.cerrar_dia(false))
	assert(not s.aceptar_contrato("1/0"))
	for i: int in 2:
		s.datos.evento_pendiente = -1
		hub.mostrar(2)
		await process_frame
		assert(hub.centro.get_combined_minimum_size().x <= 1248)
		s.duelo = D.new(s.equipo.gladiadores[0],0,0)
		s.duelo.vida[1] = 0
		assert(s.finalizar()!="" and s.finalizar()=="")
		assert(s.cargar(perfil))
		if i==0: assert(s.datos.contratos.activo.progreso==1)
	assert(s.resumen.contains("Contrato cumplido") and s.datos.dia==4)
	assert(s.cargar(perfil) and s.datos.contratos.activo.is_empty())
	assert(s.equipo.dinero==800+contrato.oro and s.equipo.raciones==14+contrato.raciones)
	assert(s.equipo.oro_ganado_acumulado==200+contrato.oro)
	assert(not s.aceptar_contrato("1/0") and s.aceptar_contrato("4/0"))
	var afinidad: int = s.jornada.nobles[3].afinidad
	for i: int in 3:
		s.datos.evento_pendiente = -1
		assert(s.cerrar_dia(false))
	assert(s.resumen.contains("vencido") and s.cargar(perfil))
	assert(s.jornada.nobles[3].afinidad==afinidad-3)
	assert(DirAccess.remove_absolute(root.get_node("SaveManager").ruta(perfil))==OK)
	print("OK contratos, ofertas, objetivos, pago único, plazo y afinidad")
	quit(0)
