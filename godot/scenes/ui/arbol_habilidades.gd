extends Control

const Iconos = preload("res://scenes/ui/iconos_habilidad.gd")
const M = preload("res://scripts/core/models.gd")
const H = preload("res://scripts/combat/habilidades.gd")
const F = preload("res://scripts/core/formacion.gd")
const UI = preload("res://scenes/ui/flujo.gd")
const RAMAS: Array[Color] = [Color("ff8066"),Color("c1d3de"),Color("6ccaff")]
const ORO: Color = Color("f4c460")
const VERDE: Color = Color("86c197")
const VIOLETA: Color = Color("c89af5")
const MARFIL: Color = Color("f4e4c8")
signal elegido(indice: int)
signal personal
const COMBINACIONES: Dictionary = {
	"Murmillo":[[3,5,"La ruptura de guardia abre la oportunidad para Verdugo."],[12,2,"Tras bloquear, aprovecha Represalia con un golpe de escudo."]],
	"Retiarius":[[14,2,"Esquivar aumenta la probabilidad de crítico y puede preparar la estocada."],[4,5,"Cada carga de sangrado aumenta el daño del Segador."],[12,3,"La red da tiempo para ganar distancia con el tridente."]],
	"Secutor":[[12,2,"Reduce la esquiva antes de cargar contra el rival."]],
	"Thraex":[[2,3,"El sangrado permite que Carnicería potencie un crítico."],[14,15,"Provoca una guardia y conecta el golpe para aprovechar el engaño."]],
	"Hoplomachus":[[12,3,"Con lanza, aprovecha la lentitud del rival tras el barrido."],[9,10,"Más bloqueos dan más oportunidades de acelerar la respuesta."]]
}

func pareja(i: int) -> Array:
	for par: Array in COMBINACIONES.get(alumno.tipo,[]):
		if i==par[0] or i==par[1]: return par
	return []
var alumno: M.Gladiador
var cursos: F
var nodos: Array = []
var legado: Array = []
var botones: Array[Button] = []
var ranuras: Array[Button] = []
var seleccion: int = 0
var ver_legado: bool = false
var maestro: Button
var alternar: Button
var fuente: Font

func iniciar(g: M.Gladiador,f: F,inicial: String) -> void:
	alumno = g
	cursos = f
	fuente = get_theme_default_font()
	custom_minimum_size = Vector2(690,494 if get_viewport_rect().size.y>=840 else 422)
	size_flags_horizontal = SIZE_EXPAND_FILL
	size_flags_vertical = SIZE_EXPAND_FILL
	texture_filter = TEXTURE_FILTER_NEAREST
	nodos = H.arbol(g.tipo).duplicate()
	for h: Array in H.heredadas(g.tipo):
		if h[0] in g.aprendidas:
			legado.append(h)
			nodos.append(h)
	for i: int in nodos.size():
		if nodos[i][0]==inicial: seleccion = i
		var b: Button = boton_nodo(i,false)
		b.name = "Tecnica%d" % i
		botones.append(b)
	for grupo: String in ["Insignia","Técnica","Pasiva"]:
		var equipadas: Array[String] = g.ranuras(grupo)
		for j: int in H.CUPOS[grupo]:
			var indice: int = -1
			if j<equipadas.size():
				for i: int in nodos.size():
					if nodos[i][0]==equipadas[j]: indice = i
			var b: Button = boton_nodo(indice,true)
			b.name = "Ranura%d" % ranuras.size()
			ranuras.append(b)
	maestro = Button.new()
	maestro.text = "Doctore  %d/%d" % [f.ocupadas(),f.plazas()] if f.estado.contratado else "Ver entrenadores"
	maestro.pressed.connect(func() -> void: personal.emit())
	add_child(maestro)
	UI.tacto(maestro)
	alternar = Button.new()
	alternar.pressed.connect(func() -> void: seleccionar(0 if ver_legado else 16))
	add_child(alternar)
	UI.tacto(alternar)
	resized.connect(ordenar)
	seleccionar(seleccion)

func boton_nodo(i: int,slot: bool) -> Button:
	var b: Button = Button.new()
	b.flat = true
	b.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	if i>=0:
		b.accessibility_name = nodos[i][0]
		b.pressed.connect(seleccionar.bind(i))
		UI.tacto(b)
	else:
		b.disabled = true
		b.mouse_default_cursor_shape = CURSOR_ARROW
	b.draw.connect(dibujar_boton.bind(b,i,slot))
	add_child(b)
	return b

func seleccionar(i: int) -> void:
	seleccion = i
	ver_legado = i>=16
	ordenar()
	for b: Button in botones+ranuras: b.queue_redraw()
	elegido.emit(i)

func ordenar() -> void:
	var w: float = size.x
	var alto: int=70 if size.y>=494 else 56
	var centro: float = w/2
	maestro.position = Vector2(w-194,6)
	maestro.size = Vector2(184,alto)
	alternar.visible = not legado.is_empty()
	alternar.text = "Ver árbol" if ver_legado else "Legado  ·  %d" % legado.size()
	alternar.position = Vector2(10,6)
	alternar.size = Vector2(157,alto)
	for i: int in botones.size():
		var b: Button = botones[i]
		b.visible = (i>=16)==ver_legado
		if i==0:
			b.size = Vector2(292,alto)
			b.position = Vector2(centro-146,5).round()
		elif i>=16:
			b.size = Vector2(w/2-26,alto).floor()
			b.position = Vector2(16+((i-16)%2)*w/2,92+((i-16)/2)*76).round()
		else:
			var j: int = (i-1)%5
			var x: float = w*((i-1)/5+0.5)/3.0
			if j>0: x += (-1 if j<3 else 1)*w/12
			b.size = Vector2(minf(116,floorf(w/6)-14),alto)
			var paso: float = (size.y-302)/2.0
			b.position = Vector2(x-b.size.x/2,104+paso*(0 if j==0 else 1 if j%2 else 2)).round()
	for i: int in ranuras.size():
		var x: float = [0.10,0.27,0.37,0.47,0.68,0.78,0.88][i]*w
		ranuras[i].position = Vector2(x-alto*0.5,size.y-alto-6).round()
		ranuras[i].size = Vector2(alto,alto)
	queue_redraw()

