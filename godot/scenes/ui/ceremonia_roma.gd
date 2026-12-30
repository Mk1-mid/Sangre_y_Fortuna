extends VBoxContainer

const UI=preload("res://scenes/ui/flujo.gd")
const OPCIONES: Dictionary={"libre":"Modo libre","sucesion":"Entregar la escuela","nueva":"Nueva campaña"}
const AYUDA: Dictionary={"libre":"Conservas la escuela y sigues jugando sin límite de días.","sucesion":"Tu era queda archivada. Jugarás como sucesor con la misma plantilla, bienes y obligaciones.","nueva":"Empieza desde cero en otro perfil. Podrás volver a esta escuela desde Partidas."}
var ui: Variant
var campo: LineEdit
var ayuda: Label
var confirmar: Button
var opcion: String=""
var botones: Dictionary={}

func construir(hub: Variant,c: Dictionary) -> void:
	ui=hub
	add_theme_constant_override("separation",12)
	var arco: Control=Control.new()
	arco.custom_minimum_size.y=82
	add_child(arco)
	arco.draw.connect(dibujar.bind(arco))
	var centro: VBoxContainer=VBoxContainer.new()
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	arco.add_child(centro)
	var titulo: Label=ui.texto(centro,"Campeones de Roma",ui.GOLD,32)
	titulo.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var lema: Label=ui.texto(centro,"La gloria es eterna. Tus gladiadores no.","E8D8B5",19)
	lema.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var galeria: Variant=preload("res://scenes/ui/atrio.gd").new()
	galeria.etapa=6
	galeria.custom_minimum_size.y=96 if ui.amplio() else 48
	galeria.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(galeria)
	var acta: VBoxContainer=ui.caja(self,"Papiro")
	var nombre: Label=ui.texto(acta,"%s   ·   Final del día %d   /   %s venció a %s"%[c.escuela,c.dia,c.campeon,c.rival],"853122",23)
	nombre.clip_text=false
	nombre.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	var fila: HBoxContainer=ui.fila(acta)
	for g: Variant in GameState.equipo.gladiadores:
		if g.uid==c.get("uid","") and g.uid!="":
			fila.add_child(preload("res://scenes/arena/legionario.gd").individual(g,4))
			break
	var cifras: VBoxContainer=VBoxContainer.new()
	var marcas: VBoxContainer=VBoxContainer.new()
	for p: VBoxContainer in [cifras,marcas]:
		p.size_flags_horizontal=SIZE_EXPAND_FILL
		p.add_theme_constant_override("separation",9)
		fila.add_child(p)
	ui.texto(cifras,"LEGADO DEL LANISTA","783722",20)
	ui.linea_curso(cifras,"%d días   ·   %d oro   ·   %d honra"%[c.dias,c.oro,c.honra],ui.INK)
	ui.linea_curso(cifras,"Caídos  %d   ·   Retirados  %d"%[c.caidos,c.retirados],ui.INK)
	ui.linea_curso(cifras,"Reliquias recuperadas  %d / 5   ·   "%c.reliquias.size()+(", ".join(c.reliquias) if c.reliquias else "Ninguna"),ui.INK)
	ui.texto(marcas,"RÉCORDS DE LA ESCUELA","783722",20)
	for s: String in c.records: ui.linea_curso(marcas,s,ui.INK)
	if c.estado!="pendiente":
		ui.linea_curso(self,"Era archivada   /   "+OPCIONES[c.estado]+("   ·   "+c.destino if c.has("destino") else ""),ui.GOLD)
		ui.boton(self,"Volver a la Villa",ui.mostrar.bind(0))
		return
	var rutas: HBoxContainer=ui.fila(self)
	for k: String in OPCIONES:
		var b: Button=ui.boton(rutas,OPCIONES[k],elegir.bind(k))
		b.toggle_mode=true
		botones[k]=b
	ayuda=ui.texto(self,"Elige el destino de tu escuela. El acta quedará en el Atrium.",ui.GOLD,18)
	ayuda.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	ayuda.clip_text=false
	var acciones: HBoxContainer=ui.fila(self)
	campo=LineEdit.new()
	campo.max_length=32
	campo.size_flags_horizontal=SIZE_EXPAND_FILL
	campo.custom_minimum_size.y=56
	campo.visible=false
	acciones.add_child(campo)
	confirmar=ui.boton(acciones,"Confirmar decisión",aceptar)
	confirmar.disabled=true

func elegir(k: String) -> void:
	if opcion!=k: campo.clear()
	opcion=k
	for id: String in botones: botones[id].set_pressed_no_signal(id==k)
	ayuda.text=AYUDA[k]
	campo.visible=k!="libre"
	campo.placeholder_text="Nombre del sucesor" if k=="sucesion" else "Nombre de la nueva escuela"
	confirmar.disabled=false

func aceptar() -> void:
	if opcion=="nueva":
		var nombre: String = campo.text.strip_edges()
		var ruta: String = SaveManager.ruta(nombre)
		if ruta=="" or FileAccess.file_exists(ruta):
			ayuda.text = "Elige un nombre válido y sin usar."
		else: ui.fundar(nombre,true)
		return
	if not GameState.continuar_era(opcion,campo.text):
		ayuda.text="No se pudo guardar. Revisa el nombre y usa un perfil nuevo si empiezas otra campaña."
		return
	ui.seleccionado=0
	ui.mostrar(0,0,"Sucesión · "+campo.text.strip_edges() if opcion=="sucesion" else OPCIONES[opcion])

func dibujar(p: Control) -> void:
	for signo: int in [-1,1]:
		var x: float=p.size.x/2+signo*260
		p.draw_rect(Rect2(x if signo==1 else 16,39,p.size.x/2-276,2),Color("936338"))
		for i: int in 9:
			var a: float=i*0.21
			var base: Vector2=Vector2(p.size.x/2+signo*(180+43*sin(a)),70-54*(1-cos(a))).round()
			for j: int in 5:
				p.draw_rect(Rect2(base+Vector2(signo*j*3,-j*2),Vector2(4,4 if j in [0,4] else 7)),Color("ffdc85" if i%2 else "d9a441"))
