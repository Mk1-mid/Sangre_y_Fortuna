extends RefCounted

const P = preload("res://scenes/arena/pixel.gd")
const MARGEN: int = 112
var tam: Vector2i
var fondo: Texture2D
var publico: Array[Texture2D] = []
var entusiasmo: float = 0.0
var duracion: float = 0.0

func celebrar(segundos: float) -> void:
	if segundos>=entusiasmo:
		duracion=segundos
		entusiasmo=segundos
var centro: Vector2i
var radio: Vector2i
var rng: RandomNumberGenerator = RandomNumberGenerator.new()

# Dos unidades de pantalla por texel. El graderío se extiende fuera del encuadre.
func construir(dim: Vector2) -> void:
	tam = Vector2i((dim/2).ceil())+Vector2i.ONE*MARGEN*2
	centro = tam/2
	radio = Vector2i(dim*Vector2(0.451,0.337)/2)
	rng.seed = 753
	var p: P = P.new(tam.x,tam.y)
	p.img.fill(Color("412e2a"))
	for hilera: int in range(15,-1,-1):
		var extra: Vector2i = Vector2i(26+hilera*20,24+hilera*13)
		for y: int in tam.y:
			var dx: int = ancho(y,radio+extra)
			if dx <= 0: continue
			p.rect(centro.x-dx,y,dx*2,1,"b" if hilera%2 else "c")
			if dx > 2: p.rect(centro.x-dx+2,y,dx*2-4,1,"c" if hilera%2 else "#")
	for y: int in range(centro.y-radio.y-36,centro.y+radio.y+26):
		var dy: int = y-centro.y
		var ext: int = ancho(y+6,radio+Vector2i(25,26))
		var interior: int = ancho(y,radio)
		if ext <= 0: continue
		p.rect(centro.x-ext,y,ext*2,1,"#")
		for x: int in range(-ext+2,ext-1):
			if absi(x) <= interior and interior > 0: continue
			var a: float = atan2(float(dy)/radio.y,float(x)/radio.x)
			var z: float = Vector2(float(x)/radio.x,float(dy)/radio.y).length()-1
			var banda: int = int(z*radio.y)
			var tono: Color = Color("a67b54") if dy <= 0 else Color("714436")
			if banda < 2: tono = Color("54312b")
			elif banda < 4: tono = Color("e8be7c")
			elif banda in [8,13,18,22]: tono = Color("72513d")
			elif posmod(int(a*89)+banda/5*7,16) == 0: tono = tono.darkened(0.24)
			if banda > 18 and dy < 0: tono = Color("67322b")
			p.img.set_pixel(centro.x+x,y,tono)
		if interior <= 0: continue
		# Luz central y sombra del muro por profundidad.
		var base: Color = Color("f6d79d").lerp(Color("c28b58"),pow(absf(float(dy)/radio.y),1.8)*0.55)
		p.img.fill_rect(Rect2i(centro.x-interior,y,interior*2,1),base)
		for lado: int in [-1,1]:
			var sombra: int = mini(interior,14+maxi(0,-dy/3)+(18 if lado < 0 else 0))
			for i: int in range(mini(interior,sombra+45)):
				var factor: float = 0.07*(1.0-float(i)/(sombra+45))
				if i < sombra: factor += 0.16
				p.img.set_pixel(centro.x+lado*(interior-i-1),y,base.darkened(factor))
		if dy < -radio.y+20:
			p.img.fill_rect(Rect2i(centro.x-interior,y,interior*2,1),base.darkened(0.21))
		# Luz desde la izquierda alta. Solo se hornea al construir el suelo.
		for x: int in range(-interior,interior,4):
			var uv: Vector2=Vector2(float(x)/radio.x,float(dy)/radio.y)
			var luz: float=(uv+Vector2(0.23,0.18)).length_squared()
			var suelo: Color=p.img.get_pixel(centro.x+x,y)
			var iluminado: Color=suelo.lerp(Color("ffedbc"),maxf(0,0.32-luz*0.52))
			iluminado=iluminado.lerp(Color("6b4037"),smoothstep(0.24,1.45,luz)*0.32)
			p.img.fill_rect(Rect2i(centro.x+x,y,mini(4,interior-x),1),iluminado)
	for j: int in range(2):
		for x: int in range(-radio.x,radio.x):
			var y: int = 29+j*9+int(0.00085*x*x+0.13*x)
			if absi(x) >= ancho(centro.y+y,radio)-8 or rng.randf() < 0.18: continue
			var pt: Vector2i = centro+Vector2i(x,y)
			var tono: Color = p.img.get_pixelv(pt)
			p.img.set_pixelv(pt,tono.darkened(0.11))
			p.img.set_pixelv(pt+Vector2i.DOWN,tono.lightened(0.12))
	for i: int in radio.x*radio.y/7:
		var y: int = centro.y+rng.randi_range(-radio.y+1,radio.y-1)
		var dx: int = ancho(y,radio)-4
		var x: int = centro.x+rng.randi_range(-dx,dx)
		var c: Color = p.img.get_pixel(x,y)
		p.img.fill_rect(Rect2i(x,y,rng.randi_range(1,3),1),c.darkened(rng.randf_range(-0.09,0.12)))
	for n: int in 32:
		var a: float = TAU*n/32
		var pt: Vector2i = centro+Vector2i(cos(a)*(radio.x+13),sin(a)*(radio.y+15)-6)
		var x: int = pt.x
		var y: int = pt.y
		if n%16 == 8: continue
		if n%4 == 0:
			p.rect(x-10,y-14,20,28,"c")
			p.rect(x-8,y-12,16,24,"#")
			for bar: int in 5: p.rect(x-6+bar*3,y-12,1,23,"a")
			p.rect(x-9,y-2,18,2,"d")
		else:
			p.rect(x-4,y-9,9,18,"v")
			p.rect(x-3,y-8,7,15,"r")
			p.rect(x-5,y-10,11,2,"o")
			p.sello(x-3,y-5,["...y...","..oyo..",".oo.oo.","oo...oo",".oo.oo.","..oyo..","...y...",".......",".ooooo."])
	tribuna(p)
	fondo = ImageTexture.create_from_image(p.img)
	publico.clear()
	for fase: int in 3: publico.append(gradas(fase))

