extends Node

const RUTA: String = "res://assets/audio/"
const EFECTOS: Array[String] = ["golpe","bloqueo","chispas","compra","dia"]
const Sonidos = preload("res://scripts/autoload/sonidos.gd")
const Catalogo = preload("res://scripts/core/armamento.gd")
var niveles: Dictionary = {"Música":80,"SFX":90,"Ambiente":75}
var fondo: AudioStreamPlayer = AudioStreamPlayer.new()
var sala: String = ""
var transicion: Tween
var ola: Tween
var ultimo: Dictionary = {}
var archivo: String = "user://audio.cfg"
var volumen: int = 65
var silencio: bool = false
var contexto: String = ""
var reproducir: bool = DisplayServer.get_name()!="headless"
var musica: AudioStreamPlayer = AudioStreamPlayer.new()
var efectos: Dictionary = {}
var pendiente: Timer = Timer.new()

func _ready() -> void:
	for nombre: String in niveles:
		if AudioServer.get_bus_index(nombre)<0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count-1,nombre)
	if AudioServer.get_bus_effect_count(0)==0:
		var techo: AudioEffectHardLimiter = AudioEffectHardLimiter.new()
		techo.ceiling_db = -1.5
		AudioServer.add_bus_effect(0,techo)
	add_child(fondo)
	fondo.bus = &"Ambiente"
	fondo.volume_db = -20
	get_tree().node_added.connect(conectar)
	add_child(pendiente)
	pendiente.one_shot = true
	pendiente.timeout.connect(guardar)
	add_child(musica)
	musica.bus = &"Música"
	musica.finished.connect(repetir)
	for clave: String in Array(EFECTOS)+Sonidos.PERFIL.keys():
		var canal: AudioStreamPlayer = AudioStreamPlayer.new()
		canal.stream = pista(clave)
		canal.bus = &"SFX"
		canal.volume_db = -23 if clave in ["clic","papel"] else -15
		add_child(canal)
		efectos[clave] = canal
	leer()

func pista(clave: String) -> AudioStream:
	for extension: String in [".ogg",".wav"]:
		var ruta: String = RUTA+clave+extension
		if ResourceLoader.exists(ruta): return load(ruta) as AudioStream
	return Sonidos.crear(clave) if Sonidos.PERFIL.has(clave) else null

func leer() -> void:
	var cfg: ConfigFile = ConfigFile.new()
	if cfg.load(archivo)==OK:
		volumen = clampi(int(cfg.get_value("audio","volumen",65)),0,100)
		for k: String in niveles:
			niveles[k] = clampi(int(cfg.get_value("audio",k,niveles[k])),0,100)
		silencio = cfg.get_value("audio","silencio",false)
	aplicar()

func guardar() -> void:
	pendiente.stop()
	var cfg: ConfigFile = ConfigFile.new()
	cfg.set_value("audio","volumen",volumen)
	cfg.set_value("audio","silencio",silencio)
	for k: String in niveles: cfg.set_value("audio",k,niveles[k])
	if cfg.save(archivo)!=OK: push_warning("No se pudo guardar el volumen")

func aplicar() -> void:
	for k: String in ["Master","Música","Ambiente","SFX"]:
		var v: int = volumen if k=="Master" else niveles[k]
		var idx: int = AudioServer.get_bus_index(k)
		AudioServer.set_bus_volume_db(idx,linear_to_db(maxf(0.0001,v/100.0)))
		AudioServer.set_bus_mute(idx,v==0 or (k=="Master" and silencio))
	musica.stream_paused = silencio or volumen==0
	for canal: AudioStreamPlayer in efectos.values():
		if silencio or volumen==0: canal.stop()

func ambiente(clave: String) -> void:
	if sala!=clave or not fondo.playing:
		sala = clave
		if ola: ola.kill()
		fondo.volume_db = -20
		if reproducir:
			fondo.stream = Sonidos.crear(clave)
			fondo.play()
	var pista_actual: String = "arena" if clave=="arena" else "villa"
	if contexto==pista_actual and musica.playing: return
	contexto = pista_actual
	if transicion: transicion.kill()
	var anterior: AudioStreamPlayer = get_node_or_null("Anterior") as AudioStreamPlayer
	if anterior: anterior.free()
	transicion = create_tween().set_parallel()
	if musica.playing:
		anterior = AudioStreamPlayer.new()
		anterior.name = "Anterior"
		add_child(anterior)
		anterior.bus = musica.bus
		anterior.stream = musica.stream
		anterior.volume_db = musica.volume_db
		anterior.play(musica.get_playback_position())
		transicion.tween_property(anterior,"volume_db",-55,0.85)
		transicion.tween_callback(anterior.queue_free).set_delay(0.86)
	musica.stream = pista(contexto)
	musica.volume_db = -40
	repetir()
	aplicar()
	transicion.parallel().tween_property(musica,"volume_db",-11,0.85)

