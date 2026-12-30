extends ColorRect

const CAMPOS: Dictionary={
	"texto":["Texto","Normal","Grande","Extra grande"],
	"contraste":["Alto contraste","No","Sí"],
	"sacudida":["Reducir sacudida","No","Sí"],
	"destellos":["Destellos","Sin destellos","Suaves","Completos"],
	"impacto":["Pausa de impacto","Sin pausa","Breve","Normal"],
	"modo":["Pantalla","Ventana","Pantalla completa","Sin bordes"],
	"resolucion":["Resolución de ventana","1280 × 720","1600 × 900","1920 × 1080"],
	"vsync":["VSync","No","Sí"],
	"zona":["Zona muerta · izq. / der.","30 % / 10 %","42 % / 16 %","55 % / 22 %","70 % / 35 %"],
	"ritmo":["Sensibilidad de navegación","Lenta","Normal","Rápida"]}
const ACCIONES: Array[String]=["Anterior / lesión izq.","Siguiente / lesión der.","Pausa / Partidas","Velocidad","Línea / guía","Pantalla completa"]
var pila: VBoxContainer
var contenido: GridContainer
var nota: Label
var ocultos: Array[Control]=[]
var previa: Control
var pendiente: String=""
var mando: bool=false
var borrador: Dictionary
var teclas: Dictionary
var botones: Dictionary
var pagina: int=0
var valores: Dictionary={}
var entradas: Dictionary={}

static func abrir() -> void:
	if is_instance_valid(Ajustes.panel): return
	var vista: ColorRect=load("res://scenes/ui/ajustes.gd").new()
	var host: Node=Engine.get_main_loop().current_scene
	host.add_child(vista)

func boton(p: Control,t: String,f: Callable) -> Button:
	var b: Button=Button.new()
	b.custom_minimum_size=Vector2(220,70)
	b.size_flags_horizontal=SIZE_EXPAND_FILL
	b.text=t
	b.pressed.connect(f)
	p.add_child(b)
	return b

func _ready() -> void:
	Ajustes.panel=self
	previa=get_viewport().gui_get_focus_owner()
	for c: Node in get_parent().get_children():
		if c!=self and c is Control and c.visible:
			ocultos.append(c)
			c.hide()
	if get_parent().has_method("simular"):
		get_parent().hud.hide()
	color=Color("1e1b18")
	theme=preload("res://scenes/ui/tema_piloto.gd").crear(preload("res://assets/theme_romano.tres"))
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var centro: CenterContainer=CenterContainer.new()
	add_child(centro)
	centro.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	pila=VBoxContainer.new()
	pila.custom_minimum_size.x=1210
	pila.add_theme_constant_override("separation",16)
	centro.add_child(pila)
	var titulo: Label=Label.new()
	titulo.text="AJUSTES   ·   SANGRE POR FORTUNA"
	titulo.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_font_size_override("font_size",32)
	titulo.add_theme_color_override("font_color",Color("d9a441"))
	pila.add_child(titulo)
	var nav: HBoxContainer=HBoxContainer.new()
	pila.add_child(nav)
	boton(nav,"Imagen y accesibilidad",mostrar.bind(0))
	boton(nav,"Teclado y mando",mostrar.bind(1))
	contenido=GridContainer.new()
	contenido.add_theme_constant_override("h_separation",18)
	contenido.add_theme_constant_override("v_separation",10)
	pila.add_child(contenido)
	nota=Label.new()
	nota.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	nota.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	nota.custom_minimum_size.y=58
	pila.add_child(nota)
	var nav2: HBoxContainer=HBoxContainer.new()
	pila.add_child(nav2)
	boton(nav2,"Cancelar",volver)
	boton(nav2,"Restaurar valores",restaurar)
	boton(nav2,"Aplicar y guardar",aplicar).theme_type_variation=&"Comprar"
	borrador=Ajustes.valores.duplicate()
	teclas=Ajustes.teclas.duplicate()
	botones=Ajustes.botones.duplicate()
	mostrar(0)

