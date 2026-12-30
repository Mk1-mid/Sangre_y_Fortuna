extends RefCounted

static var cache: Dictionary = {}

static func textura(m: Dictionary) -> Texture2D:
	var tipo: String = "sutura" if m.get("cirugia",false) else m.get("tipo","Sin registro")
	var clave: String = "%s/%s/%s"%[tipo,m.get("reincidente",false),m.get("reliquia",false)]
	if cache.has(clave): return cache[clave]
	var imagen: Image = Image.create(7,7,false,Image.FORMAT_RGBA8)
	var patron: Array = ["....x","...x.","..x..",".x...","x...."]
	match tipo:
		"Sin registro": patron=[".....",".....",".xxx.",".....","....."]
		"Perforante": patron=[".....","..x..",".x.x.","..x..","....."]
		"Contundente": patron=[".....",".xx..","x..x.",".xxx.","...x."]
		"sutura": patron=[".x.x.",".x.x.","xxxxx",".x.x.","....."]
	var color: Color = Color("ffd165" if m.get("reliquia",false) else "672634")
	for y: int in 5:
		for x: int in 5:
			if patron[y][x]=="x":
				imagen.set_pixel(x+1,y+2,Color("ffbb92"))
				imagen.set_pixel(x+1,y+1,color)
				if m.get("reincidente",false): imagen.set_pixel(x,y+1,color)
	cache[clave] = ImageTexture.create_from_image(imagen)
	return cache[clave]
