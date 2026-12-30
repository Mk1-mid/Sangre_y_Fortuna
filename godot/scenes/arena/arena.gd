extends Control

const Arte = preload("res://scenes/arena/legionario.gd")
const Auras = preload("res://scenes/arena/auras.gd")
const Coliseo = preload("res://scenes/arena/coliseo.gd")
var escenario: Coliseo = Coliseo.new()
var cuerpos: Array[Arte] = []
var camara: Camera2D = Camera2D.new()
var hud: CanvasLayer = CanvasLayer.new()
var frontal: Node2D = Node2D.new()
var temblor: Vector2 = Vector2.ZERO
const Silueta = preload("res://scenes/ui/silueta_corporal.gd")
var siluetas: Array[Silueta] = []
var caidos: Array[Dictionary] = []
var alertas_lesion: Array[Dictionary] = [{},{}]
var tambaleo: Array[float] = [0,0]
var piezas_vistas: Array[Dictionary] = [{},{}]

const UI = preload("res://scenes/ui/flujo.gd")
var duelo: Variant
var reloj: float = 0
const Manager = preload("res://scripts/combat/combat_manager.gd")
const ALTERACIONES: Dictionary = {
	"marca":["Marcado",Color("ffc46a")],
	"sangrado":["Sangrado",Color("ff7667")], "veneno":["Veneno",Color("b1ee62")],
	"aturdimiento":["Aturdido",Color("ffda76")], "ralentizacion":["Lentitud",Color("65caff")],
	"ruptura":["Guardia rota",Color("ffae50")], "vulnerabilidad":["Vulnerable",Color("daacff")],
	"desarme":["Desarmado",Color("d1d9df")], "inmovilizacion":["Inmóvil",Color("80e3da")]
}
const E = preload("res://scripts/combat/state_machine.gd")
var manager: Manager = Manager.new()
var receptor: int = -1
var restante: float = 0
var caida_final: float = 0
var impulso: float=0
var amplitud: float=0
var roturas: Array[int]=[0,0]
var huella: Array[int]=[-1,-1]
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
var cadenas: Array[String] = ["",""]
var hasta_cadena: Array[float] = [0.0,0.0]
var auras: Array[Dictionary] = [{},{}]
var bordes: Array[ShaderMaterial] = []
var tono_golpe: Color = Color("ffe5af")
var remate: String = ""
var tiempo_efecto: float = 0.0
var tiempo_visual: float = 0.0
var destellos: Array[Dictionary] = []
var azar_visual: RandomNumberGenerator = RandomNumberGenerator.new()

