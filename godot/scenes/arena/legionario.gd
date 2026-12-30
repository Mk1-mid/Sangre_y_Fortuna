extends Node2D

const Rasgos=preload("res://scenes/arena/fisonomia.gd")
static var cuerpos: Dictionary={}
const P = preload("res://scenes/arena/pixel.gd")
const ESTADOS: Array = ["idle","run","attack_light","attack_heavy","block/hurt","death"]
static var cache: Dictionary = {}
const Equipo = preload("res://scripts/core/equipamiento.gd")
var atuendo: Dictionary = {}
var cuerpo: Sprite2D
var marcas: Dictionary = {}
const Marca = preload("res://scenes/ui/marca_pixel.gd")
var peto: Sprite2D
var yelmo: Sprite2D
var izquierda: Sprite2D
var gesto_izq: float = 0
const Fisico = preload("res://scripts/core/dano_fisico.gd")
var protecciones: Dictionary = {}
var brillos: Array[Sprite2D] = []

static func guarnicion(material_pieza: String) -> Texture2D:
	var llave: String = "guarnicion/"+material_pieza
	if not cache.has(llave):
		var patrones: Dictionary = {
			"Textil":[".ssssss.",".wwssww.",".ssssss.",".sswwss."],
			"Cuero":["#cccccc#","#boobbb#","#cbcbcc#","#bboobb#","#cccccc#"],
			"Malla":["#oooooo#","#aladad#","#dadala#","#aladad#","#oooooo#"],
			"Laminada":["#oooooo#","#llalla#","#aadaad#","#llalla#","#aadaad#","#oooooo#"],
			"Rígida":[".######.","#oywwyo#","#olllao#","#oaaaao#","#oddddo#",".######."]
		}
		var filas: Array = patrones[material_pieza]
		var p: P = P.new(8,filas.size())
		p.sello(0,0,filas)
		cache[llave] = ImageTexture.create_from_image(grabar(p.img,material_pieza))
	return cache[llave]

func vestir(anclas: Dictionary) -> void:
	for lado: String in anclas:
		var material_pieza: String = Fisico.PIEZAS.get(atuendo.get(lado,""),"")
		if material_pieza=="":
			if protecciones.has(lado): protecciones[lado].hide()
			continue
		var s: Sprite2D = protecciones[lado]
		var segmento: Vector4i = anclas[lado]
		var inicio: Vector2 = Vector2((segmento.x-24)/1.2,segmento.y-46)
		var fin: Vector2 = Vector2((segmento.z-24)/1.2,segmento.w-46)
		s.show()
		s.texture = guarnicion(material_pieza)
		s.position = inicio.lerp(fin,0.45).round()
		s.rotation = (fin-inicio).angle()
		s.scale = Vector2(maxf(0.5,inicio.distance_to(fin)/8.0),1)*0.5

func brillo(s: Sprite2D, id: String) -> void:
	var luz: Sprite2D = s.get_node("Destello")
	luz.visible = Equipo.R.EFECTOS.has(id)
	if luz.visible:
		luz.scale = Vector2(2,2)
		luz.position = Vector2(s.texture.get_width()-18,-2)

func _process(_delta: float) -> void:
	for luz: Sprite2D in brillos:
		if luz.visible: luz.modulate.a = 0.58+0.38*sin(Time.get_ticks_msec()*0.004)

static func material(id: String) -> Color:
	return Color({"14":"c3a582","15":"b06c42","16":"a0b1bf","17":"ce8742","18":"899aaa",
		"20":"d34b39","21":"7394b8","22":"ebb342","23":"606b88","24":"db96e4",
		"25":"ffe277","26":"82dfcc"}.get(id,"ebbe66"))

