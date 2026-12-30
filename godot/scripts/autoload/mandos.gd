extends CanvasLayer

const TEMA=preload("res://assets/theme_romano.tres")
const MAPA: Dictionary={"ui_accept":JOY_BUTTON_A,"ui_cancel":JOY_BUTTON_B,"ui_left":JOY_BUTTON_DPAD_LEFT,"ui_right":JOY_BUTTON_DPAD_RIGHT,"ui_up":JOY_BUTTON_DPAD_UP,"ui_down":JOY_BUTTON_DPAD_DOWN,"tab_prev":JOY_BUTTON_LEFT_SHOULDER,"tab_next":JOY_BUTTON_RIGHT_SHOULDER,"pausa_menu":JOY_BUTTON_START,"rapidez":JOY_BUTTON_X,"linea":JOY_BUTTON_Y,"pantalla":JOY_BUTTON_BACK}
const DIRECCIONES: Array[String]=["ui_left","ui_right","ui_up","ui_down"]
var dispositivo: String=""
var marco: Panel
var pie: Label
var teclado: PanelContainer
var campo: LineEdit
var original: String
var gatillos: Dictionary={}
var editor: Control
var desplazamiento: float = 0
var eje: int=-1
var proximo: int=0
var ultimo: Control
var inicio: Control
var suprimir: bool=false

func _ready() -> void:
	layer=90
	for accion: String in MAPA:
		if not InputMap.has_action(accion): InputMap.add_action(accion)
		var boton: InputEventJoypadButton=InputEventJoypadButton.new()
		boton.device=-1
		boton.button_index=MAPA[accion]
		if not InputMap.action_has_event(accion,boton): InputMap.action_add_event(accion,boton)
	for i: int in 4:
		var stick: InputEventJoypadMotion=InputEventJoypadMotion.new()
		stick.device=-1
		stick.axis=JOY_AXIS_LEFT_X if i<2 else JOY_AXIS_LEFT_Y
		stick.axis_value=-1 if i%2==0 else 1
		if not InputMap.action_has_event(DIRECCIONES[i],stick): InputMap.action_add_event(DIRECCIONES[i],stick)
	marco=Panel.new()
	var oro: StyleBoxFlat=StyleBoxFlat.new()
	oro.draw_center=false
	oro.border_color=Color("ffcb65")
	oro.set_border_width_all(4)
	oro.shadow_color=Color("8d2723")
	oro.shadow_size=3
	marco.add_theme_stylebox_override("panel",oro)
	marco.mouse_filter=Control.MOUSE_FILTER_IGNORE
	marco.hide()
	add_child(marco)
	pie=Label.new()
	pie.theme=TEMA
	pie.add_theme_font_size_override("font_size",20)
	pie.add_theme_color_override("font_color",Color("ffe8af"))
	pie.add_theme_stylebox_override("normal",preload("res://scenes/ui/tema_piloto.gd").marco("plano"))
	pie.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(pie)
	pie.hide()
	Input.joy_connection_changed.connect(conexion)
	if Input.get_connected_joypads().size()>0: conexion(Input.get_connected_joypads()[0],true)

func conexion(id: int,activo: bool) -> void:
	dispositivo=familia(Input.get_joy_name(id)) if activo else ""
	eje=-1

static func familia(nombre: String) -> String:
	var n: String=nombre.to_lower()
	for clave: String in ["playstation","dualshock","dualsense","ps4","ps5","sony","wireless controller"]:
		if clave in n and not "xbox" in n: return "PS"
	return "Xbox"

func preparar(p: Control) -> void:
	desplazamiento=0
	inicio=p
	ultimo=null
	for sc: ScrollContainer in p.find_children("*","ScrollContainer",true,false): sc.follow_focus=true
	for b: BaseButton in p.find_children("*","BaseButton",true,false): b.focus_mode=Control.FOCUS_ALL
	if dispositivo!="": enfocar.call_deferred()

