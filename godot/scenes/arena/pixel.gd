extends RefCounted

const TEMA = preload("res://assets/theme_romano.tres")
static var tinta: Dictionary = {
	"#":TEMA.get_color("sombra","Romano"), "c":TEMA.get_color("cuero","Romano"),
	"o":TEMA.get_color("oro","Romano"), "a":TEMA.get_color("acero","Romano"),
	"r":TEMA.get_color("sangre","Romano"), "s":TEMA.get_color("arena","Romano"),
	"b":Color("915432"), "y":Color("ffda79"), "w":Color("fff3cf"),
	"d":Color("424453"), "l":Color("b9ced0"), "p":Color("d58451"),
	"h":Color("ffbd79"), "v":Color("561f28"), "R":Color("ed5133"),
	"t":Color("183446"), "u":Color("276878"), "U":Color("62bcbc")
}
var img: Image
var rival: bool
var contorno: Color = tinta["#"]

func _init(ancho: int, alto: int, azul: bool = false) -> void:
	img = Image.create(ancho,alto,false,Image.FORMAT_RGBA8)
	rival = azul

func color(k: String) -> Color:
	if k == "#": return contorno
	if rival:
		match k:
			"v": return tinta.t
			"r": return tinta.u
			"R": return tinta.U
	return tinta[k]

func rect(x: int,y: int,w: int,h: int,k: String) -> void:
	img.fill_rect(Rect2i(x,y,w,h),color(k))

func sello(x: int,y: int,lineas: Array) -> void:
	for j: int in lineas.size():
		var linea: String = lineas[j]
		for i: int in linea.length():
			if linea[i] != ".": rect(x+i,y+j,1,1,linea[i])

func trazo(a: Vector2i,b: Vector2i,grosor: int,k: String) -> void:
	var pasos: int = maxi(1,maxi(absi(b.x-a.x),absi(b.y-a.y)))
	for i: int in pasos+1:
		var pos: Vector2i = Vector2i(Vector2(a).lerp(Vector2(b),float(i)/pasos).round())
		rect(pos.x-grosor/2,pos.y-grosor/2,grosor,grosor,k)