func _ready() -> void:
	duelo = GameState.duelo
	if duelo == null:
		volver.call_deferred()
		return
	texture_filter = TEXTURE_FILTER_NEAREST
	AudioManager.ambiente("arena")
	add_child(camara)
	camara.position = size*0.5
	camara.zoom = Vector2.ONE*0.94
	add_child(hud)
	add_child(manager)
	for i: int in 2:
		var sprite: Arte = Arte.new()
		add_child(sprite)
		sprite.preparar(duelo.tipos[i],i == 1)
		if i == 0: sprite.atuendo = duelo.atuendo.duplicate()
		cuerpos.append(sprite)
		var figura: Silueta = Silueta.new()
		figura.lado = i
		figura.theme = theme
		hud.add_child(figura)
		siluetas.append(figura)
		var borde: ShaderMaterial = ShaderMaterial.new()
		borde.shader = Auras.BORDE
		bordes.append(borde)
	hud.add_child(frontal)
	frontal.draw.connect(superponer)
	manager.habilidad.connect(activar)
	manager.cadena.connect(mostrar_cadena)
	manager.iniciar(duelo,limites())
	for f: Variant in manager.luchadores:
		f.polvo.connect(particulas.bind(true))
	manager.impacto.connect(contacto)
	manager.periodico.connect(dano_periodico)
	actualizar_arte()
	acciones = HBoxContainer.new()
	hud.add_child(acciones)
	acciones.theme = preload("res://scenes/ui/tema_piloto.gd").crear(theme)
	acciones.set_anchors_and_offsets_preset(PRESET_BOTTOM_RIGHT)
	acciones.offset_top = -80
	acciones.offset_bottom = -10
	acciones.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	acciones.offset_left = -650
	acciones.offset_right = -20
	acciones.add_theme_constant_override("separation",16)
	var mezcla: PanelContainer = PanelContainer.new()
	hud.add_child(mezcla)
	mezcla.theme = acciones.theme
	mezcla.set_anchors_preset(Control.PRESET_CENTER)
	mezcla.grow_horizontal = Control.GROW_DIRECTION_BOTH
	mezcla.grow_vertical = Control.GROW_DIRECTION_BOTH
	var panel_audio: VBoxContainer = VBoxContainer.new()
	mezcla.add_child(panel_audio)
	AudioManager.controles(panel_audio)
	var guia: Button = Button.new()
	guia.custom_minimum_size.y = 70
	guia.text = "Omitir guía" if GameState.Tutorial.activo(GameState.datos) else "Repetir tutorial al volver"
	panel_audio.add_child(guia)
	var opciones: Button = Button.new()
	opciones.text="Ajustes"
	opciones.custom_minimum_size.y=70
	opciones.pressed.connect(preload("res://scenes/ui/ajustes.gd").abrir)
	panel_audio.add_child(opciones)
	guia.pressed.connect(func() -> void:
		var omitir: bool = GameState.Tutorial.activo(GameState.datos)
		if GameState.guia("omitir" if omitir else "repetir"):
			guia.text = "Repetir tutorial al volver" if omitir else "Omitir guía"
		else: guia.text = "Error de guardado · Reintentar")
	mezcla.hide()
	var parar: Button = boton("Pausa")
	parar.pressed.connect(func() -> void:
		pausa = not pausa
		mezcla.visible = pausa
		Mandos.preparar(panel_audio if pausa else acciones)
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
	Mandos.preparar(acciones)
	for figura: BaseButton in siluetas: figura.focus_mode=Control.FOCUS_ALL
	UI.aparecer(self)

func boton(s: String) -> Button:
	var b: Button = Button.new()
	b.text = s
	b.add_theme_font_size_override("font_size",20)
	b.custom_minimum_size = Vector2(70,70)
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
	escala+=impulso*0.052
	var punto: Vector2 = size*0.5
	var margen: Vector2 = (Vector2.ONE*200+size*0.5*(1.0-1.0/escala)).max(Vector2.ZERO)
	var destino: Vector2 = (foco-punto)*0.67
	camara.position = camara.position.lerp(punto+destino.clamp(-margen,margen),1-exp(-5.5*dt))
	camara.zoom = camara.zoom.lerp(Vector2.ONE*escala,1-exp(-4.5*dt))

func dano_periodico(i: int,tipo: String,cantidad: float,fuente: String) -> void:
	receptor = i
	golpe = "%s −%s" % [ALTERACIONES[tipo][0],str(cantidad)]
	tono_golpe = ALTERACIONES[tipo][1]
	restante = 0.36
	tiempo_efecto = 0.42
	if duelo.terminado():
		remate = "%s · Golpe final · %s" % [duelo.actores[duelo.vencedor][0],golpe]
		if fuente!="": remate += " · "+fuente
		escenario.celebrar(1.6)
		AudioManager.efecto("remate")

func contacto(i: int, texto: String) -> void:
	receptor = i
	golpe = texto
	restante = 0.36
	var critico: bool = texto.begins_with("¡Crítico!")
	var especial: bool = not manager.bonos_golpe.is_empty()
	tono_golpe = Color("ffe5af")
	if texto == "Bloqueo": tono_golpe = Auras.ACERO
	elif texto == "Esquiva": tono_golpe = Auras.AZUL
	elif critico: tono_golpe = Auras.NARANJA
	elif especial or duelo.terminado(): tono_golpe = Auras.ROJO
	tiempo_efecto = 0.42 if critico or especial or duelo.terminado() else 0.0
	if duelo.terminado():
		remate = "%s · %s %s" % [duelo.actores[1-i][0],"Golpe crítico" if critico else "Golpe final",texto.trim_prefix("¡Crítico! ")]
		if especial: remate += " · Con "+", ".join(manager.bonos_golpe)
		if duelo.causa_final=="incapacidad": remate = "%s · Victoria por incapacidad técnica" % duelo.actores[duelo.vencedor][0]
	if duelo.terminado(): escenario.celebrar(1.6)
	elif texto.begins_with("¡Crítico!"): escenario.celebrar(0.68)
	if texto == "Esquiva":
		AudioManager.efecto("esquiva")
		particulas(manager.luchadores[i].position,true)
		return
	var equipo: Dictionary = cuerpos[i].atuendo
	var pieza: String = equipo.get("id_escudo","") if cuerpos[i].escudo.visible else ""
	if pieza.is_empty(): pieza = equipo.get("weapon","")
	if texto=="Bloqueo": AudioManager.efecto(AudioManager.choque(pieza))
	else: AudioManager.efecto(["corte","punta","mazazo"][duelo.traumas[i].mezcla.max_axis_index()])
	if duelo.terminado(): AudioManager.efecto("remate")
	elif critico: AudioManager.efecto("critico")
	if critico or duelo.terminado(): acentuar(0.10,4.0)
	else: acentuar(0.045,1.4)
	var blanco: Variant = manager.luchadores[i]
	var centro: Vector2=blanco.position+Vector2(0,-98)+blanco.frente*30
	var perfil: Vector3i=duelo.traumas[i].mezcla
	var tipo: int=3 if texto=="Bloqueo" else int(perfil.max_axis_index())
	particulas(centro,false,tipo)
	if tipo==2: particulas(blanco.position,true)
	if texto == "Bloqueo": return
	for j: int in (18 if critico else 5 if tipo==2 else 10):
		manchas.append(blanco.position+Vector2(azar_visual.randf_range(-35,35),azar_visual.randf_range(-5,18)))

func mostrar_cadena(i: int,descripcion: String) -> void:
	if descripcion in ["Desarmado","Cambio de mano","Sin apoyo"]: return
	cadenas[i] = descripcion
	hasta_cadena[i] = tiempo_visual+1.3

func activar(i: int, nombre: String) -> void:
	if nombre in Manager.Reliquias.EFECTOS.values():
		destellos.append({"nombre":nombre,"tiempo":0.0,"tono":Auras.ORO})
		return
	var tono: Color = Auras.color_nombre(nombre)
	auras[i][nombre] = {"tono":tono,"inicio":tiempo_visual}
	if nombre in Manager.Maestrias.NOMBRES.values():
		destellos.append({"nombre":nombre,"tiempo":0.0,"tono":tono})
		return
	avisos[i] = nombre

func actualizar_aura(i: int) -> void:
	var sprite: Arte = cuerpos[i]
	var activas: Dictionary = auras[i]
	for nombre: String in activas.keys():
		if duelo.terminado() or not Auras.sigue(nombre,manager.luchadores[i].habilidades,manager.maestras):
			activas.erase(nombre)
	var material_aura: ShaderMaterial = null
	if not activas.is_empty():
		material_aura = bordes[i]
		var ultima: Dictionary = activas[activas.keys().back()]
		material_aura.set_shader_parameter("tono",ultima.tono)
		material_aura.set_shader_parameter("pulso",Ajustes.intensidad("destellos")*(0.5+0.5*cos((tiempo_visual-ultima.inicio)*7)))
	for capa: Sprite2D in [sprite.cuerpo,sprite.peto,sprite.yelmo,sprite.arma,sprite.escudo]:
		if capa.material != material_aura: capa.material = material_aura

func acentuar(segundos: float,fuerza: float) -> void:
	impacto=maxf(impacto,segundos*Ajustes.intensidad("impacto"))
	amplitud=maxf(amplitud,fuerza) if impacto>0 and not Ajustes.valores.sacudida else 0
	impulso=maxf(impulso,fuerza/4.0) if not Ajustes.valores.sacudida else 0

func particulas(pos: Vector2, polvo: bool,tipo: int=3) -> void:
	for n: int in 10:
		var v: Vector2 = Vector2(azar_visual.randf_range(-160,160),azar_visual.randf_range(-240,-50))
		if tipo==1: v.y*=0.32
		efectos.append({"pos":pos,"v":v*0.46 if polvo else v,"polvo":polvo,"tipo":tipo,"t":0.0})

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
	tiempo_visual += delta
	impulso=maxf(0,impulso-delta*3.4)
	tiempo_efecto = maxf(0,tiempo_efecto-delta)
	if impacto > 0:
		# El brillo se abre mientras la acción está suspendida.
		for fx: Dictionary in efectos:
			if not fx.polvo and fx.t<0.12: fx.t=minf(0.12,fx.t+delta)
		impacto = maxf(0,impacto-delta)
		if impacto==0: amplitud=0
		return
	var dt: float = delta*velocidad
	if duelo.terminado():
		dt = delta * (0.32 if caida_final < 0.16 else 1.0)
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
			for figura: Silueta in siluetas: figura.button_pressed = false
			for b: Node in acciones.get_children():
				b.queue_free()
			boton("Regresar al Ludus").pressed.connect(volver)

func rotulo(x: float,y: float,s: String,tam: int = 24) -> void:
	frontal.draw_string(theme.default_font,Vector2(x-320,y),s,HORIZONTAL_ALIGNMENT_CENTER,640,tam,Color("ffe5af"))

func soltar(i: int,pieza: Sprite2D,clave: String) -> void:
	if piezas_vistas[i].has(clave) or not pieza.texture: return
	piezas_vistas[i][clave] = true
	var f: Variant = manager.luchadores[i]
	var offset_pie: Vector2 = Vector2(-34 if i==0 else 34,6+12*piezas_vistas[i].size())
	if piezas_vistas[i].size()>1: offset_pie.x *= 1.85
	caidos.append({"textura":pieza.texture,"pie":f.position,"offset":offset_pie,
		"escala":pieza.scale*1.6,"inicio":reloj,"angulo":-0.23 if i==0 else 0.23})

func observar(i: int,sprite: Arte,f: Variant) -> void:
	var figura: Silueta = siluetas[i]
	var anterior: Dictionary = figura.grados
	figura.sincronizar(f,duelo.traumas[i],size.x)
	if anterior.is_empty() or anterior==figura.grados: return
	for zona: String in figura.grados:
		var n: int = figura.grados[zona]
		if n<2 or n<=anterior[zona]: continue
		var texto: String = Silueta.TITULOS[Silueta.ZONAS.find(zona)]+" · "+Silueta.L.NOMBRES[n]
		if zona=="cabeza" and n>=3:
			tambaleo[i] = reloj+0.65
			if f.estados.tiene("aturdimiento"): texto = "Conmoción"
		if n==4:
			acentuar(0.115,4.0)
			escenario.celebrar(1.05)
			AudioManager.efecto("lesion")
		if n==4 and zona.begins_with("brazo"):
			if f.manos.incapaz:
				if not f.manos.puno: soltar(i,sprite.arma,"última")
				texto = "Incapacidad técnica"
			else:
				if sprite.escudo.visible:
					soltar(i,sprite.escudo,"escudo")
					texto = "Escudo inutilizado"
				if f.manos.puno or f.manos.secundaria: soltar(i,sprite.arma,"principal")
				if sprite.izquierda.visible and not f.manos.secundaria: soltar(i,sprite.izquierda,"secundaria")
				if f.manos.puno: texto = "Desarmado"
				elif f.manos.izquierda:
					texto = "Cambio de mano"
					AudioManager.efecto("cambio")
					acentuar(0.13,3.0)
		if alertas_lesion[i].get("fin",0)>tiempo_visual and alertas_lesion[i].grado>n: continue
		alertas_lesion[i] = {"texto":texto,"grado":n,"fin":tiempo_visual+1.25}

func actualizar_arte() -> void:
	temblor=(Vector2(sin(tiempo_visual*148),cos(tiempo_visual*112)*0.6)*amplitud*minf(1,impacto*16)).round()
	for pieza: Dictionary in caidos:
		if not pieza.has("aterrizo") and reloj-pieza.inicio>=0.34:
			pieza.aterrizo=true
			AudioManager.efecto("caida")
			particulas(pieza.pie+pieza.offset*2,true)
	for f: Variant in manager.luchadores:
		var i: int = f.equipo
		var sprite: Arte = cuerpos[i]
		observar(i,sprite,f)
		var veces: int=f.estados.aplicaciones.get("ruptura",0)
		if veces>roturas[i]:
			roturas[i]=veces
			AudioManager.efecto("ruptura")
			acentuar(0.085,3.0)
			particulas(f.position+Vector2(0,-90),false,3)
		sprite.position = mundo(f.position).round()+temblor
		sprite.z_index = 1 if f.position.y > manager.luchadores[1-i].position.y else 0
		var estado: String = "idle"
		var fase: int = int(reloj*3)%4
		if duelo.vida[i] <= 0:
			estado = "death"
			fase = mini(3,int(caida_final*10))
		elif f.estados.tiene("aturdimiento") or (receptor == i and restante > 0.23 and golpe not in ["Esquiva","Bloqueo"]):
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
			if maxi(f.lesiones.grados.pierna_izq,f.lesiones.grados.pierna_der)>=3:
				fase = [0,1,1,1,2,3][int(reloj*9)%6]
		if estado=="run" and fase in [0,2] and huella[i]!=int(reloj*13):
			huella[i]=int(reloj*13)
			particulas(f.position,true)
		sprite.gesto_izq = f.gesto_izq
		if f.manos.sin_apoyo:
			sprite.atuendo.escudo = false
			sprite.atuendo.id_escudo = ""
			sprite.atuendo.izquierda = ""
			sprite.atuendo.weapon = f.modelo
			sprite.arma.visible = not f.manos.puno and not f.manos.incapaz
		sprite.posar(estado,fase,f.tipo_arma,f.alcance,f.frente)
		sprite.postura(f.lesiones.grados,f.manos,estado,reloj,tambaleo[i]-reloj)
		actualizar_aura(i)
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
	for objeto: Dictionary in caidos:
		var t: float = clampf((reloj-objeto.inicio)/0.34,0,1)
		var punto: Vector2 = mundo(objeto.pie)+objeto.offset*t
		var textura: Texture2D = objeto.textura
		draw_rect(Rect2(punto+Vector2(-13,4),Vector2(26,4)),Color(0.16,0.07,0.02,0.3*t))
		draw_set_transform(temblor+punto-Vector2(0,44*(1-t*t)),objeto.angulo+2.5*(1-t),objeto.escala)
		draw_texture(textura,-textura.get_size()/2)
		draw_set_transform(temblor)
	for j: int in manchas.size():
		var lado: float = 1+j%3
		draw_rect(Rect2(mundo(manchas[j]).round(),Vector2(lado,lado)),Color("9E2A2B"))
	for f: Variant in manager.luchadores:
		var pie: Vector2 = mundo(f.position).round()
		var actor: Arte=cuerpos[f.equipo]
		var proyeccion: Transform2D=Transform2D(Vector2(1,0),Vector2(-0.64,-0.30),pie+temblor)
		for parte: Sprite2D in [actor.cuerpo,actor.yelmo,actor.arma,actor.escudo,actor.izquierda]:
			if not parte.visible or not parte.texture: continue
			var local: Transform2D=actor.transform
			local.origin=Vector2.ZERO
			draw_set_transform_matrix(proyeccion*local*parte.transform)
			draw_texture_rect(parte.texture,parte.get_rect(),false,Color(0.16,0.095,0.12,0.36))
		draw_set_transform(temblor+pie,0,Vector2(1,0.22))
		draw_circle(Vector2.ZERO,23,Color(0.23,0.1,0.04,0.4))
		draw_set_transform(temblor)
		var radio: float = 30
		for fx: Dictionary in auras[f.equipo].values():
			Auras.halo(self,pie,fx.tono,tiempo_visual,tiempo_visual-fx.inicio,radio)
			radio += 6
		if linea_ataque and f.maquina.estado == E.PREPARAR and not duelo.terminado():
			draw_dashed_line(pie,pie+f.frente*f.alcance*0.5,Color("fff6db"),2,6)

func superponer() -> void:
	if duelo == null: return
	var centro: float = size.x/2
	for f: Variant in manager.luchadores:
		var i: int = f.equipo
		var pie: Vector2 = pantalla(cuerpos[i].position)
		var recibe: bool = receptor == i and restante > 0
		if f.manos.espera>0 and not duelo.terminado():
			var progreso: float = 1.0-f.manos.espera/0.6
			var destello: Vector2 = pie+Vector2((1-2*progreso)*20*signf(cuerpos[i].scale.x),-43-14*sin(PI*progreso))
			Auras.estallido(frontal,destello,Auras.ORO,progreso,Ajustes.intensidad("destellos"))
			frontal.draw_circle(destello,3,Color(Color("fff3ba"),Ajustes.intensidad("destellos")))
		if receptor == i and tiempo_efecto > 0:
			Auras.estallido(frontal,pie-Vector2(0,45),tono_golpe,1-tiempo_efecto/0.42,Ajustes.intensidad("destellos"))
		var x: float = 166 if i == 0 else size.x-166
		frontal.draw_style_box(preload("res://scenes/ui/tema_piloto.gd").marco("barra"),Rect2(x-154,10,308,70))
		frontal.draw_rect(Rect2(x-154,10,3,70),Color("d9a441"))
		rotulo(x,35,"%s    %d / %d" % [duelo.actores[i][0],ceili(duelo.vida[i]),ceili(duelo.actores[i][1])],20)
		frontal.draw_rect(Rect2(x-140,41,280,8),Color("544442"))
		frontal.draw_rect(Rect2(x-140,41,280*duelo.vida[i]/duelo.actores[i][1],8),Color("86b671" if i == 0 else "dd6050"))
		frontal.draw_rect(Rect2(x-140,55,280,4),Color("544442"))
		frontal.draw_rect(Rect2(x-140,55,2.8*f.stamina.valor,4),Color("db7941" if f.stamina.agotado else "e5bd55"))
		if resultado!="": continue
		var fila: float = 82
		if tiempo_visual<hasta_cadena[i] and resultado=="":
			frontal.draw_rect(Rect2(x-154,fila,308,28),Color("392819f5"))
			frontal.draw_rect(Rect2(x-154,fila,5,28),Auras.ORO)
			frontal.draw_string(theme.default_font,Vector2(x-140,fila+20),cadenas[i],HORIZONTAL_ALIGNMENT_LEFT,280,17,Auras.ORO)
			fila += 28
		for tipo: String in f.estados.activos:
			var efecto: Dictionary = f.estados.activos[tipo]
			var color: Color = ALTERACIONES[tipo][1]
			var titulo: String = ALTERACIONES[tipo][0]
			if efecto.nivel>1: titulo += " ×%d" % efecto.nivel
			frontal.draw_style_box(preload("res://scenes/ui/tema_piloto.gd").marco("piedra"),Rect2(x-154,fila,308,34))
			frontal.draw_rect(Rect2(x-154,fila,5,25),color)
			frontal.draw_string(theme.default_font,Vector2(x-140,fila+23),titulo,HORIZONTAL_ALIGNMENT_LEFT,205,20,color)
			frontal.draw_string(theme.get_font("font","Cifra"),Vector2(x+68,fila+23),"%.1f s" % (ceilf(efecto.resta*10)/10),HORIZONTAL_ALIGNMENT_RIGHT,72,20,color)
			fila += 35
		var altura: float = 150
		for nombre: String in auras[i]:
			var fx: Dictionary = auras[i][nombre]
			var acciones_restantes: int = f.habilidades.duraciones.get(nombre,0)
			var etiqueta: String = nombre+("  ×%d" % acciones_restantes if acciones_restantes else "")
			frontal.draw_rect(Rect2(x-154,fila,308,27),Color("201814ed"))
			frontal.draw_rect(Rect2(x-154,fila,5,27),fx.tono)
			frontal.draw_string(theme.default_font,Vector2(x-140,fila+19),etiqueta,HORIZONTAL_ALIGNMENT_LEFT,280,18,fx.tono)
			var edad: float = tiempo_visual-fx.inicio
			if edad < 0.42:
				Auras.estallido(frontal,pie-Vector2(0,48),fx.tono,edad/0.42,Ajustes.intensidad("destellos"))
			if edad < 1.25 and acciones_restantes > 0:
				var lado: int = -1 if pie.x < pantalla(cuerpos[1-i].position).x else 1
				var ancho: float = theme.default_font.get_string_size(nombre,HORIZONTAL_ALIGNMENT_LEFT,-1,20).x+28
				var px: float = clampf(pie.x+lado*ancho*0.5,ancho/2+5,size.x-ancho/2-5)
				var py: float = maxf(155,pie.y-altura-edad*22)
				var alfa: float = minf(1,(1.25-edad)*4)
				frontal.draw_rect(Rect2(px-ancho/2,py-21,ancho,29),Color(0.12,0.08,0.06,0.88*alfa))
				frontal.draw_rect(Rect2(px-ancho/2,py+7,ancho,2),Color(fx.tono,alfa))
				frontal.draw_string(theme.default_font,Vector2(px-ancho/2,py),nombre,HORIZONTAL_ALIGNMENT_CENTER,ancho,20,Color(fx.tono.lightened(0.2),alfa))
				altura += 34
			fila += 27
		if f.stamina.agotado and not duelo.terminado():
			frontal.draw_rect(Rect2(x-154,fila,308,28),Color("241710e0"))
			rotulo(x,fila+20,"Recuperando aliento",16)
		if alertas_lesion[i].get("fin",0)>tiempo_visual and resultado=="":
			var aviso: Dictionary = alertas_lesion[i]
			var tiempo: float = aviso.fin-tiempo_visual
			var tinte: Color = Silueta.COLORES[aviso.grado]
			var w: float = theme.default_font.get_string_size(aviso.texto,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x+24
			var otro_x: float = pantalla(cuerpos[1-i].position).x
			var dir: float = -1 if pie.x<otro_x or (pie.x==otro_x and i==0) else 1
			var punto: Vector2 = Vector2(clampf(pie.x+dir*(w/2+8)-w/2,8,size.x-w-8),maxf(108,pie.y-altura-20+tiempo*13))
			if siluetas[0].button_pressed: punto.x = maxf(396,punto.x)
			if siluetas[1].button_pressed: punto.x = minf(size.x-396-w,punto.x)
			frontal.draw_rect(Rect2(punto-Vector2(0,20),Vector2(w,29)),Color("241710f5"))
			frontal.draw_rect(Rect2(punto+Vector2(0,7),Vector2(w,2)),tinte)
			frontal.draw_string(theme.default_font,punto,aviso.texto,HORIZONTAL_ALIGNMENT_CENTER,w,18,tinte.lightened(0.25))
		if recibe:
			var at: Vector2 = Vector2(pie.x-160,pie.y-134+restante*64)
			frontal.draw_string_outline(theme.default_font,at,golpe,HORIZONTAL_ALIGNMENT_CENTER,320,20,5,Color("241710"))
			frontal.draw_string(theme.default_font,at,golpe,HORIZONTAL_ALIGNMENT_CENTER,320,20,tono_golpe)
	for fx: Dictionary in efectos:
		var t: float = fx.t
		var pos: Vector2 = pantalla(mundo(fx.pos+fx.v*t+Vector2(0,280*t*t)))
		var alfa: float = 1.0-t/0.38
		if fx.polvo:
			frontal.draw_rect(Rect2(pos.round(),Vector2.ONE*(1+floorf(t*6))),Color(0.92,0.75,0.48,alfa))
		else:
			var color: Color=[Color("ffcc83"),Color("ad3230"),Color("c77342"),Color("ffecac")][fx.tipo]
			var largo: float=[0.042,0.034,0.012,0.03][fx.tipo]
			frontal.draw_line(pos,pos-fx.v*largo,Color(color,alfa*Ajustes.intensidad("destellos")),2)
			if fx.tipo==0 or fx.tipo==3: frontal.draw_rect(Rect2(pos.round(),Vector2(2,2)),Color(1,1,0.9,alfa*Ajustes.intensidad("destellos")))
	if resultado != "":
		var ancho_final: float = minf(size.x-32,maxf(680,theme.default_font.get_string_size(remate,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x+36))
		ancho_final = minf(size.x-32,maxf(ancho_final,theme.default_font.get_string_size(resultado,HORIZONTAL_ALIGNMENT_LEFT,-1,19).x+36))
		frontal.draw_rect(Rect2(centro-ancho_final/2,86,ancho_final,80),Color("241710"))
		rotulo(centro,119,resultado,19)
		frontal.draw_string(theme.default_font,Vector2(centro-ancho_final/2,149),remate,HORIZONTAL_ALIGNMENT_CENTER,ancho_final,18,tono_golpe.lightened(0.32))
	for j: int in destellos.size():
		var fx: Dictionary = destellos[j]
		var t: float = fx.tiempo
		var pie: Vector2 = pantalla(cuerpos[0].position)
		var oro: Color = fx.tono
		oro.a = clampf((1.45-t)*3,0,1)
		if t < 0.5:
			frontal.draw_arc(pie-Vector2(0,40),26+t*84,0,TAU,56,Color(oro,(1.0-t*2)*Ajustes.intensidad("destellos")),6,true)
		var x: float = clampf(pie.x,160,size.x-160)
		var y: float = maxf(160,pie.y-125-t*32)+j*34
		frontal.draw_rect(Rect2(x-154,y-25,308,33),Color(0.14,0.09,0.06,0.88*oro.a))
		frontal.draw_string(theme.default_font,Vector2(x-154,y),fx.nombre,HORIZONTAL_ALIGNMENT_CENTER,308,21,oro)