# Un punto del patrón ocupa dos píxeles de dibujo. Los filetes, pliegues
# y remaches ocupan uno. Solo se construye al estrenar la pieza o la pose.
static func grabar(img: Image, ranura: String) -> Image:
	var detalle: Image = Image.create(img.get_width()*2,img.get_height()*2,false,Image.FORMAT_RGBA8)
	for y: int in img.get_height():
		for x: int in img.get_width():
			var c: Color = img.get_pixel(x,y)
			if c.a==0: continue
			var u: int = 2*x
			var v: int = 2*y
			detalle.fill_rect(Rect2i(u,v,2,2),c)
			if c.v<0.27: continue
			var arriba: Color = img.get_pixel(x,y-1) if y>0 else Color.TRANSPARENT
			if arriba.v<c.v-0.12:
				detalle.fill_rect(Rect2i(u,v,2,1),c.lightened(0.22))
			if y+1<img.get_height() and img.get_pixel(x,y+1).v<c.v-0.15:
				detalle.fill_rect(Rect2i(u,v+1,2,1),c.darkened(0.18))
			if ranura=="casco" and c.r>0.6 and c.r>c.g*1.8:
				detalle.set_pixel(u+1,v,c.lightened(0.18))
			if ranura=="casco" and y>=8 and c.b>c.r and (x+y)%2==0:
				detalle.set_pixel(u,v+1,Color("36252a"))
			if ranura=="armor" and y in [3,6,9] and x in [2,4,11,13]:
				detalle.set_pixel(u,v,Color("ffdf86"))
				detalle.set_pixel(u,v+1,Color("744023"))
			if ranura=="cuerpo" and c.to_rgba32()==P.tinta.o.to_rgba32():
				detalle.set_pixel(u,v,Color("ffe3a1"))
			if ranura=="weapon" and y==7 and x>7 and c.b>c.r:
				detalle.set_pixel(u,v,Color("e3edf0") if x%5 else Color("9baab8"))
			if ranura in ["Rígida","Cuero","Laminada"] and x in [1,6] and y in [1,3]:
				detalle.set_pixel(u+1,v,Color("ffe797"))
	if ranura=="armor":
		# Broche de bronce y costura del cinturón.
		for x: int in range(7,25,3): detalle.set_pixel(x,19,Color("e9b563"))
		detalle.fill_rect(Rect2i(14,6,4,4),Color("815429"))
		detalle.fill_rect(Rect2i(15,6,2,3),Color("ffcf69"))
		detalle.fill_rect(Rect2i(14,7,4,1),Color("ffe0a0"))
	return detalle