func disponible(c: Control) -> bool:
	return is_instance_valid(c) and c.is_visible_in_tree() and not c.is_queued_for_deletion() and c.focus_mode!=Control.FOCUS_NONE and not (c is BaseButton and c.disabled)

func enfocar() -> void:
	var p: Node=teclado if is_instance_valid(teclado) else inicio if is_instance_valid(inicio) and inicio.is_inside_tree() else get_tree().current_scene
	if not p: return
	var villa: Control=p.find_child("barracas",true,false)
	if disponible(villa):
		villa.grab_focus()
		return
	for c: Control in p.find_children("*","Control",true,false):
		if (c is BaseButton or c is LineEdit or c is Slider) and disponible(c):
			c.grab_focus()
			return

func _process(_dt: float) -> void:
	var escena: Variant=get_tree().current_scene
	if dispositivo=="" or not escena:
		marco.hide()
		pie.hide()
		return
	var foco: Control=get_viewport().gui_get_focus_owner()
	if not disponible(foco):
		enfocar()
		foco=get_viewport().gui_get_focus_owner()
	if desplazamiento!=0:
		desplazar(lista_activa(foco),roundi(desplazamiento*850*Ajustes.ritmo()*_dt))
	if not disponible(foco):
		if eje>=2 and Time.get_ticks_msec()>=proximo:
			desplazar(lista_activa(null),120 if eje==3 else -120)
			proximo=Time.get_ticks_msec()+roundi(165/Ajustes.ritmo())
		marco.hide()
		return
	if eje>=0 and Time.get_ticks_msec()>=proximo:
		mover(foco,eje)
		proximo=Time.get_ticks_msec()+roundi(165/Ajustes.ritmo())
	if foco!=ultimo:
		ultimo=foco
		var padre: Node=foco.get_parent()
		while padre:
			if padre is ScrollContainer: padre.ensure_control_visible(foco)
			padre=padre.get_parent()
	var r: Rect2=foco.get_global_rect()
	marco.position=r.position
	marco.size=r.size
	marco.visible=visible_en_lista(foco)
	var arena: bool=escena.has_method("simular")
	var ps: bool=dispositivo=="PS"
	var pc: bool=dispositivo=="PC"
	var ayuda: String="Enter · Elegir    Esc · Volver    F11 · Pantalla" if pc else "✕ Elegir   ○ Volver" if ps else "A Elegir   B Volver"
	if is_instance_valid(teclado): ayuda="✕ Letra   ○ Cancelar" if ps else "A Letra   B Cancelar"
	if not pc and not is_instance_valid(teclado):
		if arena: ayuda+="    "+("□ Velocidad   △ Línea   L1/R1 Salud   Options Pausa" if ps else "X Velocidad   Y Línea   LB/RB Salud   Start Pausa")
		elif escena.has_method("mostrar") and not GameState.Campana.pendiente(GameState.datos): ayuda+="    "+("L1/R1 Pestañas   Options Partidas" if ps else "LB/RB Pestañas   Start Partidas")
	if escena.has_method("mostrar") and GameState.Tutorial.activo(GameState.datos) and not is_instance_valid(teclado) and not is_instance_valid(editor): ayuda+="    "+("F1 Guía" if pc else "△ Guía" if ps else "Y Guía")
	if is_instance_valid(Ajustes.panel): ayuda="Esc · Volver" if pc else "○ Volver" if ps else "B Volver"
	elif not is_instance_valid(teclado):
		var formato: String = "%s/%s"%[Ajustes.glifo("tab_prev",dispositivo),Ajustes.glifo("tab_next",dispositivo)]
		if pc: ayuda=ayuda.replace("F11",Ajustes.glifo("pantalla",dispositivo))
		else:
			ayuda=ayuda.replace("L1/R1" if ps else "LB/RB",formato).replace("Options" if ps else "Start",Ajustes.glifo("pausa_menu",dispositivo))
			ayuda=ayuda.replace("□ Velocidad" if ps else "X Velocidad",Ajustes.glifo("rapidez",dispositivo)+" Velocidad")
			ayuda=ayuda.replace("△ Línea" if ps else "Y Línea",Ajustes.glifo("linea",dispositivo)+" Línea").replace("△ Guía" if ps else "Y Guía",Ajustes.glifo("linea",dispositivo)+" Guía")
	pie.text=ayuda
	pie.reset_size()
	var lienzo: Vector2=get_viewport().get_visible_rect().size
	pie.position=Vector2(10 if arena else (lienzo.x-pie.size.x)*0.5,lienzo.y-pie.size.y-1)
	if pie.get_rect().intersects(r): pie.position.y=0
	pie.show()

