extends Control

signal visitar(lugar: String)
const LUGARES: Array[String] = ["herrero","barracas","medico","cantera","granja","aserradero"]
const TITULOS: Array[String] = ["Herrero y forja","Barracas","Enfermería","Cantera","Granja","Aserradero"]
const ANCHO: int = 600
const ALTO: int = 200
var lienzo: Image
var niveles: Array[int] = []
var azar: RandomNumberGenerator = RandomNumberGenerator.new()

var ambiente: Node2D = Node2D.new()
var rostros: Dictionary={}
var cuadrillas: Dictionary = {}
var reloj: float = 0.0

func _ready() -> void:
	var e: Variant = GameState.equipo
	var servicios: Dictionary = GameState.datos.get("facilities",{})
	niveles = [servicios.get("herrero_nivel",1),e.espacios_totales,servicios.get("medico_nivel",1)]
	for k: String in ["cantera","granja","aserradero"]:
		niveles.append(e.instalaciones.get(k,{}).get("nivel",0) if e.instalaciones is Dictionary else 0)
	var fondo: TextureRect = TextureRect.new()
	fondo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fondo.texture_filter = TEXTURE_FILTER_NEAREST
	fondo.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(fondo)
	fondo.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	pintar(e.literas)
	fondo.texture = ImageTexture.create_from_image(lienzo)
	lienzo = null
	for g: Variant in e.gladiadores:
		var indice: int = LUGARES.find(str(g.razon_ocupacion))
		if indice>=3 and niveles[indice]>0 and g.ocupacion=="ocupado" and g.estado!="muerto":
			if not rostros.has(indice): rostros[indice]=preload("res://scenes/arena/fisonomia.gd").rasgos(g.uid)
			cuadrillas[indice] = int(cuadrillas.get(indice,0))+1
	add_child(ambiente)
	ambiente.draw.connect(animar)
	resized.connect(ambiente.queue_redraw)
	for i: int in LUGARES.size():
		var b: Button = Button.new()
		b.name = LUGARES[i]
		b.flat = true
		b.custom_minimum_size = Vector2(56,56)
		add_child(b)
		var x: float = [0.19,0.5,0.81][i%3]
		var y: float = 0.05 if i < 3 else 0.51
		b.set_anchor(SIDE_LEFT,x-0.137)
		b.set_anchor(SIDE_RIGHT,x+0.137)
		b.set_anchor(SIDE_TOP,y)
		b.set_anchor(SIDE_BOTTOM,y+0.42)
		b.offset_left = 0
		b.offset_top = 0
		b.offset_right = 0
		b.offset_bottom = 0
		for estado: String in ["normal","hover","pressed","hover_pressed","disabled"]:
			b.add_theme_stylebox_override(estado,StyleBoxEmpty.new())
		var l: Label = Label.new()
		l.mouse_filter = MOUSE_FILTER_IGNORE
		var cerrado: bool=i>=3 and not niveles[i] and niveles[0]<2
		var nota: String = "Nv. %d" % niveles[i] if niveles[i] else ("Requiere herrero 2" if cerrado else "Construir")
		var precio: int=GameState.jornada.hospital.precio() if i==2 else preload("res://scripts/core/reclutamiento.gd").costo_litera(e) if i==1 else GameState.jornada.costo(LUGARES[i])
		var mejora: bool=niveles[i]>0 and precio>0 and e.dinero>=precio and GameState.datos.get("evento_pendiente",-1)<0 and (i<3 or niveles[0]>=2)
		if cuadrillas.has(i): nota += " · %d en faena" % cuadrillas[i]
		if i == 1:
			var fuera: int = 0
			var vivos: int = 0
			for g: Variant in e.gladiadores:
				if g.estado != "muerto": vivos += 1
				if g.ocupacion == "mision": fuera += 1
			nota = "%d / %d" % [vivos,niveles[i]]
			if fuera: nota += " · %d en misión" % fuera
		if i >= 3:
			var dias: int = GameState.jornada.politica.dias(LUGARES[i])
			if dias: nota = "−50 %% base · %d d" % dias
		if mejora and not nota.begins_with("−"): nota+=" · Mejorar"
		l.text = TITULOS[i]+"   ·   "+nota
		b.accessibility_name = l.text
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.add_theme_font_size_override("font_size",20)
		l.add_theme_color_override("font_color",Color("ffe5af"))
		var placa: StyleBoxFlat = StyleBoxFlat.new()
		placa.set_corner_radius_all(2)
		var tono: Color=Color("2b2f33" if cerrado else "355b38" if not niveles[i] else "244f72" if mejora else "241710")
		placa.bg_color = tono
		placa.border_color = Color("d9a441" if niveles[i] else "b79668")
		placa.set_border_width_all(2)
		placa.set_content_margin_all(6)
		l.add_theme_stylebox_override("normal",placa)
		b.add_child(l)
		l.set_anchors_and_offsets_preset(PRESET_CENTER_BOTTOM)
		l.grow_horizontal = GROW_DIRECTION_BOTH
		b.button_down.connect(func() -> void: placa.bg_color = Color("9e2a2b"))
		b.button_up.connect(func() -> void: placa.bg_color = tono)
		b.pressed.connect(visitar.emit.bind(LUGARES[i]))
		if i%3>0: b.focus_neighbor_left=NodePath("../"+LUGARES[i-1])
		if i%3<2: b.focus_neighbor_right=NodePath("../"+LUGARES[i+1])
		if i<3: b.focus_neighbor_bottom=NodePath("../"+LUGARES[i+3])
		else: b.focus_neighbor_top=NodePath("../"+LUGARES[i-3])
	var marco: Panel=Panel.new()
	marco.mouse_filter=MOUSE_FILTER_IGNORE
	var filete: StyleBoxFlat=StyleBoxFlat.new()
	filete.draw_center=false
	filete.set_border_width_all(3)
	filete.border_color=Color("ad7943")
	marco.add_theme_stylebox_override("panel",filete)
	add_child(marco)
	marco.set_anchors_and_offsets_preset(PRESET_FULL_RECT)

