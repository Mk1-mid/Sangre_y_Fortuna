extends RefCounted

const T = preload("res://scripts/core/tutorial.gd")
const Arte = preload("res://scenes/arena/legionario.gd")
const RUTAS: Dictionary = {
	"barracas":["Barracas",0,-4,"Conoce a %s en el patio. Revisa su vida y su equipo antes de elegir rival."],
	"compra":["Despensa",1,-2,"Cada luchador come una ración al día. Compra 10 por 30 de oro o elige equipo en el Mercado."],
	"duelo":["Arena",2,0,"En Novato, elige Combatir. Ganar o perder cuenta. Al volver pasará un día."],
	"salud":["Salud",0,-11,"Revisa las heridas de %s. Una baja grave sigue hasta que el trauma baje de 40."],
	"hospital":["Enfermería",0,-5,"Compara reposo y tratamiento antes de pagar. Puedes consultar el pronóstico sin gastar oro."],
	"villa":["Instalaciones",0,-1,"En la Villa, revisa las mejoras. Con Herrero de nivel 2 puedes construir la Granja."],
	"carrera":["Carrera",0,-13,"Mira el primer registro de %s. El prestigio pertenece al luchador y la honra a tu escuela."],
	"atrio":["Atrium",0,-17,"El Atrium guarda los nombres de tus caídos y retirados. Hoy empieza la historia del Ludus."],
	"fin":["Terminar",0,0,"Ya conoces el camino, lanista. Puedes volver a llamarme desde Partidas o en pausa."]}

static func ficha(ui: Variant,i: int,pagina: int) -> void:
	if i<0: ui.mostrar(0,-17)
	else: ui.ver(i,pagina)

static func cerrar(ui: Variant,accion: String) -> void:
	if GameState.guia(accion):
		if accion=="repetir": ui.mostrar(0)
		else: ui.mostrar(ui.tab,ui.sub)
	else: ui.mostrar(ui.tab,ui.sub,"No se pudo guardar el tutorial")

static func resaltar(b: Button) -> void:
	var marca: ColorRect = ColorRect.new()
	marca.color = Color("e4b453")
	marca.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(marca)
	marca.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	marca.offset_top = -5
	marca.offset_bottom = -2
	marca.offset_left = 10
	marca.offset_right = -10

static func mostrar(ui: Variant) -> void:
	var d: Dictionary = GameState.datos
	if not T.activo(d): return
	var lista: Array = GameState.equipo.gladiadores
	var i: int = -1
	var uid: String = d.tutorial.get("duelo","")
	for j: int in lista.size():
		if lista[j].estado=="muerto": continue
		if i<0: i=j
		if lista[j].uid==uid or (uid=="" and lista[j].carrera.get("fundador_inicial",false)):
			i=j
			break
	var actual: String = lista[ui.seleccionado].uid if ui.seleccionado>=0 and ui.seleccionado<lista.size() else ""
	var previo: Dictionary = d.tutorial.duplicate(true)
	if uid!="" and (i<0 or lista[i].uid!=uid):
		d.tutorial.salud=true
		d.tutorial.hospital=true
		d.tutorial.carrera=true
	var cambio: bool = T.visita(d,ui.tab,ui.sub,actual)
	if (cambio or previo!=d.tutorial) and not GameState.guardar(): d.tutorial=previo
	var paso: String = T.paso(d)
	var ruta: Array = RUTAS[paso]
	var nombre: String = lista[i].nombre if i>=0 else "tu luchador"
	var nota: String = str(ruta[3]).replace("%s",nombre)
	var titulo: String = ruta[0]
	var destino: Callable = ui.mostrar.bind(ruta[1],ruta[2])
	var objetivo: String = titulo
	if paso in ["salud","carrera"]: destino = ficha.bind(ui,i,ruta[2])
	if paso=="fin": destino = cerrar.bind(ui,"fin")
	if paso=="compra":
		if GameState.equipo.dinero<30:
			nota="Conserva tu oro. Ya puedes combatir si tienes un luchador apto."
			titulo="Arena"
			destino=ui.mostrar.bind(2,0)
		elif ui.tab==1 and ui.sub==-2:
			objetivo="Comprar 10"
			titulo="Ver armas"
			destino=ui.mostrar.bind(1,0)
		elif ui.tab!=1: objetivo="MERCADO"
	if paso=="duelo":
		if ui.pendiente():
			nota="Resuelve el evento pendiente antes del duelo."
			titulo="Eventos"
			destino=ui.mostrar.bind(3,3)
		elif GameState.jornada.aptos().is_empty():
			nota="No hay luchadores disponibles. Revisa la Enfermería o busca un refuerzo."
			titulo="Enfermería" if i>=0 else "Reclutar"
			destino=ui.mostrar.bind(0,-5) if i>=0 else ui.mostrar.bind(1,-1)
		elif ui.tab==2:
			objetivo="Combatir" if ui.sub==0 else "Novato"
			titulo="Novato"
	for b: Button in ui.columna.find_children("*","Button",true,false):
		if not b.disabled and (b.name=="barracas" and paso=="barracas" or b.text.to_lower().begins_with(objetivo.to_lower())):
			resaltar(b)
			break
	var papel: VBoxContainer = ui.caja(ui.columna,"Papiro")
	var fila: HBoxContainer = ui.fila(papel)
	fila.name="GuiaLanista"
	fila.add_child(Arte.efigie("Aulo-veterano",[],2))
	var mensaje: Label = ui.texto(fila,"Aulo   ·   Antiguo gladiador\n"+nota,"382616",20)
	mensaje.clip_text=false
	mensaje.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	mensaje.size_flags_stretch_ratio=5
	var ir: Button = ui.boton(fila,titulo,destino)
	ir.theme_type_variation=&"Comprar"
	ir.custom_minimum_size=Vector2(210,70)
	if paso!="fin":
		var omitir: Button=ui.boton(fila,"Omitir guía",cerrar.bind(ui,"omitir"))
		omitir.custom_minimum_size=Vector2(180,70)
	ui.columna.move_child(papel.get_parent(),1)