func rotulo(p: Vector2,w: float,s: String,c: Color,tam: int = 20) -> void:
	draw_string(fuente,p.round(),s,HORIZONTAL_ALIGNMENT_CENTER,w,tam,c)

func _draw() -> void:
	if botones.is_empty(): return
	var w: float = size.x
	var tercio: float = w/3
	var fondo: StyleBox=preload("res://scenes/ui/tema_piloto.gd").marco("barra")
	draw_style_box(fondo,Rect2(Vector2.ZERO,size))
	if legado.is_empty():
		rotulo(Vector2(6,30),180,"BARRACAS  ·  NV. %d" % cursos.nivel(),ORO)
		rotulo(Vector2(6,51),180,"%d / 16 aprendidas" % alumno.aprendidas.size(),MARFIL)
	if ver_legado:
		rotulo(Vector2(w/2-145,40),290,"TÉCNICAS DE LEGADO",ORO,20)
	else:
		for r: int in 3:
			var x: float = tercio*r
			var color: Color = RAMAS[r]
			draw_rect(Rect2(x+5,79,tercio-10,size.y-184),Color(color,0.065))
			rotulo(Vector2(x,98),tercio,F.RAMAS[r].to_upper(),color,20)
		for i: int in range(1,16):
			var padre: int = F.anterior(i)
			var a: Vector2 = botones[padre].get_rect().get_center()
			var b: Vector2 = botones[i].get_rect().get_center()
			var y: float = 71 if padre==0 else (a.y+b.y)/2
			var tono: Color = ORO if nodos[i][0] in alumno.aprendidas else RAMAS[(i-1)/5].darkened(0.5)
			var fin: Vector2 = Vector2(b.x,78) if padre==0 else b
			draw_polyline(PackedVector2Array([a,Vector2(a.x,y),Vector2(b.x,y),fin]),tono,3)
	draw_line(Vector2(12,size.y-99),Vector2(w-12,size.y-99),Color("75573d"),2)
	rotulo(Vector2(0,size.y-84),w*0.2,"INSIGNIA",VIOLETA)
	rotulo(Vector2(w*0.2,size.y-84),w*0.34,"ACTIVAS / REACTIVAS",ORO)
	rotulo(Vector2(w*0.62,size.y-84),w*0.32,"PASIVAS",VERDE)

func dibujar_boton(b: Button,i: int,slot: bool) -> void:
	var caja: StyleBoxFlat = StyleBoxFlat.new()
	caja.set_corner_radius_all(8)
	caja.set_border_width_all(2)
	var rect: Rect2 = Rect2(Vector2.ZERO,b.size)
	if i<0:
		caja.bg_color = Color("191716")
		caja.border_color = Color("68533d")
		b.draw_style_box(caja,rect)
		b.draw_string(fuente,Vector2(0,36),"–",HORIZONTAL_ALIGNMENT_CENTER,b.size.x,24,Color("94795c"))
		return
	var nombre: String = nodos[i][0]
	var aprendida: bool = nombre in alumno.aprendidas
	var equipada: bool = aprendida and nombre not in alumno.desactivadas
	var en_curso: bool = alumno.en_estudio==nombre
	var tono: Color = VIOLETA if i==0 else MARFIL if i>=16 else RAMAS[(i-1)/5]
	var bloqueada: bool = not aprendida and not en_curso and cursos.bloqueo(alumno,i)!=""
	caja.bg_color = Color("252328") if bloqueada else Color("211a16").lerp(tono,0.24 if seleccion==i else 0.11)
	caja.border_color = ORO if equipada else VERDE if aprendida else Color("57d6dc") if en_curso else tono.darkened(0.58 if bloqueada else 0.1)
	b.draw_style_box(caja,rect)
	if seleccion==i:
		var borde: StyleBoxFlat = caja.duplicate()
		borde.draw_center = false
		borde.border_color = MARFIL
		b.draw_style_box(borde,rect.grow(3))
	var pos: Vector2 = Vector2((b.size.x-40)/2 if slot else 9,roundf((b.size.y-40)/2))
	b.draw_texture_rect(Iconos.obtener(alumno.tipo,i,nombre),Rect2(pos,Vector2(40,40)),false,Color("b8aeb0") if bloqueada else Color.WHITE)
	if slot: return
	if i==0 or i>=16:
		b.draw_string(fuente,Vector2(54,22),"INSIGNIA" if i==0 else "LEGADO",HORIZONTAL_ALIGNMENT_LEFT,b.size.x-72,20,tono)
		b.draw_string(fuente,Vector2(54,44),nombre,HORIZONTAL_ALIGNMENT_LEFT,b.size.x-64,20,MARFIL)
	else:
		b.draw_string(fuente,Vector2(46,35),F.etiqueta(i),HORIZONTAL_ALIGNMENT_CENTER,b.size.x-51,20,tono)
	if bloqueada:
		var p: Vector2 = Vector2(b.size.x-17,5)
		b.draw_rect(Rect2(p+Vector2(2,0),Vector2(6,7)),Color("c7b69d"),false,2)
		b.draw_rect(Rect2(p+Vector2(0,4),Vector2(10,7)),Color("c7b69d"))
	elif equipada or en_curso:
		b.draw_circle(Vector2(b.size.x-10,10),4,caja.border_color)
