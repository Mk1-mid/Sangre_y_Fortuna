extends Control

const Arte = preload("res://scenes/arena/legionario.gd")
const Coliseo = preload("res://scenes/arena/coliseo.gd")
var escenario: Coliseo = Coliseo.new()
var cuerpos: Array[Arte] = []
var camara: Camera2D = Camera2D.new()
var hud: CanvasLayer = CanvasLayer.new()
var frontal: Node2D = Node2D.new()
var temblor: Vector2 = Vector2.ZERO

const UI = preload("res://scenes/ui/flujo.gd")
var duelo: Variant
var reloj: float = 0
const Manager = preload("res://scripts/combat/combat_manager.gd")
const E = preload("res://scripts/combat/state_machine.gd")
var manager: Manager = Manager.new()
var receptor: int = -1
var restante: float = 0
var caida_final: float = 0
var impacto: float = 0
var golpe: String = ""
var manchas: Array[Vector2] = []
var pausa: bool = false
var velocidad: float = 1
var acciones: HBoxContainer
var resultado: String = ""
var archivo_opciones: String = "user://arena.cfg"
var linea_ataque: bool = true
var efectos: Array[Dictionary] = []
var avisos: Array[String] = ["",""]
var brillo: Array[float] = [0.0,0.0]
var destellos: Array[Dictionary] = []
var azar_visual: RandomNumberGenerator = RandomNumberGenerator.new()

func _ready() -> void:
	duelo = GameState.duelo
	if duelo == null:
		volver.call_deferred()
		return
	texture_filter = TEXTURE_FILTER_NEAREST
	add_child(camara)
	camara.position = size*0.5
	camara.zoom = Vector2.ONE*0.94
	add_child(hud)
	add_child(manager)
	for i: int in 2:
		var sprite: Arte = Arte.new()
		add_child(sprite)
		sprite.preparar(duelo.tipos[i],i == 1)
		cuerpos.append(sprite)
	hud.add_child(frontal)
	frontal.draw.connect(superponer)
	manager.habilidad.connect(activar)
	manager.iniciar(duelo,limites())
	for f: Variant in manager.luchadores:
		f.polvo.connect(particulas.bind(true))
	manager.impacto.connect(contacto)
	actualizar_arte()
	acciones = HBoxContainer.new()
	hud.add_child(acciones)
	acciones.theme = theme
	acciones.set_anchors_and_offsets_preset(PRESET_BOTTOM_RIGHT)
	acciones.offset_top = -66
	acciones.offset_bottom = -10
	acciones.offset_left = -391
	acciones.offset_right = -12
	acciones.add_theme_constant_override("separation",5)
	var parar: Button = boton("Pausa")
	parar.pressed.connect(func() -> void:
		pausa = not pausa
		parar.text = "Continuar" if pausa else "Pausa")
	var rapidez: Button = boton("×1")
	var preferencias: ConfigFile = ConfigFile.new()
	if preferencias.load(archivo_opciones) == OK:
		linea_ataque = preferencias.get_value("arena","linea",true)
	var linea: Button = boton("Línea de ataque")
	linea.toggle_mode = true
	linea.button_pressed = linea_ataque
	linea.toggled.connect(func(valor: bool) -> void:
		linea_ataque = valor
		preferencias.set_value("arena","linea",valor)
		if preferencias.save(archivo_opciones) != OK:
			linea.text = "Línea · sin guardar"
		queue_redraw())
	rapidez.pressed.connect(func() -> void:
		velocidad = 2 if velocidad == 1 else 1
		rapidez.text = "×"+str(int(velocidad)))
	UI.aparecer(self)

func boton(s: String) -> Button:
	var b: Button = Button.new()
	b.text = s
	b.add_theme_font_size_override("font_size",15)
	b.custom_minimum_size = Vector2(64,56)
	b.size_flags_horizontal = SIZE_EXPAND_FILL
	acciones.add_child(b)
	UI.tacto(b)
	return b

func volver() -> void:
	if duelo != null:
		if GameState.duelo != duelo or not duelo.liquidado: return
		if not GameState.cerrar_dia(true):
			resultado = "No se pudo guardar el día. Vuelve a intentarlo."
			queue_redraw()
			return
	GameState.duelo = null
	get_tree().change_scene_to_file("res://scenes/ui/main_hub.tscn")

func limites() -> Rect2:
	var radios: Vector2 = size*Vector2(0.902,0.674)-Vector2(96,124)
	return Rect2(size/2-radios,radios*2)

# La simulación mantiene sus unidades. La proyección del escenario es 1:2.
func mundo(pos: Vector2) -> Vector2:
	return size*0.5+(pos-size*0.5)*0.5

func pantalla(pos: Vector2) -> Vector2:
	return get_canvas_transform()*pos

