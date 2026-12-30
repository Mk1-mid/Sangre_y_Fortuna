extends Control

signal elegido(indice: int)
const Arte=preload("res://scenes/arena/legionario.gd")
const Equipo=preload("res://scripts/core/equipamiento.gd")
const M=preload("res://scripts/core/models.gd")
const TITULOS: Array[String]=["","Enfermería básica","Casa del médico","Clínica romana","Valetudinarium","Hospital imperial"]
var nivel: int
var pacientes: Array[int]=[]
var actores: Array[Arte]=[]
var nombres: Array[String]=[]
var camas: Array[Rect2]=[]
var seleccionado: int
var tiempo: float=0
var cuadro: int=-1
var filas: int=1
var fondo: ImageTexture
var lienzo: Image

func preparar(e: M.Equipo,n: int,actual: int) -> void:
	nivel=n
	seleccionado=actual
	texture_filter=TEXTURE_FILTER_NEAREST
	clip_contents=true
	for i: int in e.gladiadores.size():
		var g: M.Gladiador=e.gladiadores[i]
		if g.ocupacion!="medico" or g.estado=="muerto": continue
		pacientes.append(i)
		nombres.append(g.nombre)
		var actor: Arte=Arte.new()
		add_child(actor)
		actor.preparar(g.tipo,false)
		actor.atuendo=Equipo.apariencia(g)
		actor.posar("reposo",0,"espada",90,Vector2.RIGHT)
		actor.arma.hide()
		actor.izquierda.hide()
		actor.escudo.hide()
		actor.rotation=-PI/2
		actores.append(actor)
	filas=ceili(maxi(nivel,pacientes.size())/5.0)
	custom_minimum_size.y=266+118*(filas-1)
	resized.connect(distribuir)
	distribuir()

func distribuir() -> void:
	if size.x<20: return
	camas.clear()
	var total: int=maxi(nivel,pacientes.size())
	for i: int in total:
		var columnas: int=mini(5,total-i/5*5)
		var paso: float=minf(258,(size.x-96)/columnas)
		var x: float=size.x/2+paso*(i%5-(columnas-1)*0.5)
		camas.append(Rect2(roundf(x)-94,100+i/5*118,188,110))
	pintar()
	actualizar()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed:
		for i: int in pacientes.size():
			if camas[i].has_point(event.position):
				accept_event()
				elegido.emit(pacientes[i])
				return

func _process(delta: float) -> void:
	tiempo+=delta
	if cuadro==int(tiempo*12): return
	cuadro=int(tiempo*12)
	actualizar()

func actualizar() -> void:
	if camas.is_empty(): return
	for i: int in actores.size():
		actores[i].position=camas[i].position+Vector2(136,35+roundi(sin(tiempo*2+i)))
	queue_redraw()

func r(x: int,y: int,w: int,h: int,c: String) -> void:
	lienzo.fill_rect(Rect2i(x,y,w,h),Color(c))

func jarra(x: int,y: int) -> void:
	r(x-6,y+1,13,2,"795038")
	r(x-4,y-11,9,12,"663720")
	r(x-6,y-9,13,7,"a25b29")
	r(x-4,y-9,6,8,"cd873c")
	r(x-3,y-8,2,4,"ffe48b")
	r(x-2,y-14,5,4,"a95c2c")
	r(x-4,y-15,9,2,"f6c363")
	r(x-5,y-4,11,1,"f4bc64")

func hierbas(x: int,y: int) -> void:
	for i: int in range(-3,4):
		for k: int in 6:
			r(x+i*k/2,y-2*k+absi(i),3,3,"476035" if k<4 else "9aa74f")
	r(x-6,y,14,3,"e69758")
	r(x-5,y+3,12,6,"944527")
	r(x-4,y+3,4,5,"c96835")

