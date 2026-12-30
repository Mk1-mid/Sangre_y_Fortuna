extends RefCounted

const AJUSTES: String = "user://ultimo_ludus.cfg"
const GRANO = preload("res://scenes/ui/grano.gdshader")

static func perfiles() -> Array[String]:
	var lista: Array[String] = []
	if DirAccess.dir_exists_absolute(SaveManager.DIRECTORIO):
		for f: String in DirAccess.get_files_at(SaveManager.DIRECTORIO):
			if f.begins_with("save_") and f.ends_with(".json"):
				lista.append(f.trim_prefix("save_").trim_suffix(".json"))
	return lista

static func ultima() -> String:
	var cfg: ConfigFile = ConfigFile.new()
	var lista: Array[String] = perfiles()
	if cfg.load("user://ultima_demo.cfg" if SaveManager.demo else AJUSTES) == OK:
		var nombre: String = cfg.get_value("inicio","perfil","")
		if nombre in lista:
			return nombre
	# Compatibilidad con perfiles anteriores al menú.
	var reciente: String = ""
	var fecha: int = -1
	for perfil: String in lista:
		var tiempo: int = FileAccess.get_modified_time(SaveManager.ruta(perfil))
		if tiempo > fecha:
			fecha = tiempo
			reciente = perfil
	return reciente

static func abrir(nombre: String, crear: bool) -> bool:
	if nombre.is_empty():
		return false
	var ok: bool = GameState.nueva(nombre) if crear else GameState.cargar(nombre)
	if ok: recordar(nombre)
	return ok

static func recordar(nombre: String) -> void:
	var cfg: ConfigFile = ConfigFile.new()
	cfg.set_value("inicio","perfil",nombre)
	if cfg.save("user://ultima_demo.cfg" if SaveManager.demo else AJUSTES) != OK:
		push_warning("No se pudo recordar el último ludus")

static func aparecer(control: Control) -> void:
	control.modulate.a = 0.0
	control.create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT).tween_property(control,"modulate:a",1.0,0.18)

static func tacto(b: Button) -> void:
	b.button_down.connect(func() -> void:
		b.pivot_offset = b.size * 0.5
		b.scale = Vector2.ONE * 0.965
		b.modulate = Color(1.22,1.15,1.05)
	)
	b.button_up.connect(func() -> void:
		b.modulate = Color.WHITE
		b.create_tween().tween_property(b,"scale",Vector2.ONE,0.12)
	)

static func respirar(control: Control, tiempo: float) -> void:
	var ciclo: Tween = control.create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	ciclo.tween_property(control,"self_modulate",Color(1.16,1.1,1.02),tiempo)
	ciclo.tween_property(control,"self_modulate",Color.WHITE,tiempo)

static func grano(panel: Control) -> void:
	var capa: ColorRect = ColorRect.new()
	capa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = GRANO
	capa.material = material
	panel.add_child(capa)
	panel.move_child(capa,0)
	if not panel is Container:
		capa.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

