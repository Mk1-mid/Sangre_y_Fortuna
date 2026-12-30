extends Control

const UI = preload("res://scenes/ui/flujo.gd")
const SELLO = preload("res://scenes/ui/emblema.gd")
var opciones: VBoxContainer
var aviso: Label
var entrando: bool = false

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),Color("1E1B18"))
	var x: float = size.x * 0.5
	for i: int in range(32,0,-1):
		draw_circle(Vector2(x,190),i*22,Color(0.85,0.42,0.1,0.012))
	# Graderías simétricas y arcos de piedra en contraluz.
	for lado: int in [-1,1]:
		for j: int in ceili(x/84.0):
			var px: float = x + lado*(306+j*84)
			var y: float = size.y*0.74 - j*36
			draw_rect(Rect2(px-42,y,84,size.y-y),Color("3E2A1E"))
			draw_line(Vector2(px-42,y),Vector2(px+42,y),Color("805235"),4)
			for piso: int in 4:
				var centro: Vector2 = Vector2(px,y+52+piso*98)
				draw_circle(centro,26,Color("241710"))
				draw_rect(Rect2(centro-Vector2(26,0),Vector2(52,56)),Color("241710"))
	for y: float in [20.0,size.y-20]:
		draw_line(Vector2(32,y),Vector2(size.x-32,y),Color("805235"),2)
		draw_rect(Rect2(x-22,y-2,44,4),Color("D9A441"))

func _ready() -> void:
	AudioManager.ambiente("villa")
	resized.connect(queue_redraw)
	UI.grano(self)
	var centro: CenterContainer = CenterContainer.new()
	add_child(centro)
	centro.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var pila: VBoxContainer = VBoxContainer.new()
	pila.add_theme_constant_override("separation",20 if get_viewport_rect().size.y>=840 else 12)
	centro.add_child(pila)
	var marco: Control = Control.new()
	marco.custom_minimum_size.y = 194
	pila.add_child(marco)
	var insignia: Control = SELLO.new()
	marco.add_child(insignia)
	insignia.position = Vector2(244,30)
	insignia.pivot_offset = Vector2(56,67)
	insignia.scale = Vector2.ONE*1.8
	UI.respirar(insignia,2.3)
	var titulo: Label = etiqueta(pila,"SANGRE POR FORTUNA",46)
	titulo.theme_type_variation = &"Inscripcion"
	titulo.add_theme_color_override("font_color",Color("D9A441"))
	titulo.custom_minimum_size.x = 600
	var ancho: CenterContainer = CenterContainer.new()
	pila.add_child(ancho)
	opciones = VBoxContainer.new()
	opciones.custom_minimum_size.x = 420
	opciones.add_theme_constant_override("separation",18 if get_viewport_rect().size.y>=840 else 10)
	ancho.add_child(opciones)
	aviso = etiqueta(pila,"",17)
	aviso.custom_minimum_size.y = 26
	aviso.clip_text = true
	inicio()

func etiqueta(p: Control, valor: String, tam: int) -> Label:
	var l: Label = Label.new()
	l.text = valor
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size",tam)
	p.add_child(l)
	return l

func limpiar() -> void:
	for hijo: Node in opciones.get_children():
		opciones.remove_child(hijo)
		hijo.queue_free()
	aviso.text = ""
	UI.aparecer(opciones)
	Mandos.preparar.call_deferred(opciones)

func boton(valor: String, accion: Callable, p: Control = opciones) -> Button:
	var b: Button = Button.new()
	if p == opciones: b.theme_type_variation = &"Principal"
	b.text = valor
	b.clip_text = true
	b.custom_minimum_size.y = 60
	b.add_theme_font_size_override("font_size",21)
	p.add_child(b)
	UI.tacto(b)
	b.pressed.connect(accion)
	return b

func inicio() -> void:
	limpiar()
	var perfil: String = UI.ultima()
	var seguir: Button = boton("Continuar",entrar.bind(perfil,false))
	seguir.disabled = perfil.is_empty()
	seguir.add_theme_stylebox_override("normal",theme.get_stylebox("pressed","Button"))
	boton("Nueva partida",nueva)
	boton("Cargar partida",cargar).disabled = perfil.is_empty()
	boton("Opciones de audio",audio)
	boton("Ajustes",preload("res://scenes/ui/ajustes.gd").abrir)
	aviso.text = "Último ludus   ·   "+perfil if not perfil.is_empty() else "Crea tu primer ludus"

func audio() -> void:
	limpiar()
	AudioManager.controles(opciones)
	boton("Volver",inicio)

func nueva() -> void:
	limpiar()
	var campo: LineEdit = LineEdit.new()
	campo.placeholder_text = "I   ·   Nombre del ludus"
	campo.max_length = 36
	campo.custom_minimum_size.y = 60
	campo.add_theme_stylebox_override("normal",theme.get_stylebox("panel","Papiro"))
	campo.add_theme_color_override("font_color",Color("2B2118"))
	campo.add_theme_color_override("font_placeholder_color",Color("5C3F2D"))
	campo.add_theme_color_override("caret_color",Color("9E2A2B"))
	opciones.add_child(campo)
	campo.text_submitted.connect(func(s: String) -> void: entrar(s.strip_edges(),true))
	boton("Crear gladiador",func() -> void: entrar(campo.text.strip_edges(),true))
	boton("Volver",inicio)
	campo.grab_focus()

func cargar() -> void:
	limpiar()
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.custom_minimum_size.y = 180
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	opciones.add_child(scroll)
	var lista: VBoxContainer = VBoxContainer.new()
	lista.size_flags_horizontal = SIZE_EXPAND_FILL
	scroll.add_child(lista)
	for nombre: String in UI.perfiles():
		boton(nombre,entrar.bind(nombre,false),lista)
	boton("Volver",inicio)

func entrar(nombre: String, crear: bool) -> void:
	if entrando:
		return
	if crear:
		var ruta: String = SaveManager.ruta(nombre)
		if ruta=="" or FileAccess.file_exists(ruta):
			aviso.text = "Elige un nombre válido y sin usar."
			return
		preload("res://scenes/ui/creador.gd").new().abrir(self,nombre,func() -> void: get_tree().change_scene_to_file("res://scenes/ui/main_hub.tscn"))
		return
	if not UI.abrir(nombre,crear):
		aviso.text = "Elige un nombre válido y sin usar." if crear else "No se pudo leer la partida. Elige otra."
		return
	entrando = true
	get_tree().change_scene_to_file("res://scenes/ui/main_hub.tscn")