func pintar() -> void:
	var w: int=ceili(size.x/2)
	var h: int=ceili(size.y/2)
	lienzo=Image.create(w,h,false,Image.FORMAT_RGBA8)
	r(0,0,w,h,"5c3424")
	var piedra: String="f0d9ae" if nivel>=4 else "c69a6c" if nivel>=2 else "975c36"
	for y: int in range(0,68,7):
		for x: int in range(-13,w,26):
			r(x+(y%2)*13,y,25,6,"a56b49" if nivel<3 else "c79263")
			r(x+(y%2)*13,y,25,1,"d9a372")
	for y: int in range(64,h,8):
		for x: int in range(-19,w,38):
			var u: int=x+((y/8)%2)*19
			r(u,y,37,7,"c69263" if (x+y)%3 else "b57e52")
			r(u,y,37,1,"e3b47d")
			r(u+4,y+4,6,1,"b3794d")
	var tramos: int=maxi(3,w/110)
	for i: int in tramos:
		var x: int=(2*i+1)*w/(2*tramos)
		var radio: int=30 if nivel>=3 else 22
		for k: int in range(-radio,radio+1):
			var borde: int=32-roundi(sqrt(float(radio*radio-k*k))*0.62)
			r(x+k,borde-4,1,61-borde,piedra)
			r(x+k,borde,1,54-borde,"76a9ad")
			r(x+k,36,1,18,"efc78d")
			r(x+k,42+roundi(3*sin((x+k)*0.11)),1,14,"9c8f63")
		for j: int in [-1,1]:
			for q: int in 14:
				r(x+j*15-q/3,26+q*2,2+q/2,3,"44573d")
		r(x-radio-3,54,radio*2+7,3,"f2cc8b")
		if nivel>=2:
			for k: int in range(-36,36,8):
				r(x+k,6,8,10+int(k%16==4)*2,"972f22" if (k+36)%16 else "e8c28b")
				r(x+k,16,8,1,"d79d4d")
	for i: int in tramos+1:
		var x: int=i*w/tramos
		r(x-9,6,20,62,"704331")
		r(x-8,7,14,59,piedra)
		for k: int in [-6,-2,2]: r(x+k,10,2,51,"fff0c8" if nivel>=4 else "d69a5e")
		for y: int in [7,60,65]:
			r(x-11,y,22,4,piedra)
			r(x-11,y+3,22,1,"795337")
		if nivel==5:
			r(x-9,12,18,21,"81282a")
			r(x-8,13,16,1,"efba52")
			for k: int in 7:
				r(x-6+k/2,19+k,2,2,"eeb451")
				r(x+4-k/2,19+k,2,2,"eeb451")
			r(x-1,16,2,8,"ffdb79")
	r(0,0,w,6,"5a3020")
	r(0,4,w,2,"f1b64b" if nivel>=3 else "bd8043")
	for x: int in [25,w-25]:
		jarra(x,78)
		hierbas(x,51)
		hierbas(x,93)
	if nivel>=3:
		r(0,h-20,w,16,"873830")
		for y: int in [h-19,h-7]: r(0,y,w,2,"e6ac4c")
		for x: int in range(0,w,12): r(x,h-14,6,3,"aa5432")
	for cama: Rect2 in camas:
		var x: int=int(cama.position.x/2)+47
		var y: int=int(cama.position.y/2)+28
		r(x-39,y+7,83,5,"825737")
		for lado: int in [-1,1]:
			r(x+lado*34-2,y-14,5,25,"57301e")
			r(x+lado*34-1,y-14,2,23,"a36532")
			r(x+lado*34-2,y-16,5,4,"efb350")
		r(x-37,y-3,74,8,"522c20")
		r(x-37,y,74,2,"c28444")
		r(x-34,y-9,68,7,"ccaa7b")
		r(x-33,y-9,66,4,"ffedc1")
		r(x-32,y-12,17,5,"fff3d8")
		r(x+10,y-9,19,9,"8e322b" if nivel<4 else "266161")
		r(x+12,y-9,2,9,"ffcc7d")
	fondo=ImageTexture.create_from_image(lienzo)
	lienzo=null

func _draw() -> void:
	if not fondo: return
	draw_texture_rect(fondo,Rect2(Vector2.ZERO,size),false)
	for i: int in camas.size():
		var box: Rect2=camas[i]
		var usada: bool=i<pacientes.size()
		var activa: bool=usada and pacientes[i]==seleccionado
		var placa: Rect2=Rect2(box.position+Vector2(8,80),Vector2(172,28))
		draw_rect(placa,Color("46291e" if usada else "694b3d"))
		draw_rect(placa,Color("ffe077" if activa else "c09050"),false,2)
		draw_string(get_theme_default_font(),placa.position+Vector2(4,20),nombres[i] if usada else "Libre",HORIZONTAL_ALIGNMENT_CENTER,164,17,Color("fff0c7"))
	for i: int in (2 if nivel>=4 else 1):
		var fase: float=tiempo*0.065+0.5*i
		var x: int=roundi(38+(size.x-76)*pingpong(fase,1))
		var pie: int=roundi(size.y)-7-i*5
		draw_set_transform(Vector2(x,pie),0,Vector2(2 if fmod(fase,2)<1 else -2,2))
		var paso: int=roundi(sin(tiempo*8)*2)
		draw_rect(Rect2(-7,-1,15,2),Color("683427"))
		for lado: int in [-1,1]: draw_rect(Rect2(lado*(3+paso)-1,-4,3,4),Color("522b21"))
		draw_rect(Rect2(-5,-18,10,15),Color("b9996b"))
		draw_rect(Rect2(-3,-18,8,14),Color("fff0cf"))
		draw_rect(Rect2(-2,-24,7,7),Color("d78c5b"))
		draw_rect(Rect2(-4,-25,9,4),Color("563425"))
		draw_rect(Rect2(-4,-23,10,1),Color("e5b951"))
		draw_rect(Rect2(3,-21,1,1),Color("41261d"))
		draw_rect(Rect2(-3,-18,3,14),Color("497265"))
		draw_rect(Rect2(-1,-13,9,3),Color("d49159"))
		draw_rect(Rect2(4,-15,7,3),Color("a96728"))
		draw_rect(Rect2(3,-16,9,1),Color("ffd276"))
	draw_set_transform(Vector2.ZERO)