static func pieza(id: String) -> Texture2D:
	var llave: String = "pieza/"+id
	if cache.has(llave): return cache[llave]
	var p: P = P.new(16,15)
	var ranura: String = Equipo.ranura(id)
	var img: Image = p.img
	match ranura:
		"weapon":
			var k: String = Equipo.DATOS[id].arquetipo
			var largo: int = {"daga":14,"espada_corta":22,"hacha":20,"maza":19,"martillo":23,"sica":17,"falx":28}.get(k,29)
			img = arma_pixel(k,largo,id)
		"escudo":
			img = defensa("Thraex" if id in ["36","95","97","99"] else "Murmillo",id in ["37","98","100"])
			if id in ["36","38","95","96","97","98","99","100"]:
				for y: int in img.get_height():
					for x: int in img.get_width():
						var color: Color = img.get_pixel(x,y)
						if color.to_rgba32()==P.tinta.r.to_rgba32():
							img.set_pixel(x,y,Color({"36":"915432","38":"63356d","95":"8c482b","96":"753322","97":"325f51","99":"58629b"}.get(id,"63356d")))
			if id in ["36","95","97","99"]:
				# Las parmas se leen más pequeñas que un scutum aun en el mismo recuadro.
				img.resize(16,18,Image.INTERPOLATE_NEAREST)
				var centrada: Image=Image.create(20,24,false,img.get_format())
				centrada.blit_rect(img,Rect2i(0,0,16,18),Vector2i(2,3))
				img=centrada
			if id in ["98","99","100"]:
				for lado: int in [-1,1]:
					for j: int in 4:
						img.set_pixel(10+lado*(3+j),8-j,Color("ffdf8a"))
						img.set_pixel(10+lado*(3+j),15+j,Color("ddaa54"))
				if id=="100": img.fill_rect(Rect2i(9,11,3,3),Color("bc342b"))
		"casco":
			var forma: String = {"33":"Secutor","34":"Hoplomachus","35":"Murmillo"}.get(id,"Thraex")
			casco(p,forma,3 if id=="35" else 1,2 if id=="33" else 3)
		"brazo","pierna":
			p.sello(3,0,[".########.","#llaaaaad#","#oooooooo#",".#laaaad#.",".#laaaad#.",".#laaaad#.",".#laaaad#.",".#cccccc#.",".#laaaad#.",".#laaaad#.",".#oooooo#.","..######.."])
			if ranura=="pierna": p.rect(5,11,9,3,"d")
			if Equipo.DATOS[id].peso<0.6: p.rect(5,3,6,4,"b")
		"armor":
			p.sello(0,0,[".###........###.","#lla########all#","#laaalllllaaaad#",".#laaaaaaaaadd#.",".#aaalallaaadd#.","..#dddaaaaddd#..","..#llaaaaaadd#..","..#dddaaaaddd#..","..#laaaaaaadd#..","..#cccooocccc#..","..#ccoyyyoccc#..","...##########..."])
			for y: int in img.get_height():
				for x: int in img.get_width():
					var c: Color = img.get_pixel(x,y)
					if id=="14" and c.to_rgba32()==P.tinta.l.to_rgba32():
						img.set_pixel(x,y,Color("a88461"))
					elif c.to_rgba32()==P.tinta.a.to_rgba32(): img.set_pixel(x,y,material(id))
					elif c.to_rgba32()==P.tinta.l.to_rgba32(): img.set_pixel(x,y,material(id).lightened(0.45))
		_:
			p.sello(2,0,["...#bbb#....","...#lll#....","....#l#.....","...#lll#....","..#lwwla#...","..#lRRra#...","..#lRrrv#...","..#vrrrv#...","...#####...."])
	if ranura in ["armor","casco","weapon","escudo"]: img = grabar(img,ranura)
	if ranura=="armor": Rasgos.metal(img,Fisico.PIEZAS.get(id,""))
	cache[llave] = ImageTexture.create_from_image(img)
	return cache[llave]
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
	for zona: String in ["cabeza","torso","brazo_der","brazo_izq","pierna_der","pierna_izq"]:
		var marca: Sprite2D = capa("Marca_"+zona)
		marca.centered=true
		marca.scale=Vector2.ONE*0.5
		marca.hide()
		marcas[zona]=marca
	peto = capa("Peto")
	yelmo = capa("Casco")
	for lado: String in Equipo.M.Gladiador.EXTREMIDADES:
		var s: Sprite2D = capa(lado)
		s.centered = true
		s.hide()
		protecciones[lado] = s
	arma = capa("Arma")
	escudo = capa("Escudo")
	izquierda = capa("Izquierda")
	if not cache.has("destello"):
		var p: P = P.new(7,7)
		p.sello(0,0,["...o...","...y...","..ywy..","oywwwyo","..ywy..","...y...","...o..."])
		cache.destello = ImageTexture.create_from_image(p.img)
	for hoja: Sprite2D in [arma,izquierda]:
		var luz: Sprite2D = Sprite2D.new()
		luz.name = "Destello"
		luz.texture = cache.destello
		luz.hide()
		hoja.add_child(luz)
		brillos.append(luz)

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
	if estado == "sentado": y += 6
	if estado == "death":
		x -= fase*2
		y += [0,4,9,11][fase]
	var personal: bool=t.begins_with("civil/")
	var clase: String=t.trim_prefix("civil/")
	var apertura: int={"Murmillo":2,"Retiarius":-1,"Secutor":1,"Thraex":0,"Hoplomachus":2}.get(clase,0) if personal else 0
	if personal and estado in ["idle","run"]:
		x+=1 if clase in ["Secutor","Thraex"] else 0
		y+=1 if clase in ["Murmillo","Thraex"] else 0
	var anclas: Dictionary = {}
	for lado: int in [1,-1]:
		var pie: Vector2i = Vector2i(24+lado*(7+paso+apertura),43)
		var rodilla: Vector2i = Vector2i(pie.x+2-lado,35)
		if estado == "sentado":
			pie.x = x+8+lado*4
			rodilla = Vector2i(pie.x+1,34)
		if estado == "reposo":
			pie.x=x+lado*2
			rodilla.x=x+lado*3
		if estado == "run" and fase%2 == 0 and lado == (1 if fase == 0 else -1):
			pie += Vector2i(-5,-5)
			rodilla += Vector2i(3,-3)
		anclas["pierna_der" if lado==1 else "pierna_izq"] = Vector4i(rodilla.x,rodilla.y,pie.x,pie.y)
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
	if personal and estado=="idle":
		mano.y+={"Retiarius":-2,"Murmillo":1,"Hoplomachus":-1}.get(clase,0)
		mano.x+=[0,1,0,-1][fase]
	if estado=="reposo": mano=Vector2i(x+3,y+8)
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
	if not personal: casco(p,t,x-5,y-14)
	anclas.brazo_der = Vector4i(x+8,y+6,mano.x,mano.y)
	anclas.brazo_izq = Vector4i(x-7,y+6,x-1,y+7)
	return [p.img,mano,Vector2i(x-5,y+5),anclas]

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
		datos.insert(3,datos[0])
		datos[0] = ImageTexture.create_from_image(datos[0])
		cache[clave] = datos
	return cache[clave]