func r(x: int,y: int,w: int,h: int,c: String) -> void:
	lienzo.fill_rect(Rect2i(x*2,y*2,w*2,h*2),Color(c))

func cipres(x: int,y: int,h: int) -> void:
	r(x-3,y-1,14,3,"987346")
	r(x-1,y-10,3,11,"583627")
	for j: int in range(4,h):
		var w: int = 1+int(5*sin(PI*pow(float(j)/h,0.66)))
		r(x-w,y-j,w*2,1,"293c30")
		r(x-w,y-j,w+azar.randi_range(0,2),1,"53612e")
		if j%3: lienzo.fill_rect(Rect2i(2*(x-w),2*(y-j),3,1),Color("85903d"))

func casa(x: int,y: int,w: int,n: int) -> void:
	var alto: int = 23 if n != 1 else 29
	var pared: String = "e8c48b" if n != 1 or niveles[1]>4 else "b37546"
	r(x-w,y-6,w*2+27,10,"946637")
	for j: int in 16:
		r(x+w+j,y-alto-j/2,1,alto,"89513a")
	r(x-w,y-alto,2*w,alto,pared)
	r(x-w,y-alto,2*w,5,"985632")
	r(x-w-3,y-3,w*2+6,4,"804730")
	for dx: int in range(-w+5,w,16):
		r(x+dx-4,y-alto+7,10,alto-10,"49261f")
		r(x+dx-2,y-alto+5,6,3,"49261f")
		r(x+dx-3,y-alto+9,2,alto-13,"693c25")
	for dx: int in range(-w,w+1,16):
		r(x+dx-2,y-alto+3,5,alto-5,"855036")
		r(x+dx-2,y-alto+3,3,alto-5,"fff0bb" if pared=="e8c48b" else "d69655")
		r(x+dx-3,y-5,7,3,"edbd7c")
		for estria: int in [0,3]:
			lienzo.fill_rect(Rect2i((x+dx-2)*2+estria,(y-alto+4)*2,1,(alto-10)*2),Color("ca9151"))
	for j: int in 18:
		r(x-w-3+j,y-alto-j,2*w+7,1,["843328","b5452c","d86639","c4522b"][j%4])
		for dx: int in range(-w,w,5):
			var teja: Vector2i = Vector2i(x+dx+j,y-alto-j)*2
			lienzo.fill_rect(Rect2i(teja,Vector2i(1,2)),Color("903626"))
			lienzo.set_pixelv(teja+Vector2i(1,0),Color("ec9250"))
		r(x+w+4+j,y-alto-j,1,1+j/2,"772d24")
	r(x-w+12,y-alto-18,w*2+11,3,"ee9151")
	r(x-w-4,y-alto,w*2+10,2,"62291f")
	var grado: int = niveles[n] if n!=1 else clampi(niveles[1]-3+(w-56)/8,1,5)
	if grado>=2:
		for lado: int in [-1,1]:
			var columna: int = x+lado*(w-3)
			r(columna-3,y-alto+2,7,alto-3,"79412c")
			r(columna-2,y-alto+2,4,alto-3,"bc8046" if grado==2 else "dac3a3")
			for f: int in range(4,alto,6):
				r(columna-3,y-f,7,2,"593529" if grado==2 else "937359")
	if grado>=3:
		for j: int in 3:
			r(x-w-2*j,y+j*2,2*w+4*j,2,"ffe3af" if j%2==0 else "ad7656")
	if grado>=4:
		r(x-w-4,y-alto,2*w+10,3,"fff2cf")
		for dx: int in range(-w,w,8): r(x+dx,y-alto+3,4,2,"dfc4a0")
		for lado: int in [-1,1]:
			var u: int = x+lado*(w-4)
			r(u-3,y-alto+3,7,alto-4,"fff1d2")
			r(u+1,y-alto+3,2,alto-4,"cba985")
			r(u-5,y-3,11,3,"ffe1ad")
	if grado>=5:
		bandera(x+12,y-alto-15)
	if n == 0:
		r(x-26,y-58,11,29,"6e4634")
		r(x-27,y-58,14,4,"412c29")
		r(x-23,y-53,3,21,"a77450")
		r(x-17,y-17,14,14,"382126")
		r(x-16,y-11,12,7,"f65b21")
		r(x-14,y-8,8,4,"ffdf61")
		for i: int in niveles[0]:
			r(x+14+i*5,y-14,2,14,"dae1da")
			r(x+12+i*5,y-6,6,2,"d9a441")
	elif n == 1:
		for dx: int in [-30,30]:
			r(x+dx-5,y-alto,11,20,"941d25")
			r(x+dx-1,y-alto+4,3,10,"ffd357")
			r(x+dx-3,y-alto+7,7,4,"ffd357")
		for i: int in 3:
			r(x-14-i*2,y-3+i*2,29+4*i,2,"ffdda2" if i%2==0 else "bc8553")
	else:
		r(x-8,y-27,17,19,"fff1c7")
		r(x-1,y-24,4,13,"942629")
		r(x-5,y-20,12,4,"942629")
		for j: int in mini(5,niveles[2]):
			cipres(x+53+j*6,y,15)