func seguir(dt: float) -> void:
	var a: Vector2 = mundo(manager.luchadores[0].position)
	var b: Vector2 = mundo(manager.luchadores[1].position)
	var foco: Vector2 = (a+b)*0.5-Vector2(0,32)
	var distancia: float = a.distance_to(b)
	var escala: float = 1.27 if duelo.terminado() else lerpf(1.06,0.91,smoothstep(80,370,distancia))
	var punto: Vector2 = size*0.5
	var margen: Vector2 = (Vector2.ONE*200+size*0.5*(1.0-1.0/escala)).max(Vector2.ZERO)
	var destino: Vector2 = (foco-punto)*0.67
	camara.position = camara.position.lerp(punto+destino.clamp(-margen,margen),1-exp(-5.5*dt))
	camara.zoom = camara.zoom.lerp(Vector2.ONE*escala,1-exp(-4.5*dt))

func contacto(i: int, texto: String) -> void:
	receptor = i
	golpe = texto
	restante = 0.36
	if duelo.terminado(): escenario.entusiasmo = 1.6
	elif texto.begins_with("¡Crítico!"): escenario.entusiasmo = 0.68
	if texto == "Esquiva": return
	impacto = 0.065
	var blanco: Variant = manager.luchadores[i]
	particulas(blanco.position+Vector2(0,-98)+blanco.frente*30,false)
	if texto == "Bloqueo": return
	for j: int in 15:
		manchas.append(blanco.position+Vector2(azar_visual.randf_range(-35,35),azar_visual.randf_range(-5,18)))

func activar(i: int, nombre: String) -> void:
	if nombre in Manager.Maestrias.NOMBRES.values():
		destellos.append({"nombre":nombre,"tiempo":0.0})
		return
	avisos[i] = nombre
	brillo[i] = 1.15

func particulas(pos: Vector2, polvo: bool) -> void:
	for n: int in 10:
		var v: Vector2 = Vector2(azar_visual.randf_range(-160,160),azar_visual.randf_range(-240,-50))
		efectos.append({"pos":pos,"v":v*0.46 if polvo else v,"polvo":polvo,"t":0.0})

func _physics_process(delta: float) -> void:
	if duelo == null or pausa: return
	if resultado != "" and destellos.is_empty() and escenario.entusiasmo <= 0: return
	escenario.entusiasmo = maxf(0,escenario.entusiasmo-delta)
	simular(delta)
	seguir(delta)
	actualizar_arte()

func simular(delta: float) -> void:
	if pausa or duelo == null: return
	if resultado != "" and destellos.is_empty(): return
	queue_redraw()
	for n: int in range(destellos.size()-1,-1,-1):
		destellos[n].tiempo += delta
		if destellos[n].tiempo >= 1.45:
			destellos.remove_at(n)
	if resultado != "": return
	if impacto > 0:
		impacto -= delta
		return
	var dt: float = delta*velocidad
	if duelo.terminado():
		dt = delta * (0.32 if caida_final < 0.16 else 1.0)
	for i: int in 2:
		brillo[i] = maxf(0,brillo[i]-delta)
	for n: int in range(efectos.size()-1,-1,-1):
		efectos[n].t += dt
		if efectos[n].t >= 0.38:
			efectos.remove_at(n)
	reloj += dt
	restante = maxf(0,restante-dt)
	if not duelo.terminado():
		manager.limites = limites()
		manager.avanzar(dt)
		var radios: Vector2 = manager.limites.size*0.5
		for f: Variant in manager.luchadores:
			var local: Vector2 = (f.position-size*0.5)/radios
			if local.length_squared() > 1:
				f.position = size*0.5+local.normalized()*radios
	else:
		caida_final += dt
		if caida_final >= 0.5:
			resultado = GameState.finalizar()
			for b: Node in acciones.get_children():
				b.queue_free()
			boton("Regresar al Ludus").pressed.connect(volver)

func rotulo(x: float,y: float,s: String,tam: int = 24) -> void:
	frontal.draw_string(ThemeDB.fallback_font,Vector2(x-320,y),s,HORIZONTAL_ALIGNMENT_CENTER,640,tam,Color("ffe5af"))

func actualizar_arte() -> void:
	temblor = Vector2(azar_visual.randi_range(-4,4),azar_visual.randi_range(-4,4)) if impacto > 0 else Vector2.ZERO
	for f: Variant in manager.luchadores:
		var i: int = f.equipo
		var sprite: Arte = cuerpos[i]
		sprite.position = mundo(f.position).round()+temblor
		sprite.z_index = 1 if f.position.y > manager.luchadores[1-i].position.y else 0
		var estado: String = "idle"
		var fase: int = int(reloj*3)%4
		if duelo.vida[i] <= 0:
			estado = "death"
			fase = mini(3,int(caida_final*10))
		elif receptor == i and restante > 0.23 and golpe not in ["Esquiva","Bloqueo"]:
			estado = "block/hurt"
			fase = 2
		elif f.maquina.estado in [E.PREPARAR,E.GOLPEAR]:
			estado = "attack_heavy" if f.tipo_arma in ["martillo","hacha_grande","espada_larga"] or f.intentos%3 == 0 else "attack_light"
			fase = 2 if f.maquina.estado == E.GOLPEAR else int(f.maquina.falta < f.maquina.duracion*0.5)
		elif f.maquina.estado == E.GUARDIA:
			estado = "block/hurt"
			fase = 0
		elif f.maquina.estado == E.RECUPERAR and f.maquina.falta > 0.24:
			estado = "attack_light"
			fase = 3
		elif f.paso.length() > 0:
			estado = "run"
			fase = int(reloj*13)%4
		sprite.posar(estado,fase,f.tipo_arma,f.alcance,f.frente)
		if estado == "death":
			# El hombro sostiene el cuerpo al caer.
			sprite.position += (Vector2(17*signf(sprite.scale.x),-22)*fase/3.0).round()
		if f.maquina.estado == E.ESQUIVAR and estado == "run":
			sprite.rotation = -0.34*signf(sprite.scale.x)
	frontal.z_index = 2
	queue_redraw()
	frontal.queue_redraw()

