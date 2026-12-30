extends Control

signal elegido(indice: int)
const Arte = preload("res://scenes/arena/legionario.gd")
const F = preload("res://scripts/combat/fighter.gd")
const Equipo = preload("res://scripts/core/equipamiento.gd")
const M = preload("res://scripts/core/models.gd")
var actores: Dictionary = {}
var activos: Array[int] = []
var reposo: Array[int] = []
var armas: Dictionary = {}
var seleccionado: int = -1
var tiempo: float = 0.0
var cuadro: int = -1
var rastros: Array[Dictionary] = []
var impactos: Dictionary = {}
var ultima_pose: Dictionary = {}
var fondo: Texture2D
var imagen: Image

static func actividad(g: M.Gladiador) -> String:
	if g.en_estudio!="" and g.estado!="muerto": return "Entrenamiento"
	if g.estado=="muerto": return ""
	if g.ocupacion=="mision": return "Misión"
	if g.ocupacion!="disponible" and g.razon_ocupacion in ["cantera","granja","aserradero"]:
		return str(g.razon_ocupacion).capitalize()
	if g.ocupacion=="medico" or g.salud.baja() or g.estado!="sano" or g.hp_actual<=0 or g.razon_ocupacion in ["curacion","enfermedad"]:
		return "Enfermería"
	if g.ocupacion=="disponible": return "Práctica libre"
	if g.razon_ocupacion=="entrenamiento": return "Entrenamiento"
	return "Ocupado"

func preparar(e: M.Equipo) -> void:
	texture_filter = TEXTURE_FILTER_NEAREST
	pintar()
	for i: int in e.gladiadores.size():
		var g: M.Gladiador = e.gladiadores[i]
		match actividad(g):
			"Práctica libre","Entrenamiento": activos.append(i)
			"Enfermería": reposo.append(i)
			_: continue
		var actor: Arte = Arte.new()
		add_child(actor)
		actor.preparar(g.tipo,false)
		actor.atuendo = Equipo.apariencia(g)
		actores[i] = actor
		armas[i] = F.arma_para(g.tipo,g.weapon.arquetipo if g.weapon else "")
	resized.connect(actualizar)
	actualizar()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		for i: int in actores:
			if Rect2(actores[i].position-Vector2(36,88),Vector2(72,100)).has_point(event.position):
				accept_event()
				elegido.emit(i)
				return

func _process(delta: float) -> void:
	if not is_visible_in_tree() or actores.is_empty(): return
	tiempo += delta
	if cuadro==int(tiempo*20): return
	cuadro = int(tiempo*20)
	actualizar()

func posar(i: int,pie: Vector2,lado: int,pose: String,fase: int) -> void:
	var actor: Arte = actores[i]
	var golpe: bool = pose.begins_with("attack") and fase==2
	var paso: bool = pose=="run" and fase%2==0
	var clave: String = pose+str(fase)
	if ultima_pose.get(i,"")!=clave and (golpe or paso):
		var sentido: float = signf(pie.x-actor.position.x) if paso else float(lado)
		var origen: Vector2 = pie+Vector2(-sentido*12,0)
		rastros.append({"pie":origen,"t":tiempo,"lado":sentido})
	ultima_pose[i] = clave
	actor.position = pie.round()
	actor.posar(pose,fase,armas[i],F.ALCANCES[armas[i]],Vector2(lado,0))
	actor.arma.visible = pose!="sentado"
	actor.z_index = int(pie.y)

func actualizar() -> void:
	while not rastros.is_empty() and tiempo-rastros[0].t>=0.35:
		rastros.pop_front()
	for j: int in reposo.size():
		var paso: float = minf(0.245,0.57/maxi(1,(reposo.size()-1)/2))
		posar(reposo[j],size*Vector2(0.865+0.09*(j%2),0.37+paso*(j/2)),-1,"sentado",int(tiempo*2+j)%4)
	var ciclo: float = fmod(tiempo,20.0)
	if activos.size()==2 and ciclo>=10:
		rotacion(ciclo-10)
	elif activos.size()>=2:
		# Dos medios ciclos, cada adversario tiene su propio alcance.
		var turno: int = int(tiempo/2.5)%2
		var t: float = fmod(tiempo,2.5)
		var avance: float = smoothstep(0.18,0.96,t)-smoothstep(1.47,2.14,t)
		var alcance: float = F.ALCANCES[armas[activos[turno]]]*0.5
		var distancia: float = lerpf(214,alcance+9, avance)
		for j: int in 2:
			var lado: int = 1-2*j
			var pose: String = "idle"
			var fase: int = int(tiempo*3+j)%4
			if avance>0 and avance<1:
				pose = "run"
				fase = int(tiempo*11)%4
			if t>0.8 and t<1.48:
				pose = ("attack_heavy" if int(tiempo/5)%2 else "attack_light") if j==turno else "block/hurt"
				fase = mini(3,int((t-0.8)*6)) if j==turno else 0
			var centro: Vector2 = size*Vector2(0.415,0.65)+Vector2(14*sin(tiempo*1.8),7*cos(tiempo*2))
			posar(activos[j],centro-Vector2(lado*distancia/2,0),lado,pose,fase)
	for j: int in puestos():
		var i: int = practicante(j)
		var lado: int = 1 if j%2==0 else -1
		var t: float = fmod(tiempo*(1+j*0.07)+j*0.81,3.3)
		var avance: float = smoothstep(0.3,1,t)-smoothstep(1.7,2.5,t)
		var pose: String = "idle"
		var fase: int = int(t*3)%4
		if avance>0 and avance<1:
			pose = "run"
			fase = int(t*12)%4
		elif avance>=1:
			pose = "attack_light"
			fase = mini(3,int((t-1)*6))
		var distancia: float = F.ALCANCES[armas[i]]*0.5+4+35*(1-avance)
		registrar_impacto(j,i,lado,pose,fase)
		posar(i,poste(j)-Vector2(lado*distancia,0),lado,pose,fase)
	queue_redraw()

