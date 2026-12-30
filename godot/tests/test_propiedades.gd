extends SceneTree

const R = preload("res://scripts/core/propiedades_arma.gd")
const M = preload("res://scripts/core/models.gd")
const D = preload("res://scripts/core/duelo.gd")
const Motor = preload("res://scripts/combat/combat_manager.gd")

func _initialize() -> void:
	create_timer(90).timeout.connect(quit.bind(1))
	probar.call_deferred()

func probar() -> void:
	seed(3053)
	var series: int = 0
	for id: String in R.E.DATOS:
		if R.tasa(id)<=0: continue
		var guardia: bool = R.E.DATOS[id].arquetipo in ["sica","falx"]
		for izq: bool in [false,true]:
			if izq and R.E.Arsenal.dos_manos(id): continue
			var exitos: int = 0
			for n: int in 20000:
				if R.activar(id,izq,guardia,true)!="": exitos+=1
			var observado: float = exitos/20000.0
			assert(absf(observado-R.tasa(id,izq))<0.015,id)
			assert(R.activar(id,izq,not guardia,true)=="")
			series+=1
			if not izq: print(id,"  ",observado)
	assert(series>20 and R.gancho("53")==0.4)
	for id: String in ["53","54","67","68","13","42"]:
		var g: M.Gladiador = M.Gladiador.new({"tipo":R.E.clases(id)[0]})
		var inv: Dictionary = {"inventario":{}}
		inv.inventario[id] = 1
		R.E.aplicar(inv,g,id)
		var m: Motor = Motor.new()
		root.add_child(m)
		var d: D = D.new(g,0,0,0)
		m.iniciar(d,Rect2(0,0,1160,400))
		d.actores[1][6] = 0
		var a: Motor.F = m.luchadores[0]
		var b: Motor.F = m.luchadores[1]
		var efecto: String = R.EFECTOS[g.weapon.arquetipo]
		var activada: bool = false
		for intento: int in 300:
			a.ia.cargas = 0
			if id in ["53","54"]: b.maquina.cambiar(Motor.F.Estado.GUARDIA,1)
			d.vida[1] = 1000
			m.contacto(a,b,false)
			activada = d.vida[1]<1000 if id=="53" else b.estados.tiene(efecto)
			if activada: break
		assert(activada,id)
		m.free()
	for id: String in R.LANZAS:
		var h: M.Gladiador = M.Gladiador.new({"tipo":"Hoplomachus"})
		var bolsa: Dictionary = {"inventario":{}}
		bolsa.inventario[id] = 1
		R.E.aplicar(bolsa,h,id)
		var motor: Motor = Motor.new()
		root.add_child(motor)
		motor.iniciar(D.new(h,0,0,0),Rect2(0,0,1160,400))
		var esperado: float = R.LANZAS[id][0]*(1.05 if R.E.versatil(h) else 1.0)
		assert(is_equal_approx(motor.luchadores[0].alcance,esperado))
		motor.free()
	var s: Variant = root.get_node("GameState")
	var perfil: String = "comparar_%d" % Time.get_ticks_usec()
	assert(s.nueva(perfil,preload("res://tests/plantilla.gd").DUELO))
	var antes: String = JSON.stringify(s.equipo.serializar())
	var hub: Variant = load("res://scenes/ui/main_hub.tscn").instantiate()
	root.add_child(hub)
	for ancho: int in [1280,1600]:
		root.size = Vector2i(ancho,720)
		root.content_scale_size = root.size
		hub.mostrar(1,0)
		hub.familias[0] = 4
		assert(hub.coincide("53") and not hub.coincide("55"))
		hub.familias[0] = 0
		hub.comparar("13")
		await process_frame
		await process_frame
		assert(hub.centro.get_combined_minimum_size().x<=ancho-32)
		hub.mostrar(1,1)
		hub.comparar("92")
		await process_frame
		await process_frame
		assert(hub.centro.get_combined_minimum_size().x<=ancho-32)
	assert(antes==JSON.stringify(s.equipo.serializar()))
	assert(DirAccess.remove_absolute(root.get_node("SaveManager").ruta(perfil))==OK)
	print("OK ",series*20000," tiradas, seis lanzas y comparador sin cambios")
	quit()