static func efigie(uid: String,huellas: Array,escala: int) -> TextureRect:
	var b: TextureRect=TextureRect.new()
	b.texture=ImageTexture.create_from_image(Rasgos.busto(uid,huellas))
	b.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	b.custom_minimum_size=Vector2.ONE*32*escala
	b.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	b.size_flags_horizontal=Control.SIZE_SHRINK_CENTER
	b.mouse_filter=Control.MOUSE_FILTER_IGNORE
	return b

static func individual(g: Equipo.M.Gladiador,escala: int) -> TextureRect:
	return efigie(Rasgos.clave(g.uid if g.uid!="" else g.nombre+g.tipo,g.carrera.get("aspecto",{})),g.salud.expediente.narrativa.get("marcas",[]),escala)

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

func marcar(anclas: Dictionary,centro: Vector2) -> void:
	for sprite: Sprite2D in marcas.values(): sprite.hide()
	for m: Dictionary in atuendo.get("marcas",[]):
		var zona: String=m.zona
		if zona=="cabeza" and yelmo.visible or zona=="torso" and peto.visible or atuendo.get(zona,"")!="": continue
		var sprite: Sprite2D=marcas[zona]
		sprite.texture=Marca.textura(m)
		sprite.show()
		if anclas.has(zona):
			var a: Vector4i=anclas[zona]
			sprite.position=Vector2(((a.x+a.z)*0.5-24)/1.2,(a.y+a.w)*0.5-46).round()
		else:
			sprite.position=centro+Vector2(0,-6) if zona=="cabeza" else centro+Vector2(1,3)