func ancho(y: int, r: Vector2i) -> int:
	var dy: float = float(y-centro.y)/r.y
	return roundi(r.x*sqrt(maxf(0,1-dy*dy)))

func tribuna(p: P) -> void:
	var x: int = centro.x
	var y: int = centro.y-radio.y
	p.rect(x-43,y-39,86,38,"v")
	p.rect(x-36,y-35,72,29,"#")
	for dx: int in [-40,-26,26,40]:
		p.rect(x+dx-3,y-35,7,32,"b")
		p.rect(x+dx-2,y-34,4,30,"s")
		p.rect(x+dx-2,y-34,1,30,"w")
		for dy: int in [-35,-6]:
			p.rect(x+dx-5,y+dy,11,4,"o")
			p.rect(x+dx-5,y+dy,11,1,"y")
	for j: int in range(13):
		p.rect(x-47+j*3,y-39-j,95-j*6,1,"r" if j%3 else "v")
	p.rect(x-48,y-39,97,2,"o")
	p.rect(x-22,y-34,45,29,"r")
	for dx: int in [-20,-15,15,20]: p.rect(x+dx,y-34,2,29,"v")
	for j: int in range(-7,8):
		var w: int = 8-absi(j)
		p.rect(x-w,y-20+j,2*w,1,"o")
		if w > 2: p.rect(x-w+2,y-20+j,2*w-4,1,"v")
	for j: int in 4:
		p.rect(x-46-j,y-5+j*2,92+j*2,2,"s" if j%2 else "b")

func gradas(fase: int) -> Texture2D:
	var p: P = P.new(tam.x,tam.y)
	rng.seed = 108
	var ropas: Array = ["t","u","v","r","s","a","d","c","b","s","l"]
	for y: int in range(10,tam.y-5,10):
		for x: int in range(6,tam.x-7,7):
			var lugar: Vector2 = Vector2(x-centro.x,y-centro.y+5)/Vector2(radio+Vector2i(26,28))
			if lugar.length_squared() < 1.0: continue
			if absi(x-centro.x) < 49 and y < centro.y and y > centro.y-radio.y-58: continue
			# Pasillos radiales entre los sectores del anfiteatro.
			if absf(sin(lugar.angle()*8.0)) < 0.12: continue
			if absi(x-centro.x) < 8 or absi(y-centro.y) < 7: continue
			if rng.randf() < 0.07: continue
			var px: int = x+rng.randi_range(-1,1)
			var animado: bool = fase == rng.randi_range(1,2)
			var py: int = y-rng.randi_range(0,2)-(2 if animado else 0)
			var piel: String = ["s","b","p"][rng.randi_range(0,2)]
			var ropa: String = ropas[rng.randi_range(0,ropas.size()-1)]
			p.rect(px-3,py-4,6,8,"#")
			p.rect(px-2,py-4,4,7,ropa)
			p.rect(px,py-3,1,5,"c")
			p.rect(px-2,py-8,4,5,"#")
			p.rect(px-1,py-7,3,3,piel)
			if y > centro.y: p.rect(px-2,py-7,4,2,"c")
			p.rect(px-2,py-8,4,1,ropa if px%5 == 0 else "#")
			for lado: int in [-1,1]:
				p.rect(px+lado*3,py-7 if animado else py-3,1,5,piel)
				if animado: p.rect(px+lado*4,py-8,1,2,piel)
	return ImageTexture.create_from_image(p.img)

func dibujar(lienzo: CanvasItem, dim: Vector2, _reloj: float) -> void:
	if not fondo or tam != Vector2i((dim/2).ceil())+Vector2i.ONE*MARGEN*2:
		construir(dim)
	var rect: Rect2 = Rect2(-Vector2.ONE*MARGEN*2,Vector2(tam)*2)
	lienzo.draw_texture_rect(fondo,rect,false)
	var tono: Color=Color(0.71,0.66,0.65,0.53)
	if entusiasmo<=0:
		lienzo.draw_texture_rect(publico[0],rect,false,tono)
		return
	# Desfase de las secciones de la grada, con costuras en píxeles enteros.
	for i: int in 16:
		var x: int=tam.x*i/16
		var ancho_sector: int=tam.x*(i+1)/16-x
		var edad: float=duracion-entusiasmo-absf(i-7.5)*0.04
		var fase: int=1+int(edad*7)%2 if edad>=0 and entusiasmo>0.03*i else 0
		var fuente: Rect2=Rect2(x,0,ancho_sector,tam.y)
		var destino: Rect2=Rect2(rect.position+fuente.position*2,fuente.size*2)
		lienzo.draw_texture_rect_region(publico[fase],destino,fuente,tono if fase==0 else Color(0.82,0.73,0.66,0.69))


