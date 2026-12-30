extends SceneTree

const M = preload("res://scripts/core/models.gd")
const J = preload("res://scripts/core/jornada.gd")

func _initialize() -> void:
	create_timer(15).timeout.connect(quit.bind(1))
	probar.call_deferred()

func dia(j: J) -> void:
	j.d.evento_pendiente=-1
	j.avanzar()
	j.d.evento_pendiente=-1

func probar() -> void:
	var s: Variant=root.get_node("GameState")
	var perfil: String="auxilio_%d"%Time.get_ticks_usec()
	assert(s.nueva(perfil,preload("res://tests/plantilla.gd").DUELO))
	var j: J=s.jornada
	var g: M.Gladiador=j.e.gladiadores[0]
	var otro: M.Gladiador=j.e.gladiadores[1]
	j.e.raciones=0
	j.e.dinero=34
	g.hp_actual=1
	g.estado="critico"
	g.salud.puntos.torso=80
	g.salud.bajas.torso=4
	assert(not j.auxilio.triaje(g))
	otro.hp_actual=1
	otro.estado="critico"
	j.e.dinero=35
	assert(not j.auxilio.triaje(g))
	j.e.dinero=0
	j.d.facilities.medico_nivel=2
	var hub: Variant=load("res://scenes/ui/main_hub.tscn").instantiate()
	root.add_child(hub)
	for ancho: int in [1280,1600,1920]:
		root.size=Vector2i(ancho,720 if ancho!=1600 else 900)
		root.content_scale_size=root.size
		hub.ver(0,-5)
		await process_frame
		await process_frame
		assert(hub.centro.get_combined_minimum_size().x<=ancho-32)
	var botones: int=0
	for b: Button in hub.centro.find_children("*","Button",true,false):
		if b.text=="Triaje gratis" and not b.disabled: botones+=1
	assert(botones==2)
	hub.free()
	assert(j.auxilio.triaje(g) and not j.auxilio.triaje(otro))
	dia(j)
	assert(g.hp_actual==1+ceili(g.hp*0.15) and g.salud.maximo()==68 and g.hambriento)
	assert(s.guardar() and s.cargar(perfil))
	j=s.jornada
	g=j.e.gladiadores[0]
	otro=j.e.gladiadores[1]
	for i: int in range(4): dia(j)
	assert(g.apto() and g.hp_actual>=g.hp*0.75 and g.salud.maximo()==20 and g.beneficio_medico().is_empty())
	g.hp_actual=1
	g.estado="critico"
	var honra: int=j.e.honra
	assert(j.auxilio.trabajo() and not j.auxilio.trabajo() and j.e.honra==honra-3)
	dia(j)
	assert(j.e.dinero==0)
	dia(j)
	assert(j.e.dinero==40)
	j.e.dinero=0
	assert(j.auxilio.triaje(g))
	var ingresos: int=j.e.oro_ganado_acumulado
	assert(j.auxilio.pedir() and not j.auxilio.pedir() and j.e.dinero==100 and j.e.oro_ganado_acumulado==ingresos)
	assert(s.guardar() and s.cargar(perfil))
	j=s.jornada
	g=j.e.gladiadores[0]
	assert(not j.auxilio.pedir())
	for i: int in range(9): dia(j)
	# Dos días comunitarios y ocho libres. El día de triaje suspendido no cura.
	assert(g.libre() and g.hp_actual==1+10*roundi(g.hp*0.04) and j.e.dinero==100)
	dia(j)
	assert(j.e.dinero==0 and j.auxilio.deuda()==20 and not j.auxilio.pedir())
	j.e.dinero=22
	dia(j)
	assert(j.e.dinero==2 and j.auxilio.deuda()==0)
	j.d.facilities.medico_nivel=1
	j.e.dinero=6335
	assert(j.curar(g) and not j.curar(j.e.gladiadores[1]))
	for precio: int in [400,900,1800,3200]:
		var oro: int=j.e.dinero
		assert(j.hospital.mejorar() and j.e.dinero==oro-precio)
	assert(j.hospital.nivel()==5 and not j.hospital.mejorar())
	j.e.dinero=100
	assert(j.curar(j.e.gladiadores[1]))
	j.d.facilities.medico_nivel=1
	j.d.erase("auxilio")
	assert(s.guardar() and s.cargar(perfil))
	j=s.jornada
	assert(j.hospital.ocupadas()==2 and j.hospital.nivel()==1 and not j.hospital.mejorar())
	dia(j)
	assert(j.hospital.ocupadas()==1)
	dia(j)
	assert(j.hospital.ocupadas()==0)
	assert(DirAccess.remove_absolute(root.get_node("SaveManager").ruta(perfil))==OK)
	print("OK triaje, trabajo, deuda, mejoras y camas heredadas")
	quit()
