extends SceneTree

const M=preload("res://scripts/core/models.gd")
var hub: Variant

func _initialize() -> void:
	create_timer(50).timeout.connect(quit.bind(1))
	probar.call_deferred()

func revisar(nombre: String,ancho: int) -> bool:
	for paso: int in 6: await process_frame
	var escala: float=ancho/1600.0
	assert(root.content_scale_size==Vector2i(1600,900))
	assert(root.size==Vector2i(ancho,ancho*9/16))
	assert(root.get_stretch_transform().get_scale().is_equal_approx(Vector2.ONE*escala))
	assert(hub.centro.get_combined_minimum_size().x<=hub.centro.get_parent().size.x)
	assert(hub.columna.get_child(-1).get_global_rect().end.y<=900)
	for b: Button in hub.find_children("*","Button",true,false):
		if b.is_visible_in_tree():
			assert(b.size.y*escala>=55.99,b.text)
			assert(b.get_global_rect().end.x<=1600.1,b.text)
	if nombre.begins_with("villa"):
		var v: Control=hub.centro.get_node("Villa")
		assert(v.get_global_rect().end.y<=hub.columna.get_child(-1).global_position.y)
		assert(v.size.y>=540)
	elif nombre=="mercado":
		var tabla: GridContainer=hub.centro.find_children("*","GridContainer",true,false)[0]
		var comprar: Button=hub.centro.find_child("CompraComparada",true,false)
		assert(comprar and comprar.text.contains(str(hub.get_node("/root/GameState").precio(hub.C.ITEMS[2],false))))
		assert(tabla.columns==10 and tabla.visible and tabla.get_global_rect().end.y<=hub.columna.get_child(-1).global_position.y)
	if "--captura" in OS.get_cmdline_user_args():
		await create_timer(0.4).timeout
		await RenderingServer.frame_post_draw
		var img: Image=root.get_texture().get_image()
		assert(img.get_size()==root.size)
		assert(img.save_png("res://../docs/capturas/f22a_%s_%d.png"%[nombre,ancho])==OK)
	print("Escala ",escala," ",nombre," ",root.size)

	return true

func probar() -> void:
	var s: Variant=root.get_node("GameState")
	var perfil: String="piloto_%d"%Time.get_ticks_usec()
	assert(s.nueva(perfil,preload("res://tests/plantilla.gd").DUELO))
	for ancho: int in [1600,1280]:
		root.size=Vector2i(ancho,ancho*9/16)
		await process_frame
		var e: M.Equipo=M.Equipo.new({"dinero":980,"literas":3,"espacios_totales":6})
		for par: Array in [["Ferox","Murmillo"],["Velox","Retiarius"],["Cassius","Thraex"]]:
			e.gladiadores.append(M.Gladiador.new({"nombre":par[0],"tipo":par[1]}))
		s.asignar(e,{"dia":18,"puntos_liga":170,"inventario":{"1":1,"13":1}})
		hub=load("res://scenes/ui/main_hub.tscn").instantiate()
		root.add_child(hub)
		assert(await revisar("villa_inicial",ancho))
		e.dinero=24000
		for k: String in ["herrero","herrero","granja","granja","granja","cantera","aserradero"]:
			assert(s.jornada.mejorar(k))
		assert(s.jornada.asignar("granja",e.gladiadores[1],3))
		e.dinero=1260
		var antes: String=JSON.stringify([e.serializar(),s.datos])
		hub.mostrar(0)
		assert(await revisar("villa",ancho))
		hub.mostrar(1,0)
		assert(await revisar("catalogo",ancho))
		hub.comparar("3")
		assert(await revisar("mercado",ancho))
		assert(antes==JSON.stringify([e.serializar(),s.datos]))
		var compra: Button=hub.centro.find_child("CompraComparada",true,false)
		assert(not compra.disabled)
		compra.pressed.emit()
		assert(e.dinero==1110 and s.datos.inventario["3"]==1)
		var clases: OptionButton=hub.centro.find_children("*","OptionButton",true,false)[0]
		clases.item_selected.emit(2)
		assert(hub.filtro=="Retiarius" and hub.comparar_id=="")
		for l: Label in hub.centro.find_children("*","Label",true,false):
			assert(not l.text.contains("Espada Corta"))
		hub.mostrar(0)
		assert(not hub.centro.has_node("CompraComparada"))
		hub.free()
	assert(root.get_node("SaveManager").cargar_equipo_partida(perfil).dinero==1110)
	assert(DirAccess.remove_absolute(root.get_node("SaveManager").ruta(perfil))==OK)
	print("OK Villa y Mercado · escala nativa y 80 % sin alterar el lienzo")
	quit()