func posar(estado: String, fase: int, k: String, alcance: float, frente: Vector2) -> void:
	var base: String = tipo if atuendo.is_empty() else "Retiarius"
	var uid: String=Rasgos.clave(atuendo.get("uid",""),atuendo.get("aspecto",{}))
	if uid!="": base="civil/"+tipo
	var datos: Array = cuadro(base,rival,estado,fase)
	vestir(datos[4])
	var ancla: Vector2 = Vector2(datos[2])-Vector2(19,51)
	ancla.x = roundf(ancla.x/1.2)
	peto.visible = atuendo.get("armor","")!=""
	yelmo.visible = atuendo.get("casco",false)
	marcar(datos[4],Vector2((datos[2].x+5-24)/1.2,datos[2].y-5-46).round())
	escudo.visible = atuendo.get("escudo",true)
	if peto.visible:
		peto.texture = pieza(atuendo.armor)
		peto.position = ancla-Vector2(7,2)
		peto.scale = Vector2(0.43,0.5)
	if yelmo.visible:
		yelmo.texture = pieza(atuendo.get("id_casco","22") if atuendo.get("id_casco","")!="" else "22")
		yelmo.position = ancla-Vector2(6,17)
		yelmo.scale = Vector2.ONE*0.5
	var clave_cuerpo: String = "fino/%s/%s/%s/%d" % [base,rival,estado,fase]
	clave_cuerpo+="/"+uid
	if not cuerpos.has(clave_cuerpo):
		var colores: Dictionary={}
		if uid!="":
			var r: Dictionary=Rasgos.rasgos(uid)
			var piel: Color=r.piel
			var tela: Color=r.tela
			colores={P.tinta.p.to_rgba32():piel,P.tinta.h.to_rgba32():piel.lightened(0.32),P.tinta.b.to_rgba32():piel.darkened(0.32),P.tinta.r.to_rgba32():tela,P.tinta.R.to_rgba32():tela.lightened(0.3),P.tinta.v.to_rgba32():tela.darkened(0.4)}
		var ancho: int = int(atuendo.get("aspecto",{}).get("cuerpo",1))-1
		var fino: Image = Image.create(48,48,false,Image.FORMAT_RGBA8)
		var original: Image = datos[3]
		# Estrechar el torso y las piernas sin variar el ancla de pies.
		for y: int in 48:
			for x: int in range(4,44):
				var px: int = floori((x-4)*1.2)
				if ancho and y>=13 and y<=31 and abs(px-24)<11:
					px -= signi(px-24)*ancho
				var c: Color = original.get_pixel(px,y)
				if c.to_rgba32() == P.tinta["#"].to_rgba32(): c = Color("241710")
				fino.set_pixel(x,y,colores.get(c.to_rgba32(),c))
		var imagen: Image=grabar(fino,"cuerpo")
		if uid!="":
			var centro: Vector2i=Vector2i(ancla*2)+Vector2i(48,92)
			imagen.blend_rect(Rasgos.rostro(uid),Rect2i(0,0,20,24),centro-Vector2i(9,25))
		if cuerpos.size()>=384: cuerpos.clear()
		cuerpos[clave_cuerpo]=ImageTexture.create_from_image(imagen)
	cuerpo.texture = cuerpos[clave_cuerpo]
	cuerpo.scale = Vector2.ONE*0.5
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
	var modelo: String = atuendo.get("weapon","")
	var clave: String = k+str(largo)+"/"+modelo
	if not cache.has(clave):
		cache[clave] = ImageTexture.create_from_image(grabar(arma_pixel(k,largo,modelo),"weapon"))
	arma.texture = cache[clave]
	brillo(arma,modelo)
	arma.position = mano
	arma.scale = Vector2.ONE*0.5
	arma.offset = Vector2(-6,-14)
	arma.rotation = (punta-mano).angle() if extension else (-0.63 if largo > 28 else -1.04)
	if uid!="" and estado=="idle": arma.rotation+=[0.0,0.04,0.0,-0.035][fase]
	if estado.begins_with("attack") and fase < 2:
		arma.rotation = -1.95 if estado == "attack_heavy" else -1.32
	if estado == "death": arma.rotation = 1.3*caida
	if atuendo.get("id_escudo","")!="":
		escudo.texture = pieza(atuendo.id_escudo)
		escudo.scale = Vector2(0.41,0.43)
	elif not escudo.texture:
		var id: String = tipo+str(rival)
		if not cache.has(id): cache[id] = ImageTexture.create_from_image(defensa(tipo,rival))
		escudo.texture = cache[id]
		escudo.scale = Vector2(0.82,0.86)
	escudo.position = Vector2(datos[2])+cuerpo.position-Vector2(8,10)
	var segunda: String = atuendo.get("izquierda","")
	izquierda.visible = segunda!=""
	if izquierda.visible:
		var id_izq: String = atuendo.id_izquierda
		var longitud: int = maxi(10,roundi(Equipo.Arsenal.modelo(id_izq).familia.alcance/4.0)-9)
		var llave: String = "izq/"+id_izq
		if not cache.has(llave):
			cache[llave] = ImageTexture.create_from_image(grabar(arma_pixel(segunda,longitud,id_izq),"weapon"))
		izquierda.texture = cache[llave]
		brillo(izquierda,id_izq)
		izquierda.scale = Vector2.ONE*0.5
		izquierda.offset = Vector2(-6,-14)
		izquierda.position = ancla+Vector2(2,5)
		var golpe: float = sin(PI*gesto_izq/0.2)
		izquierda.position.x += golpe*6
		izquierda.rotation = 1.6 if estado=="death" else 0.42-golpe*0.85
	if not atuendo.is_empty(): escudo.position += Vector2(-5,2)
	if estado == "block/hurt" and fase != 2:
		escudo.position += Vector2(13,-4)
	elif estado == "run":
		escudo.position.x += [0,2,0,-2][fase]

func postura(grados: Dictionary,manos: Variant,estado: String,tiempo: float,tambaleo: float) -> void:
	if estado=="death": return
	var signo: float = signf(scale.x)
	if grados.torso>=3:
		scale.y *= 1.0+0.027*sin(tiempo*6.5)
	if tambaleo>0:
		rotation += signo*0.18*sin(tambaleo*25)*minf(1,tambaleo*3)
	if estado=="run" and maxi(grados.pierna_der,grados.pierna_izq)>=3:
		var apoyo: float = maxf(0,sin(tiempo*9)) if grados.pierna_der>=3 else maxf(0,-sin(tiempo*9))
		rotation += signo*0.12*apoyo
		scale.y *= 1.0-0.07*apoyo
	if manos.incapaz:
		rotation += signo*0.34
		scale.y *= 0.78
	if grados.brazo_izq>=3: escudo.position.y += 6
	if izquierda.visible and grados.brazo_izq>0:
		izquierda.position.y += grados.brazo_izq
		izquierda.rotation += 0.12*grados.brazo_izq
	if manos.izquierda:
		var avance: float = 1.0-manos.espera/0.6
		var destino: Vector2 = cuerpo.position+Vector2(22,22) if manos.secundaria else escudo.position+Vector2(8,10)
		if manos.espera>0:
			arma.position = arma.position.lerp(destino,avance)-Vector2(0,9*sin(PI*avance))
			arma.rotation += 1.4*sin(PI*avance)
		elif not estado.begins_with("attack"):
			arma.position = destino
		arma.z_index = 1
	var grado: int = grados.brazo_izq if manos.izquierda else grados.brazo_der
	if grado>0 and not estado.begins_with("attack"):
		arma.rotation += grado*0.18
		arma.position.y += grado