func repetir() -> void:
	if reproducir and musica.stream: musica.play()

func efecto(clave: String) -> void:
	if not reproducir or silencio or volumen==0 or not efectos.has(clave): return
	var canal: AudioStreamPlayer = efectos[clave]
	var ahora: int = Time.get_ticks_msec()
	if ahora-ultimo.get(clave,-1000)<85: return
	var voces: int = 0
	var menor: AudioStreamPlayer
	for k: String in efectos:
		var voz: AudioStreamPlayer = efectos[k]
		if voz.playing and voz!=canal:
			voces += 1
			if k in ["clic","papel","chispas","golpe","punta","corte","mazazo","bloqueo","madera"]: menor = voz
	if voces>=6:
		if menor==null and clave=="remate":
			for voz: AudioStreamPlayer in efectos.values():
				if voz.playing:
					menor = voz
					break
		if menor==null or clave in ["clic","papel"]: return
		menor.stop()
	ultimo[clave] = ahora
	if canal.stream:
		if clave in ["bloqueo","madera","corte","mazazo","punta","clic","papel"]:
			canal.pitch_scale = 0.96+float(ahora%9)*0.01
		canal.play()
	if sala=="arena" and clave in ["remate","lesion","critico"]:
		if clave!="remate" and ahora-ultimo.get("remate",-3000)<1800: return
		if ola: ola.kill()
		ola = create_tween()
		ola.tween_property(fondo,"volume_db",-6.0 if clave=="remate" else -10.0,0.18)
		ola.tween_property(fondo,"volume_db",-20.0,2.1 if clave=="remate" else 1.1)

func choque(id: String) -> String:
	var pieza: Resource = Catalogo.modelo(id)
	return "madera" if pieza and pieza.material in ["madera","mimbre","cuero"] else "bloqueo"

func conectar(nodo: Node) -> void:
	if nodo is Button and not nodo.pressed.is_connected(pulsar.bind(nodo)):
		nodo.pressed.connect(pulsar.bind(nodo))

func pulsar(b: Button) -> void:
	efecto("papel" if b is OptionButton or b.toggle_mode else "clic")

func detener() -> void:
	if transicion: transicion.kill()
	if has_node("Anterior"): get_node("Anterior").queue_free()
	fondo.stop()
	musica.stop()
	for canal: AudioStreamPlayer in efectos.values():
		canal.stop()

func controles(panel: VBoxContainer) -> void:
	var nivel: Label = Label.new()
	nivel.text = "Master   %d%%" % volumen
	nivel.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nivel.add_theme_color_override("font_color",Color("e8d8b5"))
	panel.add_child(nivel)
	var barra: HSlider = HSlider.new()
	barra.custom_minimum_size = Vector2(340,56)
	barra.value = volumen
	barra.value_changed.connect(func(valor: float) -> void:
		volumen = int(valor)
		nivel.text = "Master   %d%%" % volumen
		aplicar()
		pendiente.start(0.25))
	barra.drag_ended.connect(func(_cambio: bool) -> void: guardar())
	panel.add_child(barra)
	var mute: Button = Button.new()
	mute.toggle_mode = true
	mute.button_pressed = silencio
	mute.text = "Activar sonido" if silencio else "Silenciar"
	mute.custom_minimum_size.y = 56
	mute.toggled.connect(func(valor: bool) -> void:
		silencio = valor
		mute.text = "Activar sonido" if valor else "Silenciar"
		aplicar()
		guardar())
	panel.add_child(mute)
	for k: String in niveles:
		var fila: HBoxContainer = HBoxContainer.new()
		panel.add_child(fila)
		var titulo: Label = Label.new()
		titulo.custom_minimum_size.x = 160
		titulo.text = "%s  %d%%" % [k,niveles[k]]
		fila.add_child(titulo)
		var ajuste: HSlider = HSlider.new()
		ajuste.custom_minimum_size.y = 56
		ajuste.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ajuste.value = niveles[k]
		fila.add_child(ajuste)
		ajuste.value_changed.connect(func(v: float) -> void:
			niveles[k] = int(v)
			titulo.text = "%s  %d%%" % [k,int(v)]
			aplicar()
			pendiente.start(0.25))

func _exit_tree() -> void:
	if not pendiente.is_stopped(): guardar()
	detener()
	Sonidos.cache.clear()
