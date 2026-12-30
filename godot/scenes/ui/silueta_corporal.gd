extends BaseButton

const L = preload("res://scripts/core/lesiones.gd")
const ZONAS = L.T.A.ZONAS
const TITULOS: Array[String] = ["Cabeza","Torso","Brazo der.","Brazo izq.","Pierna der.","Pierna izq."]
const COLORES: Array[Color] = [Color("80ce87"),Color("ffdd59"),Color("ff963f"),Color("ff5853"),Color("c58aff")]
# Cuerpo frontal de 32 × 48. Cada tramo se define por x, y, ancho y alto.
const PIEZAS: Array = [
	[[13,1,6,1],[12,2,8,5],[13,7,6,2],[14,9,4,1]],
	[[11,11,10,1],[10,12,12,6],[11,18,10,3],[12,21,8,3],[11,24,10,3]],
	[[6,12,3,2],[5,14,4,5],[4,19,4,4],[3,23,4,4],[3,27,3,2]],
	[[23,12,3,2],[23,14,4,5],[24,19,4,4],[25,23,4,4],[26,27,3,2]],
	[[10,28,5,6],[10,34,4,3],[9,37,4,7],[7,44,6,2],[6,46,7,1]],
	[[17,28,5,6],[18,34,4,3],[19,37,4,7],[19,44,6,2],[19,46,7,1]]
]
var lado: int
var grados: Dictionary = {}
var valores: Dictionary = {}

func _ready() -> void:
	toggle_mode = true
	custom_minimum_size = Vector2(70,70)
	size = custom_minimum_size
	z_index = 4
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	toggled.connect(func(_abierto: bool) -> void: queue_redraw())

func sincronizar(f: Variant,t: L.T,ancho: float) -> void:
	position = Vector2(324 if lado==0 else ancho-394,10)
	if grados!=f.lesiones.grados or valores!=t.puntos:
		grados = f.lesiones.grados.duplicate()
		valores = t.puntos.duplicate()
		queue_redraw()

func _draw() -> void:
	if grados.is_empty(): return
	draw_style_box(preload("res://scenes/ui/tema_piloto.gd").marco("piedra"),Rect2(Vector2.ZERO,size))
	draw_rect(Rect2(Vector2.ZERO,size),Color("efc273" if button_pressed else "966735"),false,2)
	for i: int in ZONAS.size():
		var color: Color = COLORES[grados[ZONAS[i]]]
		for tramo: Array in PIEZAS[i]:
			var r: Rect2 = Rect2(19+tramo[0],11+tramo[1],tramo[2],tramo[3])
			draw_rect(r,color)
			draw_rect(Rect2(r.position,r.size*Vector2(0,1)+Vector2(1,0)),color.lightened(0.35))
			draw_rect(Rect2(r.end.x-1,r.position.y,1,r.size.y),color.darkened(0.35))
	draw_rect(Rect2(52,49,7,2),Color("efc273"))
	if not button_pressed: draw_rect(Rect2(55,46,2,8),Color("efc273"))
	if not button_pressed: return
	var x: float = -312 if lado==0 else 0
	draw_rect(Rect2(x,74,376,204),Color("241710fa"))
	draw_rect(Rect2(x,74,376,204),Color("c08b48"),false,2)
	var fuente: Font = get_theme_default_font()
	for i: int in ZONAS.size():
		var y: float = 92+i*32
		var n: int = grados[ZONAS[i]]
		draw_rect(Rect2(x+14,y-13,10,10),COLORES[n])
		draw_string(fuente,Vector2(x+34,y),TITULOS[i],HORIZONTAL_ALIGNMENT_LEFT,115,20,Color("f1debf"))
		draw_string(fuente,Vector2(x+152,y),L.NOMBRES[n],HORIZONTAL_ALIGNMENT_LEFT,152,20,COLORES[n])
		draw_string(get_theme_font("font","Cifra"),Vector2(x+304,y),str(floori(valores[ZONAS[i]])),HORIZONTAL_ALIGNMENT_RIGHT,54,20,Color("f1debf"))