static func arma_pixel(k: String, largo: int, modelo: String = "") -> Image:
	var p: P = P.new(largo+8,15)
	p.contorno = Color("241710")
	p.rect(0,6,largo+6,3,"#")
	p.rect(1,7,largo+4,1,"b")
	if modelo in ["103","104"]:
		p.img.fill_rect(Rect2i(6,0,largo+2,15),Color.TRANSPARENT)
		p.rect(5,4,2,7,"o")
		for j: int in largo:
			var t: float=j/float(largo-1)
			var curva: float=sin(maxf(0,t-0.26)*PI/0.74)
			var y: int=7+roundi(curva*4) if modelo=="103" else 7-roundi(t*t*3)
			var w: int=2+roundi(curva*2) if modelo=="103" else 2
			p.rect(7+j,y-1,1,w+1,"d")
			p.rect(7+j,y,1,w,"y" if modelo=="103" else "l")
			p.rect(7+j,y+w-1,1,1,"w")
	elif k in ["tridente","lanza"]:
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
	elif k=="maza" and modelo=="61":
		p.sello(largo-3,3,["..#####..",".#bbbbb#.","#booooob#","#bbbbbbb#","#bbbbbbb#","#booooob#",".#bbbbb#.","..#####.."])
	elif k=="maza":
		p.sello(largo-3,2,["..#####..",".#lllad#.","#lalalad#","#lalalad#","#lalalad#","#lalalad#","#lalalad#",".#aaaad#.","..#####.."])
	elif k in ["sica","falx"]:
		var ancho: int = 3 if k=="falx" else 2
		p.trazo(Vector2i(5,7),Vector2i(largo,7),ancho,"a")
		p.trazo(Vector2i(largo,7),Vector2i(largo+5,2),ancho,"l")
		p.rect(4,4,2,7,"o")
	elif k in ["martillo","hacha","hacha_grande"]:
		if k == "martillo":
			p.rect(largo-1,1,7,13,"#")
			p.rect(largo,2,5,11,"a")
			p.rect(largo+3,2,2,11,"l")
		elif k == "hacha_grande":
			for j: int in range(-6,7):
				var ancho: int = 3+absi(j)/2
				p.rect(largo-ancho,7+j,ancho*2+1,1,"d")
				p.rect(largo-ancho+1,7+j,ancho*2-1,1,"a")
				if absi(j)>=5: p.rect(largo-ancho,7+j,ancho*2+1,1,"w")
			p.rect(largo-1,4,3,7,"o")
		else:
			p.sello(largo-3,1,[".#......##",".da###aal#","..daaaall#","...daaalw#","....daalw#","...#oaall#","..##oaald#","...#daaad#","..dal#...#",".da#......","##........"])
	else:
		p.rect(6,5,largo-2,5,"d")
		p.rect(6,6,largo,3,"a")
		p.rect(6,6,largo-1,1,"w")
		p.rect(6,7,largo+1,1,"l")
		p.rect(5,3,2,9,"o")
		p.rect(6,4,1,7,"y")
	if modelo in ["6","7","10","11","12","13"]:
		p.rect(5,6,3,3,"o")
		p.rect(5,6,3,1,"y")
		if modelo in ["7","10","11","12","13"]: p.rect(6,7,1,1,"R")
	if k=="tridente":
		for y: int in [3,11]: p.rect(largo+3,y,1,1,"w")
		p.rect(largo-6,6,1,3,"y")
	if k in ["hacha","hacha_grande","martillo"]: p.rect(largo,6,2,2,"y")
	if modelo in ["101","102"]:
		p.rect(7,7,largo-6,1,"y" if modelo=="101" else "R")
		p.rect(6,6,1,3,"o")
	if modelo=="105":
		for j: int in 9: p.rect(largo+3+absi(j-4)/2,3+j,1,1,"w")
		p.rect(largo-1,6,2,3,"u")
	if modelo=="32": p.rect(largo-8,6,3,3,"l")
	if modelo=="10": p.rect(8,7,largo-3,1,"y")
	p.sello(1,5,[".###.","#phh#","#ppp#","#bbb#",".###."])
	return p.img

