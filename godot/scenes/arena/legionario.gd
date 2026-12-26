extends Node2D

const P = preload("res://scenes/arena/pixel.gd")
const ESTADOS: Array = ["idle","run","attack_light","attack_heavy","block/hurt","death"]
static var cache: Dictionary = {}
var cuerpo: Sprite2D
var arma: Sprite2D
var escudo: Sprite2D
var tipo: String
var rival: bool

func capa(nombre: String) -> Sprite2D:
	var s: Sprite2D = Sprite2D.new()
	s.name = nombre
	s.centered = false
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(s)
	return s

func preparar(clase: String, azul: bool) -> void:
	tipo = clase
	rival = azul
	cuerpo = capa("Cuerpo")
	arma = capa("Arma")
	escudo = capa("Escudo")

static func casco(p: P, t: String, x: int, y: int) -> void:
	match t:
		"Retiarius":
			p.sello(x,y+2,[
				"..#######...",".#cccbc###..","##cbccbbbc#.","#c#rrrrRRRr#",
				"#c#bbphhhh#.","##cbp#hh###.","..#bhppphph#","..#cbppphh#.",
				"...#ccbbb#..","....##cc##.."])
		"Secutor":
			p.sello(x,y+1,[
				"....###.....","..##aly##...",".#daallll#..","#ddaaalllw#.",
				"#ddaaoooyyo#","#dda#dlad##.","#ddaa#laad#.","#cdaaa#lad#.",
				".#dadaa#ld#.","..#dddaaad#.","...###ddd#..","......###..."])
		"Hoplomachus":
			p.sello(x-1,y-3,[
				"....#######..","..##rRRRRRr#.",".#vrRRrrrv#..","#vrrrv###....",
				"#vrv##o###...",".##cbooyyy#..","..#booyyywy#.","..#booooyyy#.",
				".#cooyyyyyyy#","..#bo####oy#.","..#boohp#o##.","..#boo#p#o#..",
				"..#cbo###o#..","...#co#.#b#..","....##...#..."])
		"Thraex":
			p.sello(x-1,y-3,[
				"..######.....",".#rRRRrr###..","#vrr##oyyyo#.","#vr#.#o##yo#.",
				".##.#boo##o#.","...#boyyy#...", "..#booyyyw#..","..#cooooyyy#.",
				".#oyyyyyyyyy#","..#dd####da#.","..#daaph#da#.","..#dada#ada#.",
				"..#cdaadad#..","...#cddad#...","....#####...."])
		_:
			p.sello(x-3,y-3,[
				"..#########....",".#rRRRRRRRrr#..","#vrRrrrroov#...","#vrvv##oyo#....",
				".##..#boyo##...","....#boyyyyy#..","...#bbooyyyyo#.","...#cbooooyyo#.",
				".##oyyyyyyyyyy#","..#cbbo######..","..#cbooa#hh#...", "..#cboyda#a#...",
				"..#cbooadad#...","...#cbodada#...","....##cddd#....","......####....."])

static func miembro(p: P,a: Vector2i,b: Vector2i,claro: bool) -> void:
	p.trazo(a,b,6,"#")
	p.trazo(a,b,4,"p" if claro else "b")
	p.trazo(a+Vector2i(1,0),b,2,"h" if claro else "p")

