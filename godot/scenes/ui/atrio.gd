extends Control

signal placa(indice: int)
var fichas: Array=[]
var bustos: Dictionary={}

func busto(f: Dictionary) -> Texture2D:
	var uid: String=preload("res://scenes/arena/fisonomia.gd").clave(f.id_gladiador,f.get("carrera",{}).get("aspecto",{}))
	if not bustos.has(uid):
		var marcas: Array=f.get("salud",{}).get("expediente",{}).get("narrativa",{}).get("marcas",[])
		var img: Image=preload("res://scenes/arena/fisonomia.gd").busto(uid,marcas)
		for y: int in 40:
			for x: int in 40:
				var c: Color=img.get_pixel(x,y)
				if c.a>0: img.set_pixel(x,y,Color("412b26").lerp(Color("ffe6b0"),c.v))
		if bustos.size()>=48: bustos.clear()
		bustos[uid]=ImageTexture.create_from_image(img)
	return bustos[uid]

var cantidad: int=0
var elegida: int=0
var centros: Array[int]=[]
var inicio: int=0
var etapa: int
var tiempo: float=0.0

func _process(delta: float) -> void:
	if etapa<3: return
	tiempo+=delta
	if tiempo>=0.16:
		tiempo=0
		queue_redraw()

func bloque(x: int,y: int,w: int,h: int,color: String) -> void:
	draw_rect(Rect2(x,y,w,h),Color(color))

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed:
		for i: int in centros.size():
			if absf(centros[i]-event.position.x)<size.y*0.52:
				placa.emit(inicio+i)
				accept_event()
				return

func _draw() -> void:
	var u: int=maxi(1,int(size.y/48))
	var ancho: int=int(size.x/u)
	draw_set_transform(Vector2.ZERO,0,Vector2(u,u))
	bloque(0,0,ancho,48,"362325")
	for y: int in 6:
		for x: int in range(-16,ancho,32):
			bloque(maxi(0,x+16*(y%2)),y*6,31,5,"65433a" if etapa<5 else "906348")
	for j: int in 4:
		bloque(0,36+j*3,ancho,3,"795544" if j%2 else "bf9366")
	centros.clear()
	var columnas: int=maxi(1,int(ancho/64))
	inicio=int(elegida/columnas)*columnas
	for i: int in columnas:
		var x: int=int((ancho-columnas*64)/2)+32+64*i
		if etapa>=3:
			draw_circle(Vector2(x,16),10,Color("201b21"))
			bloque(x-10,16,20,20,"201b21")
		if etapa>=4:
			if inicio+i<fichas.size():
				draw_texture_rect(busto(fichas[inicio+i]),Rect2(x-11,6,22,22),false)
			for q: int in [-28,28]:
				bloque(x+q,3,6,33,"bb946c")
				bloque(x+q,3,2,33,"f0d9ad")
				for z: int in [4,33]: bloque(x+q-2,z,10,3,"e6c28e")
		if etapa>=5:
			bloque(x+13,4,9,21,"922d28")
			bloque(x+13,22,9,2,"ecaf47")
			if etapa>=6:
				for j: int in 5: bloque(x+17-mini(j,4-j),11+j,1+2*mini(j,4-j),1,"ffd676")
		if i+inicio<cantidad:
			centros.append(x*u)
			if i+inicio==elegida:
				bloque(x-10,27,20,11,"ffdf8a")
				bloque(x-2,39,5,1,"ffe195")
				bloque(x-1,40,3,1,"ffe195")
			bloque(x-9,28,18,9,"48261b")
			bloque(x-8,29,16,7,"d9a441")
			for y: int in [31,33]: bloque(x-5,y,10,1,"76422c")
		if etapa>=3:
			var llama: int=3+int((Time.get_ticks_msec()/160+x)%3)
			bloque(x-18,26,3,11,"a66c39")
			bloque(x-20,25,7,2,"ffc461")
			bloque(x-18,25-llama,3,llama,"ef772c")
			bloque(x-17,22,1,3,"fff4a0")
	bloque(0,0,ancho,4,"bf9056")
	bloque(0,3,ancho,1,"f3cd87")
