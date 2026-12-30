extends SceneTree
func _initialize() -> void:
	var f: FileAccess=FileAccess.open("res://build/windows/Godot.txt",FileAccess.WRITE)
	if not f:
		quit(1)
		return
	f.store_line(Engine.get_license_text())
	for parte: Dictionary in Engine.get_copyright_info():
		f.store_line(parte.name)
		for modulo: Dictionary in parte.parts:
			f.store_line(str(modulo.copyright))
			f.store_line(str(modulo.license))
	var licencias: Dictionary=Engine.get_license_info()
	for nombre: String in licencias:
		f.store_line(nombre+"\n"+licencias[nombre])
	f.close()
	quit()
