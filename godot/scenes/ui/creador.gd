extends ColorRect

const F = preload("res://scripts/core/fundador.gd")
const Arte = preload("res://scenes/arena/legionario.gd")
const Cara = preload("res://scenes/arena/fisonomia.gd")
const CAMPOS: Dictionary = {
	"piel":["Piel","Cobre","Caoba","Arena","Canela","Ébano","Miel"],
	"pelo":["Cabello","Castaño oscuro","Castaño","Negro","Cobrizo","Gris","Dorado","Plata"],
	"corte":["Peinado","Rapado","Cresta","Corto","Con cinta"],
	"barba":["Barba","Sin barba","Bigote","Recortada","Larga"],
	"cuerpo":["Complexión","Ágil","Media","Robusta"],
	"marca":["Cicatriz","Ninguna","Ceja","Mejilla"],
	"tela":["Túnica","Carmesí","Turquesa","Púrpura","Arcilla","Azul","Oliva"]}
const ESTILOS: Array = [
	["19","Bastión","Resiste con el escudo y domina el cuerpo a cuerpo."],
	["4","Red y tridente","Mantén la distancia y esquiva. Sin escudo."],
	["6","Persecución","Cierra distancias y presiona a rivales ágiles."],
	["47","Flanqueo","Ataca en ángulo y rompe la guardia rival."],
	["2","Contraataque","Controla la distancia con lanza y castiga fallos."]]
var perfil: String
var ficha: Dictionary = F.sortear()
var paciente: Variant
var sucesion: bool
var ocultos: Array[Control] = []
var panel: VBoxContainer
var actor: Arte
var retrato: TextureRect
var entrada: LineEdit
var aviso: Label
var clases: bool = false
var botones: Array[Button] = []
var final: Callable

func abrir(host: Control, escuela: String, al_terminar: Callable, recluta: Variant=null, era: bool=false) -> void:
	perfil = escuela
	final = al_terminar
	paciente = recluta
	sucesion = era
	color = Color("1e1b18")
	for hijo: Node in host.get_children():
		if hijo is Control and hijo.visible:
			ocultos.append(hijo)
			hijo.hide()
	host.add_child(self)
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	theme = preload("res://scenes/ui/tema_piloto.gd").crear(host.theme)
	Mandos.editor = self
	if paciente: ficha.nombre = paciente.nombre
	dibujar()

func fila(p: Control) -> HBoxContainer:
	var r: HBoxContainer = HBoxContainer.new()
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	r.add_theme_constant_override("separation",16)
	p.add_child(r)
	return r

func texto(p: Control,s: String,tam: int=22) -> Label:
	var l: Label = Label.new()
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.text = s
	l.add_theme_font_size_override("font_size",tam)
	l.add_theme_color_override("font_color",Color("d9a441" if tam>=28 else "e8d8b5"))
	p.add_child(l)
	return l

func boton(p: Control,s: String,accion: Callable,ancho: int=230) -> Button:
	var b: Button = Button.new()
	b.text = s
	b.custom_minimum_size = Vector2(ancho,70)
	b.pressed.connect(accion)
	p.add_child(b)
	return b

func dibujar() -> void:
	for h: Node in get_children():
		remove_child(h)
		h.queue_free()
	botones.clear()
	var centro: CenterContainer = CenterContainer.new()
	add_child(centro)
	centro.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	panel = VBoxContainer.new()
	panel.add_theme_constant_override("separation",16)
	centro.add_child(panel)
	texto(panel,"Nombre de gladiador" if paciente else "III   ·   Elige tu escuela de combate" if clases else "II   ·   Tu primer gladiador",36)
	texto(panel,perfil+"    /    "+ficha.nombre if clases else "Conserva su nombre o escribe uno nuevo." if paciente else perfil+"    /    El aspecto es estético. Las marcas de origen no cuentan como heridas.")
	if clases: elegir()
	else: personalizar()
	aviso = texto(panel,"")
	var nav: HBoxContainer = fila(panel)
	boton(nav,"Volver",volver)
	if clases:
		var dificultad: Button=boton(nav,"",ciclo,270)
		dificultad.name="Dificultad"
		actualizar_modo(dificultad)
	if not paciente: boton(nav,"Clase al azar" if clases else "Aleatorio",azar)
	var siguiente: Button = boton(nav,"Guardar nombre" if paciente else "Fundar ludus" if clases else "Elegir clase",confirmar,280)
	siguiente.name = "Confirmar"
	siguiente.theme_type_variation = &"Comprar"
	Mandos.preparar(panel)
	if clases: botones[F.CLASES.find(ficha.tipo)].grab_focus()
	else:
		entrada.grab_focus()
		entrada.select_all()