func desplazable(s: ScrollContainer) -> bool:
	var barra: VScrollBar = s.get_v_scroll_bar()
	return s.is_visible_in_tree() and barra.max_value>barra.page+0.5 and s.vertical_scroll_mode!=ScrollContainer.SCROLL_MODE_DISABLED

func lista_padre(c: Node) -> ScrollContainer:
	var p: Node = c
	while p:
		if p is ScrollContainer and desplazable(p): return p
		p = p.get_parent()
	return null

func lista_activa(c: Control) -> ScrollContainer:
	if is_instance_valid(teclado) or is_instance_valid(editor): return null
	var escena: Node = get_tree().current_scene
	if not escena: return null
	if disponible(c):
		if not escena.is_ancestor_of(c): return null
		var propia: ScrollContainer = lista_padre(c)
		if propia: return propia
	# Cabecera fija o panel de lectura sin botones.
	for s: ScrollContainer in escena.find_children("*","ScrollContainer",true,false):
		if desplazable(s): return s
	return null

func desplazar(s: ScrollContainer,pixeles: int) -> bool:
	while s:
		var anterior: int = s.scroll_vertical
		s.scroll_vertical += pixeles
		if anterior!=s.scroll_vertical: return true
		s = lista_padre(s.get_parent())
	return false

func visible_en_lista(c: Control) -> bool:
	var rect: Rect2 = c.get_global_rect()
	var p: Node = c.get_parent()
	while p:
		if p is ScrollContainer: rect = rect.intersection(p.get_global_rect())
		p = p.get_parent()
	return rect.has_area()

func fila_lista(c: Control,sentido: int) -> bool:
	var lista: ScrollContainer = lista_activa(c)
	if not lista: return false
	var origen: Vector2 = c.get_global_rect().get_center()
	var dentro: bool = lista.is_ancestor_of(c)
	var limites: Rect2 = lista.get_global_rect()
	if not dentro and (origen.y-limites.get_center().y)*sentido>0: return false
	var mejor: Control
	var minimo: float = INF
	for nodo: Control in lista.find_children("*","Control",true,false):
		if not (nodo is BaseButton or nodo is LineEdit or nodo is Slider): continue
		if not disponible(nodo): continue
		var interior: ScrollContainer = lista_padre(nodo)
		if interior!=lista and interior and not interior.get_global_rect().intersects(nodo.get_global_rect()): continue
		var delta: Vector2 = nodo.get_global_rect().get_center()-origen
		if delta.y*sentido<30: continue
		var distancia: float = absf(delta.y)*100+absf(delta.x)
		if distancia<minimo:
			mejor = nodo
			minimo = distancia
	# Permite leer los tramos largos sin saltar directamente al botón final.
	var paso: int = maxi(48,roundi(lista.size.y*0.65))
	if not mejor or absf(mejor.get_global_rect().get_center().y-limites.get_center().y)>lista.size.y:
		if desplazar(lista,sentido*paso): return true
	if not mejor: return false
	mejor.grab_focus()
	lista.ensure_control_visible(mejor)
	lista.scroll_vertical += roundi(mejor.get_global_rect().get_center().y-limites.get_center().y)
	return true

func mover(c: Control,i: int) -> void:
	if i>=2 and fila_lista(c,1 if i==3 else -1): return
	if c is Slider and i<2:
		c.value+=c.step*(-1 if i==0 else 1)
		return
	var lado: Side=[SIDE_LEFT,SIDE_RIGHT,SIDE_TOP,SIDE_BOTTOM][i]
	var destino: Control=c.find_valid_focus_neighbor(lado)
	if disponible(destino) and (not is_instance_valid(teclado) or teclado.is_ancestor_of(destino)):
		destino.grab_focus()

