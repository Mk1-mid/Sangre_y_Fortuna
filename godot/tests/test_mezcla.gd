extends SceneTree

func _initialize() -> void:
	probar.call_deferred()

func probar() -> void:
	create_timer(15).timeout.connect(quit.bind(1))
	var a: Variant = root.get_node("AudioManager")
	a.archivo = "user://mezcla_%d.cfg"%Time.get_ticks_usec()
	a.reproducir = true
	a.silencio = false
	a.volumen = 100
	a.niveles["Música"] = 27
	a.guardar()
	a.niveles["Música"] = 99
	a.leer()
	assert(a.niveles["Música"]==27)
	DirAccess.remove_absolute(a.archivo)
	for k: String in a.niveles:
		assert(AudioServer.get_bus_index(k)>0)
		a.niveles[k] = 100
	a.aplicar()
	assert(a.choque("36")=="madera" and a.choque("100")=="bloqueo")
	for sala: String in ["villa","hospital","barracas","atrio","arena"]:
		a.ambiente(sala)
		assert(a.fondo.playing and a.fondo.bus==&"Ambiente")
	assert(a.musica.bus==&"Música")
	var registro: AudioEffectCapture = AudioEffectCapture.new()
	registro.buffer_length = 2
	AudioServer.add_bus_effect(0,registro)
	var salida: AudioEffectAmplify = AudioEffectAmplify.new()
	salida.volume_db = -80
	AudioServer.add_bus_effect(0,salida)
	for ronda: int in 10:
		for sonido: String in ["punta","corte","mazazo","bloqueo","critico","ruptura","lesion","remate"]:
			a.efecto(sonido)
		var voces: int = 0
		for canal: AudioStreamPlayer in a.efectos.values():
			if canal.playing: voces+=1
		assert(voces<=6)
		await create_timer(0.1).timeout
	assert(a.ultimo.has("remate"))
	var pico: float = 0
	for muestra: Vector2 in registro.get_buffer(registro.get_frames_available()):
		pico = maxf(pico,maxf(absf(muestra.x),absf(muestra.y)))
	AudioServer.remove_bus_effect(0,AudioServer.get_bus_effect_count(0)-1)
	AudioServer.remove_bus_effect(0,AudioServer.get_bus_effect_count(0)-1)
	if pico==0:
		# Dummy no procesa el mezclador. Sumar seis voces PCM alineadas.
		var suma: PackedFloat32Array = PackedFloat32Array()
		suma.resize(16000)
		for sonido: String in ["corte","punta","mazazo","critico","lesion","remate"]:
			var voz: AudioStreamPlayer = a.efectos[sonido]
			var datos: PackedByteArray = voz.stream.data
			for j: int in datos.size()>>1:
				suma[j] += datos.decode_s16(j*2)/32768.0*db_to_linear(voz.volume_db)
		for v: float in suma: pico = maxf(pico,absf(v))
		print("Mezcla PCM sin dispositivo")
	assert(pico>0)
	assert(pico<1)
	a.detener()
	await create_timer(0.2).timeout
	print("OK F2.5 · canales, preferencias y ráfaga · pico ",pico)
	quit(0)