func personalizar() -> void:
	var contenido: HBoxContainer = fila(panel)
	var izquierda: VBoxContainer = VBoxContainer.new()
	izquierda.alignment = BoxContainer.ALIGNMENT_CENTER
	izquierda.add_theme_constant_override("separation",20)
	contenido.add_child(izquierda)
	retrato = Arte.individual(paciente,6) if paciente else Arte.efigie(Cara.clave("inicio",ficha.aspecto),[],7)
	var galeria: HBoxContainer = fila(izquierda)
	galeria.add_child(retrato)
	if not paciente:
		var peana: Control = Control.new()
		peana.custom_minimum_size = Vector2(200,268)
		galeria.add_child(peana)
		actor = Arte.new()
		peana.add_child(actor)
		actor.preparar(ficha.tipo,false)
		actor.position = Vector2(92,252)
		actor.atuendo = {"uid":"inicio","aspecto":ficha.aspecto,"escudo":false}
		pose()
	texto(izquierda,"Nombre del gladiador")
	entrada = LineEdit.new()
	entrada.custom_minimum_size = Vector2(380,70)
	entrada.max_length = 20
	entrada.text = ficha.nombre
	entrada.alignment = HORIZONTAL_ALIGNMENT_CENTER
	entrada.text_changed.connect(func(s: String) -> void: ficha.nombre=s)
	entrada.text_submitted.connect(func(_s: String) -> void: confirmar())
	izquierda.add_child(entrada)
	if paciente: return
	var derecha: VBoxContainer = VBoxContainer.new()
	derecha.add_theme_constant_override("separation",8)
	contenido.add_child(derecha)
	for k: String in CAMPOS:
		var b: Button = boton(derecha,leyenda(k),cambiar.bind(k),510)
		botones.append(b)

func leyenda(k: String) -> String:
	return "%s    ·    %s    ›"%[CAMPOS[k][0],CAMPOS[k][1+int(ficha.aspecto[k])]]

func cambiar(k: String) -> void:
	ficha.aspecto[k] = (int(ficha.aspecto[k])+1)%F.LIMITES[k]
	refrescar()

func pose() -> void:
	actor.atuendo.aspecto = ficha.aspecto
	actor.posar("idle",0,"daga",90,Vector2.RIGHT)
	actor.scale = Vector2.ONE*5
	actor.arma.hide()

func refrescar() -> void:
	pose()
	retrato.texture = ImageTexture.create_from_image(Cara.busto(Cara.clave("inicio",ficha.aspecto),[]))
	for i: int in botones.size(): botones[i].text = leyenda(CAMPOS.keys()[i])

func elegir() -> void:
	var tarjetas: HBoxContainer = fila(panel)
	for i: int in F.CLASES.size():
		var marco: PanelContainer = PanelContainer.new()
		marco.theme_type_variation = &"Pizarra"
		tarjetas.add_child(marco)
		var pila: VBoxContainer = VBoxContainer.new()
		pila.add_theme_constant_override("separation",16)
		marco.add_child(pila)
		var icono: TextureRect = TextureRect.new()
		icono.texture = Arte.pieza(ESTILOS[i][0])
		icono.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icono.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icono.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icono.custom_minimum_size = Vector2(132,132)
		pila.add_child(icono)
		texto(pila,ESTILOS[i][1],23)
		var nota: Label = texto(pila,ESTILOS[i][2])
		nota.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		nota.custom_minimum_size = Vector2(202,122)
		var b: Button = boton(pila,F.CLASES[i],seleccionar.bind(i),210)
		b.toggle_mode = true
		botones.append(b)
	seleccionar(F.CLASES.find(ficha.tipo))

func seleccionar(i: int) -> void:
	ficha.tipo = F.CLASES[i]
	for j: int in botones.size():
		botones[j].set_pressed_no_signal(j==i)
		botones[j].theme_type_variation = &"Comprar" if j==i else &"Filtro"
		botones[j].text = ("◆ " if j==i else "")+F.CLASES[j]

func actualizar_modo(b: Button) -> void:
	var modo: int=ficha.get("modo",1)
	b.text="Campaña · "+["Fácil","Normal","Difícil"][modo]
	aviso.text=["Daño recibido −5 %   ·   Conservas 20–40 % del daño   ·   Oro y XP +10 %",
		"Daño normal   ·   Conservas 46–66 % del daño   ·   Oro y XP +5 %",
		"Daño recibido +5 %   ·   Conservas 75–95 % del daño   ·   Oro y XP −5 %"][modo]

func ciclo() -> void:
	ficha.modo=(int(ficha.get("modo",1))+1)%3
	actualizar_modo(panel.find_child("Dificultad",true,false) as Button)

func azar() -> void:
	var nueva: Dictionary = F.sortear()
	if clases:
		while nueva.tipo==ficha.tipo: nueva = F.sortear()
		seleccionar(F.CLASES.find(nueva.tipo))
	else:
		ficha.aspecto = nueva.aspecto
		ficha.nombre = nueva.nombre
		entrada.text = ficha.nombre
		refrescar()

func confirmar() -> void:
	if not clases:
		ficha.nombre = entrada.text.strip_edges()
		if not F.valido(ficha.nombre):
			aviso.text = "Escribe un nombre de 1 a 20 caracteres."
			return
		if not paciente:
			clases = true
			dibujar()
			return
	var ok: bool
	if paciente: ok = GameState.renombrar(paciente,ficha.nombre)
	elif sucesion: ok = GameState.continuar_era("nueva",perfil,[ficha])
	else: ok = GameState.nueva(perfil,[ficha])
	if not ok:
		aviso.text = "No se pudo guardar. Revisa el nombre y el espacio disponible."
		return
	if not paciente: preload("res://scenes/ui/flujo.gd").recordar(perfil)
	cerrar()
	final.call()

func volver() -> void:
	if clases:
		clases = false
		dibujar()
	else: cerrar()

func cerrar() -> void:
	Mandos.editor = null
	hide()
	for h: Control in ocultos:
		if is_instance_valid(h): h.show()
	Mandos.preparar(get_parent())
	queue_free()
