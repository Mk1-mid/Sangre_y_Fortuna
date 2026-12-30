extends RefCounted

# Insignia, ofensiva, defensiva y situacional, en el orden de escuela.gd.
const MOTIVOS: Dictionary = {
	"Murmillo":[
		"yelmo fuego","maza fuerza","escudo choque","torre impulso","hacha fuerza","hacha gota",
		"escudo estrella","torre doble","torre estrella","peto gota","vida fuego",
		"bota roca","espada vuelta","escudo rayo","vida viento","maza roca"],
	"Retiarius":[
		"tridente viento","daga impulso","tridente cadena","tridente triple","tridente gota","tridente ola",
		"ojo estrella","bota vuelta","figura viento","tridente muro","tridente choque",
		"bota viento","red impulso","red toxina","figura luna","ojo fuego"],
	"Secutor":[
		"yelmo estrella","espada estrella","yelmo impulso","daga ojo","maza choque","maza grieta",
		"escudo sol","yelmo muro","escudo doble","peto toxina","vida sol",
		"vida estrella","ojo mira","bota cadena","cadena grieta","figura cierre"],
	"Thraex":[
		"daga luna","daga estrella","daga gota","hacha triple","daga toxina","frasco toxina",
		"peto viento","espada choque","figura humo","vida muro","vida luna",
		"ojo luna","bota impulso","daga sombra","espada doble","ojo humo"],
	"Hoplomachus":[
		"lanza sol","lanza mira","lanza grieta","lanza fuego","lanza vuelta","lanza gota",
		"peto estrella","vida fuerza","torre roca","lanza muro","escudo vuelta",
		"ojo muro","lanza ola","lanza cierre","ojo doble","bota mira"]
}
const LEGADO: Dictionary = {
	"Golpe Certero":"espada mira","Carga feroz":"espada impulso","Estocada final":"espada gota",
	"Guardia firme":"escudo roca","Muro de escudos":"torre muro","Temple de hierro":"peto roca",
	"Paso lateral":"bota luna","Giro evasivo":"bota ola","Salida veloz":"figura impulso"
}
const BRONCE: Color = Color("cf8640")
const ORO: Color = Color("ffdb87")
const ACERO: Color = Color("93afc5")
const LUZ: Color = Color("fff1cd")
const TINTA: Color = Color("322334")
static var cache: Dictionary = {}
var lienzo: Image

static func obtener(tipo: String,indice: int,nombre: String) -> Texture2D:
	var clave: String = MOTIVOS[tipo][indice] if indice>=0 and indice<16 else LEGADO.get(nombre,"espada sol")
	if not cache.has(clave):
		var artista: RefCounted = new()
		cache[clave] = artista.pintar(clave)
	return cache[clave]

func punto(x: int,y: int,c: Color) -> void:
	if x>=0 and y>=0 and x<20 and y<20: lienzo.set_pixel(x,y,c)

func trazo(x: int,y: int,u: int,v: int,c: Color) -> void:
	var largo: int = maxi(absi(u-x),absi(v-y))
	for i: int in largo+1:
		var t: float = float(i)/maxi(1,largo)
		punto(roundi(lerpf(x,u,t)),roundi(lerpf(y,v,t)),c)