func _draw() -> void:
	if duelo == null: return
	draw_set_transform(temblor)
	escenario.dibujar(self,size,reloj)
	for j: int in manchas.size():
		var lado: float = 1+j%3
		draw_rect(Rect2(mundo(manchas[j]).round(),Vector2(lado,lado)),Color("9E2A2B"))
	for f: Variant in manager.luchadores:
		var pie: Vector2 = mundo(f.position).round()
		draw_rect(Rect2(pie-Vector2(21,3),Vector2(42,8)),Color(0.23,0.1,0.04,0.36))
		if linea_ataque and f.maquina.estado == E.PREPARAR and not duelo.terminado():
			draw_dashed_line(pie,pie+f.frente*f.alcance*0.5,Color("fff6db"),2,6)

func superponer() -> void:
	if duelo == null: return
	var centro: float = size.x/2
	for f: Variant in manager.luchadores:
		var i: int = f.equipo
		var pie: Vector2 = pantalla(cuerpos[i].position)
		var recibe: bool = receptor == i and restante > 0
		if brillo[i] > 0.65:
			var luz: Color = Color("ffd165" if i == 0 else "75daff")
			luz.a = (brillo[i]-0.65)*1.6
			frontal.draw_arc(pie-Vector2(0,42),32+(1.15-brillo[i])*52,0,TAU,48,luz,3,true)
		var x: float = 166 if i == 0 else size.x-166
		frontal.draw_rect(Rect2(x-154,10,308,61),Color("241710ed"))
		frontal.draw_rect(Rect2(x-154,10,3,61),Color("d9a441"))
		rotulo(x,32,"%s    %d / %d" % [duelo.actores[i][0],ceil(duelo.vida[i]),duelo.actores[i][1]],17)
		frontal.draw_rect(Rect2(x-140,41,280,8),Color("544442"))
		frontal.draw_rect(Rect2(x-140,41,280*duelo.vida[i]/duelo.actores[i][1],8),Color("86b671" if i == 0 else "dd6050"))
		frontal.draw_rect(Rect2(x-140,55,280,4),Color("544442"))
		frontal.draw_rect(Rect2(x-140,55,2.8*f.stamina.valor,4),Color("db7941" if f.stamina.agotado else "e5bd55"))
		if brillo[i] > 0 or f.stamina.agotado:
			frontal.draw_rect(Rect2(x-154,71,308,28),Color("241710e0"))
			rotulo(x,91,avisos[i] if brillo[i] > 0 else "Recuperando aliento",16)
		if recibe:
			var at: Vector2 = Vector2(pie.x-160,pie.y-134+restante*64)
			frontal.draw_string_outline(ThemeDB.fallback_font,at,golpe,HORIZONTAL_ALIGNMENT_CENTER,320,20,5,Color("241710"))
			rotulo(pie.x,at.y,golpe,20)
	for fx: Dictionary in efectos:
		var t: float = fx.t
		var pos: Vector2 = pantalla(mundo(fx.pos+fx.v*t+Vector2(0,280*t*t)))
		var alfa: float = 1.0-t/0.38
		if fx.polvo:
			frontal.draw_rect(Rect2(pos.round(),Vector2.ONE*(1+floorf(t*6))),Color(0.92,0.75,0.48,alfa))
		else:
			frontal.draw_line(pos,pos-fx.v*0.022,Color(1,0.86,0.42,alfa),1)
	if resultado != "":
		frontal.draw_rect(Rect2(centro-300,86,600,50),Color("241710"))
		rotulo(centro,119,resultado,19)
	for j: int in destellos.size():
		var fx: Dictionary = destellos[j]
		var t: float = fx.tiempo
		var pie: Vector2 = pantalla(cuerpos[0].position)
		var oro: Color = Color("ffcf62")
		oro.a = clampf((1.45-t)*3,0,1)
		if t < 0.5:
			frontal.draw_arc(pie-Vector2(0,40),26+t*84,0,TAU,56,Color(oro,1.0-t*2),6,true)
		var x: float = clampf(pie.x,160,size.x-160)
		var y: float = maxf(160,pie.y-125-t*32)+j*34
		frontal.draw_rect(Rect2(x-154,y-25,308,33),Color(0.14,0.09,0.06,0.88*oro.a))
		frontal.draw_string(ThemeDB.fallback_font,Vector2(x-154,y),fx.nombre,HORIZONTAL_ALIGNMENT_CENTER,308,21,oro)


