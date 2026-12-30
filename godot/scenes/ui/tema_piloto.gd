extends RefCounted

# Nueve cortes generados una vez. El centro se repite sin estirar el grano.
static var temas: Theme
static var marcos: Dictionary={}

static func marco(tipo: String) -> StyleBoxTexture:
	if marcos.has(tipo): return marcos[tipo]
	var papel: bool=tipo=="papel"
	var madera: bool=tipo in ["madera","lacre","compra","barra","luz"]
	var tenue: bool=tipo in ["madera","luz","piedra","azul","seleccion","hueco","metal"]
	var base: Color=Color({"seleccion":"713733","hueco":"231e1a","metal":"313639","papel":"e8d8b5","madera":"3e2a1e","barra":"342219","lacre":"9e2a2b","compra":"355b38","luz":"60412a","piedra":"2b2f33","apagado":"302b26","plano":"261c17","tinta":"e8d8b5","azul":"344859"}[tipo])
	var borde: Color=Color("d9a441" if madera else "ad8354" if papel or tipo=="tinta" else "76604a")
	var img: Image=Image.create(96,64,false,Image.FORMAT_RGBA8)
	var rng: RandomNumberGenerator=RandomNumberGenerator.new()
	rng.seed=236
	for y: int in 64:
		for x: int in 96:
			var dx: int=mini(x,95-x)
			var dy: int=mini(y,63-y)
			var d: int=mini(mini(dx,dy),dx+dy-6)
			if d<0: continue
			var color: Color=base.lightened(rng.randf_range(0,0.018))
			if madera and (y+roundi(sin(x*0.098)*1.5))%9==0: color=base.darkened(0.10)
			if papel and (x==12 or y==16): color=Color("bc8261") if x==12 else Color("d8c69e")
			if d==0: color=borde.darkened(0.26)
			elif d==1: color=borde.darkened(0.54) if tenue else borde
			elif d<5 and madera: color=base.lightened(0.16) if y<5 or x<5 else base.darkened(0.48)
			elif d==6 and (tipo=="barra" or papel): color=borde.darkened(0.2) if not papel else Color("c8b085")
			if madera and dx in [7,8,9,10] and dy in [7,8,9,10]:
				color=Color("ffdf94" if dx+dy<17 else "d9a441" if dx+dy<19 else "794522")
			if tenue and dx in [7,8,9,10] and dy in [7,8,9,10]:
				color=Color("bc965b") if dx in [8,9] and dy in [8,9] else base
			if tipo in ["metal","hueco"] and d>=2:
				if dx<7: color=Color("bf9152" if tipo=="metal" else "584534")
				elif dy<6: color=base.darkened(0.4)
			img.set_pixel(x,y,color)
	var estilo: StyleBoxTexture=StyleBoxTexture.new()
	estilo.texture=ImageTexture.create_from_image(img)
	for lado: int in 4: estilo.set_texture_margin(lado,16)
	estilo.axis_stretch_horizontal=StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	estilo.axis_stretch_vertical=StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	estilo.set_content_margin_all(12 if papel or tipo=="barra" else 8)
	estilo.content_margin_left=22 if papel else 16
	estilo.content_margin_right=16
	marcos[tipo]=estilo
	return estilo

static func crear(base: Theme) -> Theme:
	if temas: return temas
	var t: Theme=base.duplicate()
	t.default_font_size=20
	t.set_stylebox("panel","PanelContainer",marco("barra"))
	t.set_stylebox("panel","Papiro",marco("papel"))
	t.set_stylebox("panel","Pizarra",marco("piedra"))
	for tipo: String in ["Button","Principal","Comprar","Auxiliar","Filtro","Vender","Ranura","Vacia","Peligro"]:
		if tipo not in ["Button","Principal"]: t.set_type_variation(tipo,"Button")
		var normal: String={"Ranura":"metal","Vacia":"hueco","Peligro":"lacre","Comprar":"compra","Auxiliar":"azul","Filtro":"piedra","Vender":"tinta"}.get(tipo,"madera")
		for estado: String in ["normal","pressed","hover_pressed","hover","disabled"]:
			var estilo: String=normal if estado=="normal" else "apagado" if estado=="disabled" else "luz" if estado=="hover" else "seleccion"
			t.set_stylebox(estado,tipo,marco(estilo))
		t.set_font_size("font_size",tipo,21 if tipo=="Principal" else 22)
		t.set_color("font_color",tipo,Color("783722" if tipo=="Vender" else "fff0d1"))
		t.set_color("font_disabled_color",tipo,Color("b9ac95"))
	t.set_stylebox("normal","OptionButton",marco("piedra"))
	t.set_stylebox("hover","OptionButton",marco("luz"))
	t.set_stylebox("pressed","OptionButton",marco("madera"))
	t.set_font("font","OptionButton",base.get_font("font","Button"))
	t.set_font_size("font_size","OptionButton",21)
	temas=t
	return t