static func pintar(t: String, azul: bool, estado: String, fase: int) -> Array:
	var p: P = P.new(48,48,azul)
	var paso: int = [0,4,1,-4][fase] if estado == "run" else 0
	var guardia: bool = estado == "block/hurt"
	var golpe: bool = estado.begins_with("attack")
	var fuerte: bool = estado == "attack_heavy"
	var estirada: int = [-2,0,5,2][fase] if golpe else 0
	var x: int = 24+estirada+(-3 if guardia and fase == 2 else 0)
	var y: int = 18+(2 if guardia else 0)+(1 if fase == 1 else 0)
	if fuerte and fase < 2: y += 2
	if estado == "death":
		x -= fase*2
		y += [0,4,9,11][fase]
	for lado: int in [1,-1]:
		var pie: Vector2i = Vector2i(24+lado*(7+paso),43)
		var rodilla: Vector2i = Vector2i(pie.x+2-lado,35)
		if estado == "run" and fase%2 == 0 and lado == (1 if fase == 0 else -1):
			pie += Vector2i(-5,-5)
			rodilla += Vector2i(3,-3)
		miembro(p,Vector2i(x+lado*3,y+10),rodilla,lado < 0)
		p.trazo(rodilla,pie,6,"#")
		p.trazo(rodilla,pie,4,"c")
		p.trazo(rodilla,pie,2,"o" if lado == -1 else "b")
		p.sello(pie.x-3,pie.y-2,["#oooo#..","#cbcb##.","#ccbbbc#","########"])
	miembro(p,Vector2i(x+5,y+1),Vector2i(x+8,y+6),false)
	var mano: Vector2i = Vector2i(x+11,y+3)
	if golpe:
		mano += Vector2i([ -3,0,3,1 ][fase],[-4,-6,-3,0][fase])
		if fuerte and fase < 2: mano += Vector2i(-5,-6)
	if guardia: mano += Vector2i(-4,-4)
	miembro(p,Vector2i(x+8,y+6),mano,false)
	p.sello(x-8,y-3,[
		".....######.....","..###bpbbph###..",".#yobphpbhhhph#.","#oobphhhphhhph#.",
		"#bboppppbpppbb#.","#cbyobbb#bbppb#.",".#bbooophhppb#..","..#bboobhpppb#..",
		"..#cbboo#bpbb#..","..#cbbboohpb#...","..#oooyyyooy#...","..#ccbbyycbc#...",
		".#vrRrrooRrrv#..",".#vrRrvrRvrRv#..","#vrrRrvrRvrRrv#.","#vooovoyyvooov#.",
		".###v#vvv#v###..","....#.###.#....."])
	if t in ["Secutor","Hoplomachus"]:
		for j: int in 3:
			p.sello(x-5,y+j*3,["#daaaaalllw#","#dddaaaaaad#","###########."])
	miembro(p,Vector2i(x-6,y),Vector2i(x-7,y+6),true)
	miembro(p,Vector2i(x-7,y+6),Vector2i(x-1,y+7),true)
	casco(p,t,x-5,y-14)
	return [p.img,mano,Vector2i(x-5,y+5)]

static func defensa(t: String, azul: bool) -> Image:
	var p: P = P.new(20,24,azul)
	p.contorno = Color("241710")
	if t == "Retiarius":
		p.sello(2,0,["##.......","#l#......","#la#.....","#laa##...","#laallo#.","#daaalay#","#ddaaooy#",".#oooyy#.","..#adda#.","..#llla#.","..#adda#.","..#llla#.","...####.."])
		return p.img
	var largo: bool = t in ["Murmillo","Secutor"]
	for j: int in range(-10,11):
		var ancho: int = 7-maxi(0,absi(j)-8) if largo else int(sqrt(100-j*j)*0.83)
		for i: int in range(-ancho,ancho+1):
			var borde: int = mini(ancho-absi(i),10-absi(j))
			var k: String = "v" if i < -3 else "r"
			if absi(i) == absi(j)/2 or i == 0: k = "o"
			if borde == 1: k = "y" if i > 0 else "o"
			if borde == 0: k = "#"
			p.rect(10+i,12+j,1,1,k)
	p.sello(7,9,["..###..",".#ywy#.","#oyyyo#","#ooyob#","#booob#",".#bbb#.","..###.."])
	return p.img

static func cuadro(t: String, azul: bool, estado: String, fase: int) -> Array:
	var clave: String = "%s/%s/%s/%d" % [t,azul,estado,fase]
	if not cache.has(clave):
		var datos: Array = pintar(t,azul,estado,fase)
		datos.append(datos[0])
		datos[0] = ImageTexture.create_from_image(datos[0])
		cache[clave] = datos
	return cache[clave]

static func retrato(t: String, escala: int = 3) -> TextureRect:
	var busto: TextureRect = TextureRect.new()
	var region: AtlasTexture = AtlasTexture.new()
	region.atlas = cuadro(t,false,"idle",0)[0]
	region.region = Rect2(8,0,32,32)
	busto.texture = region
	busto.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	busto.custom_minimum_size = Vector2.ONE*32*escala
	busto.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	busto.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	busto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return busto

