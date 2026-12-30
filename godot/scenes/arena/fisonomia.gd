extends RefCounted

# La misma semilla se puede reconstruir desde una placa, sin consumir azar de juego.
const PIELES: Array[String]=["bd7248","80462e","df9964","995331","633b2c","d08756"]
const PELO: Array[String]=["352322","603628","261d20","90452a","766154","cb994d","dfded1"]
const TELAS: Array[String]=["973730","266d72","68416e","9b542a","334f78","586339"]
const SILUETA: Array[String]=[
	".....#########......",
	"...##hhhhhhhhhh#....",
	"..#hhhhhhhhhhhhhh#..",
	".#hhhhhhhhhhhhhhhh#.",
	".#hhhhhhhhhhhllllh#.",
	".#hhhhhhlllllllhhh#.",
	".#hhhhhssppppppppl#.",
	".#hhhhssppppppllll#.",
	".#hhhsspppppppppll#.",
	".#hhhssppp#########.",
	".#hhhsppppssshhhl#..",
	".#hhssppppssww#sp#..",
	".#hslpsppppppsspl#..",
	".#hsp#sppplllpplpl#.",
	"..#sssppplllppppps#.",
	"...#hspppppppss###..",
	"...#sspppppppppp#...",
	"...#sssppppps####...",
	"...#sssspppppppl#...",
	"...#spssspppppps#...",
	"...#sppssssssss#....",
	"...#spppp######.....",
	"...#spppppp#........",
	"...#ssppppps#......."]
static var caras: Dictionary={}
static func clave(uid: String, aspecto: Dictionary) -> String:
	if aspecto.is_empty(): return uid
	var d: Dictionary = preload("res://scripts/core/fundador.gd").normalizar(aspecto)
	return uid+"@%d%d%d%d%d%d%d"%[d.piel,d.pelo,d.corte,d.barba,d.tela,d.cuerpo,d.marca]

static func rasgos(uid: String) -> Dictionary:
	if uid.length()>8 and uid[-8]=="@" and uid.right(7).is_valid_int():
		var a: String = uid.right(7)
		return {"piel":Color(PIELES[int(a[0])%6]),"pelo":Color(PELO[int(a[1])%7]),"corte":int(a[2]),"barba":int(a[3]),"tela":Color(TELAS[int(a[4])%6]),"cuerpo":int(a[5]),"marca":int(a[6])}
	var n: int=(uid+"/Ludus").hash()
	return {"piel":Color(PIELES[n%6]),"pelo":Color(PELO[(n/6)%5]),"corte":(n/30)%4,"barba":(n/120)%4,"tela":Color(TELAS[(n/480)%6])}

static func rostro(uid: String) -> Image:
	if caras.has(uid): return caras[uid]
	var r: Dictionary=rasgos(uid)
	var piel: Color=r.piel
	var pelo: Color=r.pelo
	var paleta: Dictionary={"#":Color("291b1b"),"s":piel.darkened(0.32),"p":piel,"l":piel.lightened(0.32),"w":Color("ffecd0"),"h":pelo}
	var img: Image=Image.create(20,24,false,Image.FORMAT_RGBA8)
	for y: int in 24:
		for x: int in 20:
			var k: String=SILUETA[y][x]
			if k==".": continue
			var color: Color=paleta[k]
			if y<6 or k=="h" and x<9:
				if k!="#":
					color=pelo.lightened(0.15) if (x+2*y)%6<2 else pelo
					if r.corte==0: color=piel.darkened(0.14) if x<8 else piel
					if r.corte==1 and y<4 and (x<6 or x>11): color=piel.darkened(0.23)
				if r.corte==2 and y<2 and x%4<2: continue
			if r.corte==3 and y in [5,6] and k!="#": color=r.tela
			if r.barba>0 and y>=15 and y<=21 and x>=5 and k!="#":
				if (x<=y-10 and r.barba>=2) or (y>=19 and x>9) or (y==16 and x>11):
					color=pelo.lightened(0.12) if x%3==0 else pelo
			img.set_pixel(x,y,color)
	if r.barba==3: img.fill_rect(Rect2i(10,20,5,4),pelo)
	if r.get("marca",0)>0:
		for j: int in 6:
			var x: int = 9+j/2 if r.marca==1 else 14-j/2
			var y: int = 7+j if r.marca==1 else 12+j
			img.set_pixel(x,y,piel.darkened(0.54))
			img.set_pixel(x+1,y,piel.lightened(0.48))
	if caras.size()>=96: caras.clear()
	caras[uid]=img
	return img

static func busto(uid: String,marcas: Array) -> Image:
	var r: Dictionary=rasgos(uid)
	var img: Image=Image.create(40,40,false,Image.FORMAT_RGBA8)
	for y: int in range(24,40):
		var ancho: int=mini(19,5+(y-24)*2+2*(int(r.get("cuerpo",1))-1))
		for x: int in range(20-ancho,20+ancho):
			var color: Color=r.piel
			if x<14 or x>31 or x<y-17:
				color=r.tela if (x+y)%9<5 else r.tela.darkened(0.3)
			elif x<19 or y<29: color=color.darkened(0.26)
			elif y==31 and x<29: color=color.lightened(0.24)
			if x==20-ancho or x==19+ancho: color=Color("241710")
			img.set_pixel(x,y,color)
	img.fill_rect(Rect2i(9,30,5,5),Color("96602e"))
	img.fill_rect(Rect2i(10,30,3,4),Color("efb644"))
	img.set_pixel(11,31,Color("ffecae"))
	img.blend_rect(rostro(uid),Rect2i(0,0,20,24),Vector2i(10,3))
	for m: Dictionary in marcas:
		if m.zona not in ["cabeza","torso"]: continue
		var sello: Image=preload("res://scenes/ui/marca_pixel.gd").textura(m).get_image()
		img.blend_rect(sello,Rect2i(0,0,7,7),Vector2i(16,13) if m.zona=="cabeza" else Vector2i(21,32))
	return img

static func metal(img: Image,tipo: String) -> void:
	for y: int in range(4,18):
		for x: int in range(6,26):
			var c: Color=img.get_pixel(x,y)
			if c.a==0 or c.v<0.3 or (x>=13 and x<=18 and y<11): continue
			match tipo:
				"Cuero","Textil":
					if (x+y)%12<3: c=c.darkened(0.38)
					if (x+y)%12==3 and x%2==0: c=Color("edbb7c")
				"Malla":
					c=Color("465563") if (x+y/2*2)%4<2 else Color("bfc7ba") if y%2==0 else Color("7a8995")
				"Laminada":
					if y%4==0: c=Color("34272a")
					elif y%4==1: c=c.lightened(0.42)
				"Rígida":
					if abs(x-16)==y/3: c=c.lightened(0.45)
					elif abs(x-16)>6: c=c.darkened(0.3)
			img.set_pixel(x,y,c)
