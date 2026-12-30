extends SceneTree

const E = preload("res://scripts/core/equipamiento.gd")
const M = preload("res://scripts/core/models.gd")

func _initialize() -> void:
	create_timer(15).timeout.connect(quit.bind(1))
	probar.call_deferred()

func probar() -> void:
	assert(E.C.ITEMS.size()==105 and E.DATOS.size()==105)
	assert(E.C.ITEMS.filter(func(item: Array) -> bool: return item[2]>0).size()==100)
	var s: Variant = root.get_node("GameState")
	var perfil: String = "arsenal_%d" % Time.get_ticks_usec()
	assert(s.nueva(perfil,preload("res://tests/plantilla.gd").DUELO))
	s.equipo.dinero = 5000
	assert(not s.comerciar(E.C.ITEMS[79],false))
	s.datos.facilities = {"herrero_nivel":4}
	var g: M.Gladiador = s.equipo.gladiadores[0]
	var base: float = g.defensa_total()
	var peso: float = g.peso_total()
	var hp: int = g.extra_hp()
	for i: int in range(39,101):
		var id: String = str(i)
		assert(E.C.ITEMS[i-1][3]==E.DATOS[id].tier and E.Arsenal.modelo(id).material!="sin_especificar")
		assert(E.lateral(id)==(i>=69 and i<=92))
	for id: String in ["80","92"]:
		var item: Array = E.C.ITEMS[int(id)-1]
		assert(s.comerciar(item,false))
		E.aplicar(s.datos,g,id)
		assert(E.aplicar(s.datos,g,id,false,true)=="Sin existencias")
		assert(s.comerciar(item,false))
		E.aplicar(s.datos,g,id,false,true)
	assert(g.defensa_total()==base and is_equal_approx(g.peso_total(),peso+9.4))
	assert(g.extra_hp()==hp+60)
	assert(s.guardar() and s.cargar(perfil))
	g = s.equipo.gladiadores[0]
	assert(g.defensa_total()==base and g.brazo_der.defense==9 and g.pierna_izq.defense==9)
	E.aplicar(s.datos,g,"80",true,true)
	assert(g.brazo_der and not g.brazo_izq and s.datos.inventario["80"]==1)
	assert(g.defensa_total()==base)
	assert(E.clases("41")==["Retiarius"] and E.clases("54")==["Thraex"])
	assert(E.clases("59")==["Hoplomachus"] and E.clases("67")==["Murmillo","Secutor"])
	assert(DirAccess.remove_absolute(root.get_node("SaveManager").ruta(perfil))==OK)
	print("OK 100 objetos, Herrero, compras por lado, carga, DEF y persistencia")
	quit()