func posar(estado: String, fase: int, k: String, alcance: float, frente: Vector2) -> void:
	var datos: Array = cuadro(tipo,rival,estado,fase)
	var clave_cuerpo: String = "fino/%s/%s/%s/%d" % [tipo,rival,estado,fase]
	if not cache.has(clave_cuerpo):
		var fino: Image = Image.create(48,48,false,Image.FORMAT_RGBA8)
		var original: Image = datos[3]
		# Estrechar el torso y las piernas sin variar el ancla de pies.
		for y: int in 48:
			for x: int in range(4,44):
				var c: Color = original.get_pixel(floori((x-4)*1.2),y)
				if c.to_rgba32() == P.tinta["#"].to_rgba32(): c = Color("241710")
				fino.set_pixel(x,y,c)
		cache[clave_cuerpo] = ImageTexture.create_from_image(fino)
	cuerpo.texture = cache[clave_cuerpo]
	cuerpo.position = Vector2(-24,-46)
	var lado: int = -1 if frente.x < 0 else 1
	scale = Vector2(2*lado,2)
	var caida: float = fase/3.0 if estado == "death" else 0.0
	rotation = -lado*caida*PI/2
	var mano: Vector2 = Vector2(datos[1])+cuerpo.position
	mano.x = roundf(mano.x/1.2)
	var extension: bool = estado.begins_with("attack") and fase == 2
	var punta: Vector2 = Vector2(absf(frente.x),frente.y)*alcance/4+Vector2(0,-23)
	var largo: int = maxi(9,roundi(mano.distance_to(punta))-3) if extension else maxi(10,roundi(alcance/4)-12)
	var clave: String = k+str(largo)
	if not cache.has(clave):
		cache[clave] = ImageTexture.create_from_image(arma_pixel(k,largo))
	arma.texture = cache[clave]
	arma.position = mano
	arma.offset = Vector2(-3,-7)
	arma.rotation = (punta-mano).angle() if extension else (-0.63 if largo > 28 else -1.04)
	if estado.begins_with("attack") and fase < 2:
		arma.rotation = -1.95 if estado == "attack_heavy" else -1.32
	if estado == "death": arma.rotation = 1.3*caida
	if not escudo.texture:
		var id: String = tipo+str(rival)
		if not cache.has(id): cache[id] = ImageTexture.create_from_image(defensa(tipo,rival))
		escudo.texture = cache[id]
		escudo.scale = Vector2(0.82,0.86)
	escudo.position = Vector2(datos[2])+cuerpo.position-Vector2(8,10)
	if estado == "block/hurt" and fase != 2:
		escudo.position += Vector2(13,-4)
	elif estado == "run":
		escudo.position.x += [0,2,0,-2][fase]

static func arma_pixel(k: String, largo: int) -> Image:
	var p: P = P.new(largo+8,15)
	p.contorno = Color("241710")
	p.rect(0,6,largo+6,3,"#")
	p.rect(1,7,largo+4,1,"b")
	if k in ["tridente","lanza"]:
		p.rect(largo-4,6,10,3,"d")
		p.rect(largo-3,7,10,1,"w")
		p.rect(largo-5,6,2,3,"o")
		if k == "tridente":
			for i: int in [-1,1]:
				p.trazo(Vector2i(largo-4,7),Vector2i(largo-1,7+4*i),2,"a")
				p.rect(largo-1,6+4*i,6,2,"d")
				p.rect(largo-1,6+4*i,6,1,"l")
		else:
			p.sello(largo-3,5,["..aa......",".allll....","lwwwwwwwla",".daaaa....","..dd......"])
	elif k in ["martillo","hacha","hacha_grande"]:
		if k == "martillo":
			p.rect(largo-1,1,7,13,"#")
			p.rect(largo,2,5,11,"a")
			p.rect(largo+3,2,2,11,"l")
		else:
			p.sello(largo-3,1,[".#......##",".da###aal#","..daaaall#","...daaalw#","....daalw#","...#oaall#","..##oaald#","...#daaad#","..dal#...#",".da#......","##........"])
	else:
		p.rect(6,5,largo-2,5,"d")
		p.rect(6,6,largo,3,"a")
		p.rect(6,6,largo-1,1,"w")
		p.rect(6,7,largo+1,1,"l")
		p.rect(5,3,2,9,"o")
		p.rect(6,4,1,7,"y")
	p.sello(1,5,[".###.","#phh#","#ppp#","#bbb#",".###."])
	return p.img

