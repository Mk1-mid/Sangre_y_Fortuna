extends Node

const Models = preload("res://scripts/core/models.gd")
var demo: bool=OS.has_feature("demo") or "--demo" in OS.get_cmdline_user_args()
var DIRECTORIO: String="user://data/demo" if demo else "user://data/saves"

func fin_demo(dia: int) -> bool:
	return demo and dia>10

func ruta(usuario: String) -> String:
	if not usuario.is_valid_filename() or usuario.strip_edges().is_empty():
		return ""
	return DIRECTORIO.path_join("save_%s.json" % usuario)

func guardar_equipo_partida(usuario: String, equipo: Models.Equipo) -> Error:
	var destino: String = ruta(usuario)
	if destino.is_empty() or equipo == null:
		return ERR_INVALID_PARAMETER
	var error: Error = DirAccess.make_dir_recursive_absolute(DIRECTORIO)
	if error != OK:
		return error
	var temporal: String = destino + ".tmp"
	var archivo: FileAccess = FileAccess.open(temporal, FileAccess.WRITE)
	if archivo == null:
		return FileAccess.get_open_error()
	var escrito: bool = archivo.store_string(JSON.stringify(equipo.serializar(), "    ", false, true))
	archivo.flush()
	error = archivo.get_error()
	archivo.close()
	if not escrito or error != OK:
		return ERR_FILE_CANT_WRITE
	return DirAccess.rename_absolute(temporal, destino)

func cargar_equipo_partida(usuario: String) -> Models.Equipo:
	var origen: String = ruta(usuario)
	if origen.is_empty() or not FileAccess.file_exists(origen):
		return null
	return desde_json(FileAccess.get_file_as_string(origen))

func _compatible(datos: Dictionary, plantilla: Dictionary) -> bool:
	for clave: String in plantilla:
		if not datos.has(clave) or plantilla[clave] == null:
			continue
		var valor: Variant = datos[clave]
		if typeof(plantilla[clave]) in [TYPE_INT, TYPE_FLOAT]:
			if not (valor is int or valor is float) or not is_finite(valor):
				return false
			if plantilla[clave] is int and valor != floorf(valor):
				return false
		elif typeof(valor) != typeof(plantilla[clave]):
			return false
	return true

func desde_json(texto: String) -> Models.Equipo:
	var json: JSON = JSON.new()
	if json.parse(texto) != OK or not json.data is Dictionary:
		return null
	var datos: Dictionary = json.data
	if not datos.has_all(["dinero", "literas", "espacios_totales", "gladiadores"]):
		return null
	if not _compatible(datos, Models.Equipo.new().serializar()):
		return null
	var base: Dictionary = Models.Gladiador.new().serializar()
	var objetos: Dictionary = {"weapon": Models.Weapon.new().serializar(), "armor": Models.Armor.new().serializar()}
	objetos.casco = objetos.armor
	objetos.escudo = objetos.armor
	objetos.izquierda = objetos.weapon
	for lado: String in Models.Gladiador.EXTREMIDADES:
		objetos[lado] = objetos.armor
	for g: Variant in datos.gladiadores:
		if not g is Dictionary or not g.has_all(["nombre", "tipo", "nivel", "xp", "hp", "hp_actual", "attack", "defense"]):
			return null
		if not _compatible(g, base) or g.nivel < 1:
			return null
		for clave: String in objetos:
			var item: Variant = g.get(clave)
			if item != null and (not item is Dictionary or not item.has("nombre") or not _compatible(item, objetos[clave])):
				return null
	return Models.Equipo.new(datos)