func pintar(clave: String) -> ImageTexture:
	lienzo = Image.create(20,20,false,Image.FORMAT_RGBA8)
	var partes: PackedStringArray = clave.split(" ")
	var forma: String = partes[0]
	var detalle: String = partes[1]
	var c: Color = Color("ffd670")
	if detalle in ["fuego","gota","triple","grieta","choque"]: c = Color("ff624a")
	if detalle in ["viento","ola","humo","vuelta","impulso"]: c = Color("63d8ff")
	if detalle in ["luna","sombra","cierre"]: c = Color("d696ff")
	if detalle=="toxina": c = Color("95ed66")
	match forma:
		"espada","daga","lanza","tridente","maza","hacha":
			trazo(3,17,14,6,BRONCE)
			trazo(3,16,14,5,ORO)
			trazo(2,16,4,18,ORO)
			match forma:
				"espada","daga","lanza":
					var base: int = 11 if forma=="lanza" else 6
					var fin: int = 14 if forma=="daga" else 17
					for x: int in range(base,fin):
						trazo(x,18-x,x,21-x,ACERO)
						punto(x,18-x,LUZ)
					trazo(fin-2,21-fin,fin,18-fin,LUZ)
					trazo(base-2,18-base,base+2,22-base,ORO)
				"tridente":
					for d: int in [-4,0,4]:
						trazo(11+d,9+d,17+mini(0,d*2),3+maxi(0,d*2),ACERO)
						trazo(11,9,11+d,9+d,ORO)
						trazo(12+d,8+d,17+mini(0,d*2),2+maxi(0,d*2),LUZ)
				"maza":
					for i: int in 6: trazo(10+i,5-i/2,15+i/2,10-i,ACERO)
					trazo(10,5,14,1,LUZ)
					trazo(12,7,16,3,ORO)
				"hacha":
					for i: int in 6:
						trazo(8+i,3+i/2,10+i,9-i/2,ACERO)
						trazo(11+i/2,8+i,16-i/2,6+i,LUZ)
					trazo(9,10,17,2,BRONCE)
		"escudo","torre","peto","yelmo":
			for y: int in range(3,18):
				var ancho: int = 6
				if forma=="escudo": ancho = mini(7,18-y)
				if forma=="peto": ancho = 4 if y>10 else 7
				if forma=="yelmo": ancho = mini(7,y+1)
				trazo(9-ancho,y,9+ancho,y,BRONCE)
				trazo(10-ancho,y,8+ancho,y,Color("637790") if forma!="yelmo" else ORO)
				trazo(10-ancho,y,9,y,ACERO if forma!="yelmo" else BRONCE)
			trazo(3,3,15,3,LUZ)
			trazo(9,4,9,16,ORO)
			if forma=="yelmo":
				trazo(3,10,16,10,TINTA)
				for y: int in range(11,18): trazo(7,y,11,y,TINTA)
				trazo(9,9,9,13,LUZ)
				trazo(5,2,14,2,Color("f34e37"))
			elif forma=="peto":
				for y: int in [6,11,14]: trazo(6,y,12,y,BRONCE)
			else:
				for i: int in range(-3,4): trazo(9+i,7+absi(i),9+i,13-absi(i),ORO)
				trazo(8,9,9,8,LUZ)
		"vida":
			for y: int in range(5,18):
				var w: int = mini(7,18-y)
				trazo(9-w,y,9+w,y,Color("ba3943"))
				trazo(9-w,y,8,y,Color("ff755b"))
			trazo(4,4,7,4,LUZ)
			trazo(11,4,14,4,Color("ff755b"))
			trazo(9,5,9,7,TINTA)
		"ojo":
			for x: int in range(2,18):
				var r: int = 4-absi(x-10)/2
				trazo(x,10-r,x,10+r,LUZ)
				if absi(x-10)<4: trazo(x,10-r,x,10+r,c)
			trazo(10,7,10,13,TINTA)
			punto(9,8,LUZ)
		"red","cadena":
			for i: int in range(0,13,4):
				trazo(2+i,4,14,16-i,ORO)
				trazo(2,4+i,14-i,16,BRONCE)
				trazo(2+i,16,14,4+i,LUZ)
				trazo(2,16-i,14-i,4,ACERO)
			if forma=="cadena": trazo(2,11,15,11,TINTA)
		"bota":
			for x: int in range(5,12): trazo(x,4,x-2,15,BRONCE)
			for y: int in range(12,17): trazo(4,y,y, y,ORO)
			trazo(4,17,16,17,ACERO)
			for y: int in [5,8,11]: trazo(4,y,11,y,LUZ)
		"figura":
			for y: int in range(3,8): trazo(9,y,12,y,ORO)
			for i: int in 4: trazo(9+i,8,7+i,13,ACERO)
			trazo(4,11,14,8,LUZ)
			trazo(8,13,3,17,ORO)
			trazo(9,13,14,17,ORO)
		"frasco":
			for y: int in range(4,18):
				var w: int = 2 if y<9 else mini(6,20-y)
				trazo(10-w,y,10+w,y,ACERO if y<11 else c)
			trazo(7,4,13,4,BRONCE)
			trazo(6,11,6,14,LUZ)
	marca(detalle,c)
	var copia: Image = lienzo.duplicate()
	for y: int in 20:
		for x: int in 20:
			if copia.get_pixel(x,y).a==0: continue
			for d: Vector2i in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
				var p: Vector2i = Vector2i(x,y)+d
				if Rect2i(0,0,20,20).has_point(p) and copia.get_pixelv(p).a==0: punto(p.x,p.y,TINTA)
	return ImageTexture.create_from_image(lienzo)

func marca(tipo: String,c: Color) -> void:
	match tipo:
		"fuego","gota","toxina":
			for x: int in range(-3,4): trazo(4+x,1+absi(x)*2,4+x,9-absi(x),c)
			trazo(3,6,3,7,LUZ)
			if tipo=="fuego": trazo(7,3,6,8,ORO)
			if tipo=="toxina": trazo(14,15,17,15,c)
		"viento","impulso","triple","humo":
			for i: int in 3:
				var x: int = 1+i
				var y: int = 4+i*3
				trazo(x,y,x+5,y-3 if tipo=="triple" else y,c)
			if tipo=="impulso":
				trazo(7,4,10,7,c)
				trazo(7,10,10,7,c)
			if tipo=="humo": trazo(2,15,9,15,c)
		"grieta","rayo","choque":
			trazo(7,1,2,7,c)
			trazo(2,7,7,6,c)
			trazo(7,6,3,12,c)
			if tipo=="choque": trazo(13,16,18,12,c)
		"estrella","sol","mira","ojo":
			if tipo=="ojo":
				trazo(1,5,4,2,c)
				trazo(4,2,8,5,c)
				trazo(8,5,4,8,c)
				trazo(4,8,1,5,c)
				punto(4,5,LUZ)
				return
			trazo(4,1,4,9,c)
			trazo(1,5,8,5,c)
			if tipo=="sol" or tipo=="mira":
				for i: int in [-1,1]: trazo(4+i*3,3,4+i*3,7,c)
			if tipo=="sol": trazo(2,3,6,7,c)
			punto(4,5,LUZ)
		"vuelta","luna","sombra":
			trazo(6,1,2,5,c)
			trazo(2,5,2,8,c)
			trazo(2,8,6,11,c)
			if tipo=="vuelta": trazo(6,1,6,5,c)
			if tipo=="sombra": trazo(5,2,4,9,c)
		"ola","cadena":
			for i: int in 2:
				trazo(1,13+i*3,6,16+i*3,c)
				trazo(6,16+i*3,13,12+i*3,c)
				trazo(13,12+i*3,18,15+i*3,c)
		"muro","roca","fuerza","doble","cierre":
			for x: int in [2,5,8]: trazo(x,2,x,7,c)
			trazo(2,6,8,6,c)
			if tipo=="fuerza": trazo(5,6,5,10,c)
			if tipo=="roca": trazo(1,8,9,8,c)
			if tipo=="doble": trazo(15,11,15,17,c)
			if tipo=="cierre": trazo(17,5,17,15,c)