func rotacion(t: float) -> void:
	# Con dos alumnos los dos postes quedan libres entre asaltos.
	for j: int in 2:
		var lado: int = 1 if j==0 else -1
		var i: int = activos[j]
		var inicio: Vector2 = size*Vector2(0.415,0.65)-Vector2(lado*107,0)
		var meta: Vector2 = lateral(j)+Vector2(lado*(F.ALCANCES[armas[i]]*0.5+5),0)
		var paso: float = smoothstep(0,1.6,t)-smoothstep(8.4,10,t)
		var pie: Vector2 = inicio.lerp(meta,paso)
		var fase: int = int(t*12)%4
		var pose: String = "run"
		if t>=1.6 and t<=8.4:
			var pulso: float = fmod(t-1.6+j*0.42,2.1)
			if pulso<0.68 and t<7.9:
				pose = "attack_light"
				fase = mini(3,int(pulso*6))
			else:
				pose = "idle"
				fase = int(t*3)%4
				pie.x += lado*12*sin(PI*clampf((pulso-0.68)/1.42,0,1))
		registrar_impacto(j,i,-lado,pose,fase)
		posar(i,pie,lado if t>8.4 else -lado,pose,fase)

func registrar_impacto(j: int,i: int,lado: int,pose: String,fase: int) -> void:
	if pose=="attack_light" and fase==2 and ultima_pose.get(i,"")!="attack_light2":
		impactos[j] = {"t":tiempo,"lado":lado}

func lateral(j: int) -> Vector2:
	return size*Vector2(0.13 if j==0 else 0.705,0.49)

func puestos() -> int:
	return 1 if activos.size()==1 else maxi(0,activos.size()-2)

func practicante(j: int) -> int:
	return activos[0] if activos.size()==1 else activos[j+2]

func poste(j: int) -> Vector2:
	if activos.size()==1: return size*Vector2(0.47,0.65)
	var filas: int = (puestos()+1)/2
	var y: float = 0.45+0.441*(j/2) if filas <= 2 else 0.31+0.60*(j/2)/(filas-1)
	return size*Vector2(0.232 if j%2==0 else 0.598,y)

func _draw() -> void:
	if not fondo: return
	draw_texture_rect(fondo,Rect2(Vector2.ZERO,size),false)
	for j: int in maxi(2,puestos()):
		var pie: Vector2 = poste(j) if j<puestos() else lateral(j)
		draw_rect(Rect2(pie-Vector2(19,4),Vector2(38,8)),Color("67422c"))
		if impactos.has(j):
			var edad: float = tiempo-impactos[j].t
			if edad<0.2:
				var lado: int = impactos[j].lado
				pie.x += roundf(5*lado*cos(edad*48)*(1-edad/0.2))
				for k: int in 6:
					var chispa: Vector2 = pie+Vector2(-lado*(14+edad*(55+8*k)),-46+(k-3)*(3+edad*30))
					draw_rect(Rect2(chispa.round(),Vector2(3,2)),Color(1,0.97,0.66,1-edad/0.2))
			else:
				impactos.erase(j)
		draw_rect(Rect2(pie-Vector2(5,75),Vector2(10,75)),Color("573022"))
		draw_rect(Rect2(pie-Vector2(26,50),Vector2(52,7)),Color("855238"))
		draw_rect(Rect2(pie-Vector2(12,64),Vector2(24,40)),Color("a35833"))
		for h: int in [28,34,55,61]:
			draw_rect(Rect2(pie-Vector2(12,h),Vector2(24,3)),Color("ebbc72"))
	for i: int in actores:
		var pie: Vector2 = actores[i].position
		draw_set_transform(pie,0,Vector2(1,0.32))
		draw_circle(Vector2.ZERO,26,Color("59351b66"))
		if seleccionado==i:
			draw_circle(Vector2.ZERO,34,Color("59351b"),false,9)
			draw_circle(Vector2.ZERO,34,Color("ffe673"),false,5)
		draw_set_transform(Vector2.ZERO)
	for rastro: Dictionary in rastros:
		var t: float = (tiempo-rastro.t)/0.35
		for j: int in 10:
			var polvo: Vector2 = rastro.pie+Vector2((j-5)*3-t*rastro.lado*(10+j),-t*(4+j*7%17))
			var color: Color = Color("fff2bf" if j%3 else "b57439")
			color.a = 1-t
			draw_rect(Rect2(polvo.round(),Vector2.ONE*(1+j%2)),color)
	if activos.is_empty():
		draw_string(get_theme_default_font(),Vector2(0,size.y*0.67),"Sin gladiadores disponibles para practicar",HORIZONTAL_ALIGNMENT_CENTER,size.x*0.82,19,Color("502a18"))

