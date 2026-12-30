extends Node

const BASE: Dictionary = {"texto":0,"contraste":0,"sacudida":0,"destellos":2,"impacto":2,"modo":0,"resolucion":1,"vsync":1,"zona":2,"ritmo":1}
const MAXIMOS: Dictionary = {"texto":2,"contraste":1,"sacudida":1,"destellos":2,"impacto":2,"modo":2,"resolucion":2,"vsync":1,"zona":3,"ritmo":2}
const RES: Array[Vector2i] = [Vector2i(1280,720),Vector2i(1600,900),Vector2i(1920,1080)]
const TECLAS: Dictionary = {"tab_prev":KEY_Q,"tab_next":KEY_E,"pausa_menu":KEY_P,"rapidez":KEY_V,"linea":KEY_L,"pantalla":KEY_F11}
const BOTONES: Dictionary = {"tab_prev":JOY_BUTTON_LEFT_SHOULDER,"tab_next":JOY_BUTTON_RIGHT_SHOULDER,"pausa_menu":JOY_BUTTON_START,"rapidez":JOY_BUTTON_X,"linea":JOY_BUTTON_Y,"pantalla":JOY_BUTTON_BACK}
const SIMBOLOS: Dictionary = {JOY_BUTTON_LEFT_SHOULDER:["LB","L1"],JOY_BUTTON_RIGHT_SHOULDER:["RB","R1"],JOY_BUTTON_START:["Start","Options"],JOY_BUTTON_BACK:["View","Share"],JOY_BUTTON_X:["X","□"],JOY_BUTTON_Y:["Y","△"],JOY_BUTTON_LEFT_STICK:["LS","L3"],JOY_BUTTON_RIGHT_STICK:["RS","R3"]}
var ruta: String = "user://ajustes.cfg"
var valores: Dictionary = BASE.duplicate()
var teclas: Dictionary = TECLAS.duplicate()
var botones: Dictionary = BOTONES.duplicate()
var panel: Control
var pendientes: Array[WeakRef] = []

func _ready() -> void:
	leer()
	get_tree().node_added.connect(registrar)

func defecto() -> void:
	valores = BASE.duplicate()
	if OS.has_feature("ally"): valores.modo=1
	teclas=TECLAS.duplicate()
	botones=BOTONES.duplicate()

func leer() -> void:
	defecto()
	var cfg: ConfigFile=ConfigFile.new()
	var existe: bool=cfg.load(ruta)==OK
	if existe:
		for k: String in BASE:
			valores[k]=clampi(int(cfg.get_value("video",k,valores[k])),0,MAXIMOS[k])
		for a: String in TECLAS:
			asignar(a,int(cfg.get_value("teclado",a,TECLAS[a])),false)
			asignar(a,int(cfg.get_value("mando",a,BOTONES[a])),true)
	mapear()
	if existe: video()

func guardar() -> bool:
	var cfg: ConfigFile=ConfigFile.new()
	for k: String in BASE: cfg.set_value("video",k,valores[k])
	for a: String in TECLAS:
		cfg.set_value("teclado",a,teclas[a])
		cfg.set_value("mando",a,botones[a])
	return cfg.save(ruta)==OK

func asignar(a: String,codigo: int,mando: bool,destino: Dictionary={}) -> bool:
	if not TECLAS.has(a): return false
	if mando and not SIMBOLOS.has(codigo): return false
	if not mando and not (codigo>=KEY_A and codigo<=KEY_Z or codigo>=KEY_F2 and codigo<=KEY_F12 or codigo>=KEY_0 and codigo<=KEY_9): return false
	var mapa: Dictionary=destino if destino else (botones if mando else teclas)
	var otra: Variant=mapa.find_key(codigo)
	if otra!=null: mapa[otra]=mapa[a]
	mapa[a]=codigo
	return true

func mapear() -> void:
	for a: String in TECLAS:
		InputMap.action_erase_events(a)
		var key: InputEventKey=InputEventKey.new()
		key.keycode=teclas[a]
		InputMap.action_add_event(a,key)
		var joy: InputEventJoypadButton=InputEventJoypadButton.new()
		joy.device=-1
		joy.button_index=botones[a]
		InputMap.action_add_event(a,joy)

func glifo(a: String,dispositivo: String) -> String:
	if dispositivo=="PC": return OS.get_keycode_string(teclas[a])
	return SIMBOLOS[botones[a]][int(dispositivo=="PS")]

func video() -> void:
	if DisplayServer.get_name()=="headless" or not OS.has_feature("pc"): return
	var w: Window=get_window()
	if valores.modo==1:
		w.mode=Window.MODE_FULLSCREEN
	else:
		w.mode=Window.MODE_WINDOWED
		w.borderless=valores.modo==2
		w.size=RES[valores.resolucion]
		w.move_to_center()
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if valores.vsync else DisplayServer.VSYNC_DISABLED)

func intensidad(k: String) -> float:
	return float(valores[k])*0.5

func ritmo() -> float:
	return [0.7,1.0,1.45][valores.ritmo]

func zona(derecho: bool) -> float:
	return [0.1,0.16,0.22,0.35][valores.zona] if derecho else [0.3,0.42,0.55,0.7][valores.zona]

func estado(s: String) -> String:
	if not valores.contraste: return s
	var clave: String=s.to_lower().get_slice(" ",0)
	return {"sano":"[+] ","apto":"[+] ","herido":"[!] ","baja":"[X] ","crítico":"[!!] ","critico":"[!!] "}.get(clave,"")+s

func registrar(n: Node) -> void:
	if (valores.texto or valores.contraste) and (n is Label or n is Button or n is LineEdit):
		pendientes.append(weakref(n))

func _process(_dt: float) -> void:
	if pendientes.is_empty(): return
	var lote: Array[WeakRef]=pendientes
	pendientes=[]
	for ref: WeakRef in lote:
		var c: Control=ref.get_ref()
		if is_instance_valid(c) and c.is_inside_tree(): ajustar(c)

func actualizar() -> void:
	var escena: Node=get_tree().current_scene
	if not escena: return
	for c: Control in escena.find_children("*","Control",true,false):
		if c is Label or c is Button or c is LineEdit: ajustar(c)

func ajustar(c: Control) -> void:
	if not c.has_meta("letra_base"):
		c.set_meta("letra_base",c.get_theme_font_size("font_size"))
		c.set_meta("tinta_base",c.get_theme_color("font_color"))
	var base: int=c.get_meta("letra_base")
	var color: Color=c.get_meta("tinta_base")
	var tam: int=roundi(base*[1.0,1.12,1.24][valores.texto])
	# Respetar el espacio disponible de las columnas sin ensanchar el lienzo.
	if tam>base and c.size.x>1 and not c is LineEdit:
		var fuente: Font=c.get_theme_font("font")
		var ancho: float=c.size.x
		if c is Button: ancho-=c.get_theme_stylebox("normal").get_minimum_size().x+8
		if c is Button or c.autowrap_mode==TextServer.AUTOWRAP_OFF or c.theme_type_variation==&"Cifra":
			while tam>base and fuente.get_string_size(c.text,HORIZONTAL_ALIGNMENT_LEFT,-1,tam).x>ancho: tam-=1
	c.add_theme_font_size_override("font_size",tam)
	if valores.contraste:
		color=color.lightened(0.5) if color.get_luminance()>0.36 else color.darkened(0.52)
	c.add_theme_color_override("font_color",color)