func solar(x: int,i: int) -> void:
	var nivel: int = niveles[i]
	for j: int in 39:
		var u: int = x-73+(38-j)/2
		r(u,123+j,125,1,"986538" if j%6==0 else "bd884b")
		if i==4 and nivel>0:
			r(u,123+j,125,1,"624120")
			for k: int in nivel*3:
				r(u+4+k*8,123+j,5,1,"adb035" if j%3 else "677633")
	for dx: int in range(-68,64,16):
		r(x+dx,154,3,10,"66442b")
		r(x+dx,154,3,2,"f3c075")
	r(x-68,157,132,2,"885331")
	if not nivel:
		for k: int in 90:
			r(x+azar.randi_range(-50,50),azar.randi_range(126,153),2,2,"dba85b")
		r(x-2,129,4,24,"67422a")
		r(x-12,130,25,12,"563220")
		for n: int in 5:
			var u: int=x-49+n*5
			if i==3:
				r(u,141-n%3*4,8,7,"62564a")
				r(u,140-n%3*4,7,5,"aaa195")
				r(u,140-n%3*4,6,2,"dfcca8")
			elif i==4:
				r(u,132,3,17,"855937")
				for j: int in 3: r(u,133+j*6,2,3,"808635")
			else:
				r(u,145-n%2*6,19,5,"603821")
				r(u,145-n%2*6,18,2,"b17440")
				r(u+16,145-n%2*6,4,4,"e5b76b")
		if niveles[0]<2:
			r(x-3,131,7,6,"ccb898")
			r(x-1,132,3,5,"563220")
			r(x-4,134,9,6,"d9a441")
			r(x,136,1,3,"563220")
		else:
			r(x-1,132,3,8,"f3cf83")
			r(x-4,135,9,2,"f3cf83")
	elif i==3:
		for j: int in nivel+1:
			for k: int in 7-j:
				var u: int = x-54+k*16+j*7
				r(u,147-j*7,16,9,"54423e")
				r(u,146-j*7,14,8,"90807a")
				r(u,146-j*7,14,3,"dec7a3")
	elif i==5:
		for j: int in nivel+2:
			cipres(x-37+j*13,135,azar.randi_range(23,39))
		for j: int in nivel+1:
			r(x-43+j*3,151-j*6,79,6,"633722")
			r(x-43+j*3,151-j*6,79,2,"ab6937")
			r(x-43+j*3,151-j*6,5,5,"efb96e")

	if nivel>=2:
		var u: int = x-52
		for dx: int in [0,24]:
			r(u+dx,110,4,26,"64402b")
			r(u+dx,112,1,24,"d39b5c")
			if nivel>=3:
				for j: int in 3:
					r(u+dx-2,132-j*4,8,3,"d9bd92")
		r(u-3,110,33,4,"7c4831")
		if nivel>=3:
			for j: int in 9:
				r(u-6+j,111-j,39,1,["813a25","c95e34","f59350"][j%3])
		if nivel>=4:
			r(u-4,113,35,3,"ffe5bc")
			r(u+4,119,20,14,"58301d")
			for j: int in 3: r(u+6,120+4*j,16,2,"d09555")
		if nivel>=5: bandera(u+29,107)