func mostrar(n: int) -> void:
	pagina=n
	pendiente=""
	for h: Node in contenido.get_children():
		contenido.remove_child(h)
		h.queue_free()
	entradas.clear()
	valores.clear()
	if n==0:
		contenido.columns=2
		for k: String in CAMPOS:
			valores[k]=boton(contenido,"",ciclo.bind(k))
		nota.text="Pulsa para cambiar cada opción. Pantalla completa usa la resolución del monitor."
	else:
		contenido.columns=3
		var i: int=0
		for a: String in Ajustes.TECLAS:
			var l: Label=Label.new()
			l.text=ACCIONES[i]
			l.size_flags_horizontal=SIZE_EXPAND_FILL
			contenido.add_child(l)
			entradas[a]=[boton(contenido,"",capturar.bind(a,false)),boton(contenido,"",capturar.bind(a,true))]
			i+=1
		nota.text="Elige una acción y pulsa la tecla o botón deseado. Los controles ocupados se intercambian."
	refrescar()
	Mandos.preparar(pila)

func refrescar() -> void:
	for k: String in valores:
		valores[k].text="%s    ·    %s"%[CAMPOS[k][0],CAMPOS[k][1+borrador[k]]]
	for a: String in entradas:
		entradas[a][0].text="Teclado   ·   "+OS.get_keycode_string(teclas[a])
		entradas[a][1].text="Mando   ·   "+" / ".join(Ajustes.SIMBOLOS[botones[a]])

func ciclo(k: String) -> void:
	borrador[k]=(int(borrador[k])+1)%(Ajustes.MAXIMOS[k]+1)
	refrescar()

func capturar(a: String,joy: bool) -> void:
	pendiente=a
	mando=joy
	nota.text="Pulsa X, Y, LB, RB, Start, View o un stick. B cancela." if joy else "Pulsa una letra, un número o F2–F12. Esc cancela."

func recibir(ev: InputEvent) -> bool:
	if pendiente=="": return false
	if ev is InputEventMouseButton or ev is InputEventScreenTouch:
		pendiente=""
		return false
	if not (ev is InputEventKey or ev is InputEventJoypadButton): return false
	if not ev.pressed: return true
	if ev.is_action_pressed("ui_cancel"):
		pendiente=""
		nota.text="Asignación cancelada."
		return true
	if mando!=(ev is InputEventJoypadButton): return true
	var codigo: int=ev.button_index if mando else ev.keycode
	var mapa: Dictionary=botones if mando else teclas
	if Ajustes.asignar(pendiente,codigo,mando,mapa):
		nota.text="Control asignado. Pulsa Aplicar y guardar para conservar los cambios."
		pendiente=""
		refrescar()
	return true

func restaurar() -> void:
	borrador=Ajustes.BASE.duplicate()
	if OS.has_feature("ally"): borrador.modo=1
	teclas=Ajustes.TECLAS.duplicate()
	botones=Ajustes.BOTONES.duplicate()
	refrescar()
	nota.text="Valores iniciales preparados. Pulsa Aplicar y guardar para confirmar."

func aplicar() -> void:
	Ajustes.valores=borrador
	Ajustes.teclas=teclas
	Ajustes.botones=botones
	if not Ajustes.guardar():
		Ajustes.leer()
		nota.text="Error al guardar los ajustes."
		return
	Ajustes.mapear()
	Ajustes.video()
	volver()
	Ajustes.actualizar.call_deferred()

func volver() -> void:
	Ajustes.panel=null
	hide()
	for c: Control in ocultos:
		if is_instance_valid(c): c.show()
	if get_parent().has_method("simular"): get_parent().hud.show()
	Mandos.preparar(get_parent())
	if is_instance_valid(previa): previa.grab_focus.call_deferred()
	queue_free()