func mentor(escena: Node) -> bool:
	if not escena.has_method("mostrar") or is_instance_valid(editor) or is_instance_valid(teclado): return false
	var fila: Control = escena.find_child("GuiaLanista",true,false)
	if not disponible_guia(fila): return false
	var botones: Array[Node] = fila.find_children("*","Button",true,false)
	if not botones: return false
	if botones[0].has_focus() and botones.size()>1: botones[1].grab_focus()
	else: botones[0].grab_focus()
	return true

func disponible_guia(fila: Control) -> bool:
	return is_instance_valid(fila) and fila.is_visible_in_tree()

# El orden de árbol atraviesa paneles anidados y omite los botones desactivados.
func recorrer(escena: Node,actual: Control,paso: int) -> void:
	var controles: Array[Control]=[]
	for c: Control in escena.find_children("*","Control",true,false):
		if (c is BaseButton or c is LineEdit or c is Slider or c is SpinBox) and disponible(c):
			controles.append(c)
	if controles.is_empty(): return
	var indice: int=controles.find(actual)
	controles[posmod(indice+paso,controles.size()) if indice>=0 else 0].grab_focus()

func _input(ev: InputEvent) -> void:
	var escena: Variant=get_tree().current_scene
	if not escena: return
	if is_instance_valid(Ajustes.panel) and Ajustes.panel.recibir(ev):
		get_viewport().set_input_as_handled()
		return
	if ev is InputEventMouseButton or ev is InputEventScreenTouch or (ev is InputEventMouseMotion and ev.relative.length()>2):
		dispositivo=""
		desplazamiento=0
		eje=-1
		return
	if ev is InputEventKey:
		if not ev.pressed: return
		dispositivo="PC"
		eje=-1
		if is_instance_valid(Ajustes.panel):
			if ev.keycode==KEY_ESCAPE:
				Ajustes.panel.volver()
				get_viewport().set_input_as_handled()
			return
		if ev.keycode==KEY_F1 and mentor(escena):
			get_viewport().set_input_as_handled()
			return
		if ev.keycode in [KEY_ENTER,KEY_KP_ENTER] and disponible(ultimo) and ultimo.has_focus() and not visible_en_lista(ultimo):
			ultimo=null
			get_viewport().set_input_as_handled()
			return
		if ev.keycode in [KEY_DOWN,KEY_UP] and lista_activa(get_viewport().gui_get_focus_owner()):
			var actual: Control = get_viewport().gui_get_focus_owner()
			if not disponible(actual): desplazar(lista_activa(null),120 if ev.keycode==KEY_DOWN else -120)
			elif not fila_lista(actual,1 if ev.keycode==KEY_DOWN else -1): return
		elif ev.is_action_pressed("pantalla") and not get_viewport().gui_get_focus_owner() is LineEdit: pantalla()
		elif not ev.echo and not get_viewport().gui_get_focus_owner() is LineEdit and not is_instance_valid(editor) and atajo(ev,escena): pass
		elif ev.keycode==KEY_ESCAPE: cancelar(escena)
		else: return
		get_viewport().set_input_as_handled()
		return
	if ev is InputEventJoypadMotion:
		if ev.axis==JOY_AXIS_RIGHT_Y:
			desplazamiento = ev.axis_value if lista_activa(get_viewport().gui_get_focus_owner()) and absf(ev.axis_value)>Ajustes.zona(true) else 0.0
			if desplazamiento!=0: dispositivo=familia(Input.get_joy_name(ev.device))
			return
		if ev.axis in [JOY_AXIS_TRIGGER_LEFT,JOY_AXIS_TRIGGER_RIGHT]:
			var presionado: bool=ev.axis_value>0.65
			if presionado and not gatillos.get(ev.axis,false):
				dispositivo=familia(Input.get_joy_name(ev.device))
				var actual: Control=get_viewport().gui_get_focus_owner()
				if escena.has_method("mostrar") and not is_instance_valid(teclado) and not is_instance_valid(editor) and not is_instance_valid(Ajustes.panel):
					recorrer(escena,actual,1 if ev.axis==JOY_AXIS_TRIGGER_RIGHT else -1)
				elif disponible(actual):
					var siguiente: Control=actual.find_next_valid_focus() if ev.axis==JOY_AXIS_TRIGGER_RIGHT else actual.find_prev_valid_focus()
					if disponible(siguiente) and (not is_instance_valid(teclado) or teclado.is_ancestor_of(siguiente)): siguiente.grab_focus()
				else: enfocar()
			gatillos[ev.axis]=presionado
			get_viewport().set_input_as_handled()
			return
		if ev.axis not in [JOY_AXIS_LEFT_X,JOY_AXIS_LEFT_Y]: return
		get_viewport().set_input_as_handled()
		if absf(ev.axis_value)<Ajustes.zona(false):
			if eje>=0 and eje/2==ev.axis: eje=-1
			return
		dispositivo=familia(Input.get_joy_name(ev.device))
		var dir: int=ev.axis*2+int(ev.axis_value>0)
		if dir!=eje:
			eje=dir
			proximo=Time.get_ticks_msec()+roundi(380/Ajustes.ritmo())
			var c: Control=get_viewport().gui_get_focus_owner()
			if disponible(c): mover(c,dir)
			elif dir>=2: desplazar(lista_activa(null),120 if dir==3 else -120)
			else: enfocar()
		return
	if not ev is InputEventJoypadButton: return
	if not ev.pressed:
		if ev.button_index==JOY_BUTTON_A and suprimir:
			suprimir=false
			get_viewport().set_input_as_handled()
		return
	dispositivo=familia(Input.get_joy_name(ev.device))
	eje=-1
	var foco: Control=get_viewport().gui_get_focus_owner()
	if not disponible(foco):
		enfocar()
		foco=get_viewport().gui_get_focus_owner()
	if not is_instance_valid(Ajustes.panel) and ev.is_action_pressed("linea") and mentor(escena):
		get_viewport().set_input_as_handled()
		return
	if ev.is_action_pressed("ui_cancel"): cancelar(escena)
	elif ev.is_action_pressed("pantalla") and not is_instance_valid(Ajustes.panel): pantalla()
	elif ev.is_action_pressed("ui_accept") and disponible(foco) and not visible_en_lista(foco):
		suprimir=true
		ultimo=null
	elif ev.is_action_pressed("ui_accept") and foco is LineEdit:
		suprimir=true
		abrir_teclado(foco)
	elif ev.is_action_pressed("ui_accept"): return
	elif ev.button_index in [JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_RIGHT,JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_DOWN]:
		for i: int in 4:
			if not ev.is_action_pressed(DIRECCIONES[i]): continue
			if disponible(foco): mover(foco,i)
			elif i>=2: desplazar(lista_activa(null),120 if i==3 else -120)
	elif not is_instance_valid(teclado) and not is_instance_valid(editor): atajo(ev,escena)
	get_viewport().set_input_as_handled()