func bandera(x: int,y: int) -> void:
	r(x-6,y,13,16,"801d21")
	r(x-4,y,9,14,"ab2927")
	r(x-7,y,15,2,"f6bd56")
	for j: int in range(-3,4):
		r(x-3+absi(j),y+8+j,7-2*absi(j),1,"ffda79")

func pintar(literas: int) -> void:
	lienzo = Image.create(ANCHO*2,ALTO*2,false,Image.FORMAT_RGBA8)
	azar.seed = 147
	lienzo.fill(Color("e9b878"))
	for x: int in ANCHO:
		for j: int in 3:
			var y: int = 9+j*7+roundi(6*sin(x*0.036+j)+3*cos(x*0.09))
			r(x,y,1,35,["bd8156","956544","686038"][j])
	for y: int in range(46,ALTO):
		r(0,y,ANCHO,1,"b2984c")
		var margen: int = 53-y/5
		r(margen,y,600-2*margen,1,"c79d58")
		r(300-y/6,y,y/3,1,"ebc688")
		if y in range(85,117): r(margen,y,600-2*margen,1,"ebc688")
	for j: int in 7200:
		var grano: Rect2i = Rect2i(azar.randi_range(0,1196),azar.randi_range(94,397),1+j%4,1)
		lienzo.fill_rect(grano,Color("dbad66" if j%2 else "ba8c51"))
	for x: int in range(0,600,11):
		cipres(x,46,azar.randi_range(12,34))
	for y: int in [38,190]:
		r(0,y,600,15,"915b38")
		for j: int in 3:
			for x: int in range(0,600,14):
				if y==190 and abs(x-300)<36: continue
				var bloque: Vector2i = Vector2i(x+7*(j%2),y+j*5)*2
				lienzo.fill_rect(Rect2i(bloque,Vector2i(27,9)),Color("bf8c58"))
				lienzo.fill_rect(Rect2i(bloque,Vector2i(26,1)),Color("e2ae70"))
		r(0,y,600,3,"ffe2a0")
	r(265,190,70,10,"ebc688")
	for x: int in [35,183,215,391,413,566]:
		cipres(x,73,43)
		cipres(x-7,153,47)
	for x: int in [254,345]:
		r(x,174,14,26,"81432b")
		r(x,174,9,26,"d38e52")
		r(x-2,172,18,4,"ffe0a2")
		r(x+3,177,7,15,"9e2a2b")
	casa(114,72,40,0)
	casa(300,71,48+8*clampi(literas-1,0,3),1)
	casa(486,72,40,2)
	for i: int in range(3,6):
		solar(114+186*(i-3),i)