func r(x: int,y: int,w: int,h: int,c: String) -> void:
	imagen.fill_rect(Rect2i(x*2,y*2,w*2,h*2),Color(c))

func pintar() -> void:
	imagen = Image.create(840,400,false,Image.FORMAT_RGBA8)
	imagen.fill(Color("e3ba7e"))
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 29
	for y: int in range(42,200):
		var margen: int = maxi(0,40-(y-40)/2)
		r(0,y,420,1,"bb8650" if y<60 else "d3a064")
		if y>=60: r(margen,y,345-margen,1,"f1cd90" if y<183 else "e7b778")
		if y>80 and y<176:
			var ancho: int = roundi(106*sqrt(1-pow((y-128)/48.0,2)))
			for lado: int in [-1,1]:
				r(174+lado*ancho,y,3,1,"c8965a")
				r(174+lado*ancho,y+1,3,1,"fff0ba")
	for j: int in 5200:
		var x: int = rng.randi_range(0,836)
		var y: int = rng.randi_range(90,398)
		imagen.fill_rect(Rect2i(x,y,rng.randi_range(1,3),1),imagen.get_pixel(x,y).darkened(rng.randf_range(-0.12,0.17)))
	for j: int in 8:
		var x: int = 24+j*50
		r(x-18,21,36,24,"603628")
		for a: int in range(-17,18):
			var h: int = roundi(sqrt(18*18-a*a))
			r(x+a,25-h,1,20+h,"402623")
			r(x+a,24-h,1,4,"ab6c44")
		for k: int in 5:
			r(x-30,12+k*7,11,6,"cc9157")
		r(x-28,12,8,34,"e8bf81")
		r(x-28,12,2,34,"fff0ba")
		for surco: int in [5,9,13]:
			imagen.fill_rect(Rect2i(2*(x-28)+surco,30,1,54),Color("ca9357"))
		r(x-31,42,14,5,"915432")
		if j in [1,5]:
			r(x-8,9,16,28,"771922")
			r(x-6,9,12,25,"aa3030")
			for k: int in 6: r(x-k,20+k,k*2+1,1,"e9ad39")
			r(x-1,17,3,14,"ffe49a")
		else:
			for k: int in 4:
				r(x-11+k*7,26+k%2*3,2,20,"995d36")
				r(x-11+k*7,22+k%2*3,2,6,"cecbba")
			r(x-15,35,30,3,"885238")
	for y: int in 12:
		r(0,y,420,1,["7e3021","b4442d","d56738"][y%3])
		for x: int in range(0,840,10):
			imagen.fill_rect(Rect2i(x-y,y*2,1,2),Color("833727"))
			imagen.fill_rect(Rect2i(x-y+1,y*2,1,2),Color("ec9250"))
	r(0,12,420,3,"eaa455")
	r(0,45,420,3,"825133")
	r(0,48,420,2,"fad394")
	r(345,16,75,184,"9e734e")
	for x: int in range(345,420,11):
		r(x,17,11,30,"eee1b9" if x%2 else "c3ab80")
		r(x,47,11,4,"c3ab80" if x%2 else "866046")
	r(375,22,16,20,"fff2c7")
	r(381,25,4,14,"972b30")
	r(376,30,14,4,"972b30")
	for y: int in [70,119,168]:
		for x: int in [351,405]: r(x,y,6,14,"4d2d22")
		r(350,y,63,5,"603324")
		r(350,y-2,63,3,"e0a161")
		for veta: int in 8:
			imagen.fill_rect(Rect2i(702+rng.randi_range(0,98),2*y+3+veta%6,rng.randi_range(6,22),1),Color("85462b"))
	fondo = ImageTexture.create_from_image(imagen)
	imagen = null