func atajo(ev: InputEvent,escena: Variant) -> bool:
	if is_instance_valid(Ajustes.panel): return false
	if ev.is_action_pressed("linea") and mentor(escena): return true
	var paso: int=int(ev.is_action_pressed("tab_next"))-int(ev.is_action_pressed("tab_prev"))
	if paso or ev.is_action_pressed("pausa_menu") or ev.is_action_pressed("rapidez") or ev.is_action_pressed("linea"):
		if escena.has_method("simular") and escena.resultado=="":
			if paso: escena.siluetas[int(paso>0)].button_pressed=not escena.siluetas[int(paso>0)].button_pressed
			elif ev.is_action_pressed("pausa_menu"): escena.acciones.get_child(0).pressed.emit()
			elif ev.is_action_pressed("rapidez"): escena.acciones.get_child(1).pressed.emit()
			elif ev.is_action_pressed("linea"): escena.acciones.get_child(2).button_pressed=not escena.linea_ataque
		elif escena.has_method("mostrar") and not GameState.Campana.pendiente(GameState.datos):
			if paso: escena.mostrar(posmod(escena.tab+paso,4))
			elif ev.is_action_pressed("pausa_menu"): escena.mostrar(4)
		return true
	return false

func cancelar(escena: Variant) -> void:
	if is_instance_valid(Ajustes.panel):
		Ajustes.panel.volver()
		return
	if is_instance_valid(teclado): cerrar(false)
	elif is_instance_valid(editor): editor.call("volver")
	elif escena.has_method("inicio"): escena.inicio()
	elif escena.has_method("simular"):
		if escena.resultado!="": escena.volver()
		elif escena.siluetas[0].button_pressed or escena.siluetas[1].button_pressed:
			for s: BaseButton in escena.siluetas: s.button_pressed=false
		else: escena.acciones.get_child(0).pressed.emit()
	elif escena.has_method("mostrar") and not GameState.Campana.pendiente(GameState.datos):
		if escena.tab==0 and escena.sub in [-2,-3,-6,-11,-13]: escena.mostrar(0,-4)
		elif escena.tab==0 and escena.sub in [-12,-14]: escena.mostrar(0,-11)
		elif escena.tab==1 and escena.sub>3: escena.mostrar(1,3)
		elif escena.tab==0 and escena.sub==0: escena.mostrar(4)
		else: escena.mostrar(0)