func _process(delta: float) -> void:
	if not is_visible_in_tree(): return
	var anterior: int = int(reloj*12)
	reloj += delta
	if int(reloj*12)!=anterior: ambiente.queue_redraw()

func animar() -> void:
	ambiente.draw_set_transform(Vector2.ZERO,0,size/Vector2(ANCHO,ALTO))
	for j: int in 8:
		var t: float = fmod(reloj*0.53+j/8.0,1.0)
		var pos: Vector2 = Vector2(93+17*t+sin(t*8+reloj*2)*t*4,14-14*t)
		var lado: int = 3+int(6*t)
		ambiente.draw_rect(Rect2(pos.round()-Vector2.ONE*(lado/2),Vector2(lado,lado-1)),Color(0.28,0.23,0.23,0.65*(1-t)))
	var luz: float = 0.55+0.22*sin(7*reloj)+0.17*sin(19*reloj)
	ambiente.draw_rect(Rect2(94,55,20,15),Color(1,0.38,0.04,luz*0.28))
	for j: int in 5:
		var h: int = 3+int(luz*4+2*sin(j*3+reloj*13))
		ambiente.draw_rect(Rect2(99+j*2,68-h,2,h),Color("ffcf52"))
	for i: int in cuadrillas:
		var fase: float = reloj*0.72+i*2
		var x: int = 114+186*(i-3)+roundi(36*sin(fase))
		var sentido: int = 1 if cos(fase)>0 else -1
		ambiente.draw_set_transform(Vector2(x,151)*size/Vector2(ANCHO,ALTO),0,Vector2(sentido,1)*size/Vector2(ANCHO,ALTO))
		carro(i)

func carro(i: int) -> void:
	var paso: int = roundi(2*sin(reloj*11+i))
	ambiente.draw_rect(Rect2(-18,0,35,2),Color("7c522d"))
	for lado: int in [-1,1]:
		ambiente.draw_rect(Rect2(-11+lado*paso,-5,2,6),Color("40241d"))
	ambiente.draw_rect(Rect2(-13,-12,6,9),rostros[i].tela)
	ambiente.draw_rect(Rect2(-12,-16,5,5),rostros[i].piel)
	ambiente.draw_rect(Rect2(-13,-17,6,2),rostros[i].pelo)
	ambiente.draw_rect(Rect2(-9,-10,7,2),rostros[i].piel)
	ambiente.draw_rect(Rect2(-5,-8,22,4),Color("58301c"))
	var carga: Color = Color(["afa9a1","ffcf4b","954927"][i-3])
	for j: int in 3:
		ambiente.draw_rect(Rect2(1+5*j,-12-j%2*2,4,5+j%2*2),carga)
	ambiente.draw_rect(Rect2(1,-8,15,2),Color("d78f48"))
	ambiente.draw_rect(Rect2(5,-6,7,7),Color("37211a"))
	ambiente.draw_rect(Rect2(7,-4,3,3),Color("db9e54"))