func pantalla() -> void:
	var v: Window=get_window()
	Ajustes.valores.modo=0 if v.mode==Window.MODE_FULLSCREEN else 1
	if DisplayServer.get_name()=="headless": return
	Ajustes.video()
	Ajustes.guardar()

func abrir_teclado(destino: LineEdit) -> void:
	campo=destino
	original=campo.text
	teclado=PanelContainer.new()
	teclado.theme=TEMA
	teclado.theme_type_variation=&"Pizarra"
	add_child(teclado)
	var pila: VBoxContainer=VBoxContainer.new()
	teclado.add_child(pila)
	var visor: Label=Label.new()
	visor.text=campo.text
	pila.add_child(visor)
	var letras: GridContainer=GridContainer.new()
	letras.columns=10
	pila.add_child(letras)
	for letra: String in ("ABCDEFGHIJKLMNÑOPQRSTUVWXYZ0123456789".split("")):
		tecla(letras,letra,escribir.bind(letra,visor))
	tecla(letras,"Espacio",escribir.bind(" ",visor))
	tecla(letras,"Borrar",escribir.bind("",visor))
	tecla(letras,"Listo",cerrar.bind(true))
	tecla(letras,"Limpiar",func() -> void:
		campo.clear()
		visor.text="")
	for c: Control in letras.get_children():
		var i: int=c.get_index()
		if i%10>0: c.focus_neighbor_left=c.get_path_to(letras.get_child(i-1))
		if i%10<9 and i+1<letras.get_child_count(): c.focus_neighbor_right=c.get_path_to(letras.get_child(i+1))
		if i>=10: c.focus_neighbor_top=c.get_path_to(letras.get_child(i-10))
		if i+10<letras.get_child_count(): c.focus_neighbor_bottom=c.get_path_to(letras.get_child(i+10))
	teclado.reset_size()
	teclado.position=(get_viewport().get_visible_rect().size-teclado.size)/2
	letras.get_child(0).grab_focus()
	move_child(marco,-1)

func tecla(p: Control,t: String,accion: Callable) -> void:
	var b: Button=Button.new()
	b.text=t
	b.custom_minimum_size=Vector2(100,70)
	b.pressed.connect(accion)
	p.add_child(b)

func escribir(t: String,l: Label) -> void:
	campo.text=campo.text.left(-1) if t=="" else campo.text+t
	l.text=campo.text

func cerrar(aceptar: bool) -> void:
	if not aceptar: campo.text=original
	teclado.queue_free()
	teclado=null
	campo.grab_focus()
