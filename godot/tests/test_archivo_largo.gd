extends SceneTree

const B=preload("res://scripts/core/memorial.gd")
const M=B.M
const E=preload("res://scripts/core/equipamiento.gd")
const R=preload("res://scripts/core/retiro.gd")

func _initialize() -> void:
	create_timer(60).timeout.connect(quit.bind(1))
	probar.call_deferred()

func probar() -> void:
	var s: Variant=root.get_node("GameState")
	var perfil: String="archivo_%d"%Time.get_ticks_usec()
	assert(s.nueva(perfil,preload("res://tests/plantilla.gd").DUELO))
	var e: M.Equipo=s.equipo
	e.literas=3
	s.datos.dia=201
	var g: M.Gladiador=e.gladiadores[0]
	var uid: String=g.uid
	var alumno: M.Gladiador=e.gladiadores[1]
	alumno.nombre=g.nombre
	g.combates_totales=50
	g.carrera.prestigio=90
	g.carrera.actas=[[2,"Primer duelo"]]
	g.weapon=M.Weapon.new({"nombre":"Hacha de Pompeya"})
	g.izquierda=M.Weapon.new({"nombre":"Hacha de Pompeya"})
	assert(R.solicitar(g,201,0))
	assert(s.guardar() and s.cargar(perfil))
	assert(s.equipo.gladiadores[0].carrera.solicitud.dia==201)
	assert(s.decidir_rudis(uid,"doctore") and not s.decidir_rudis(uid,"doctore"))
	assert(s.datos.personal.doctore.uid==uid and s.datos.inventario["13"]==2)
	e=s.equipo
	alumno=e.gladiadores[0]
	alumno.arbol_talentos={"agilidad":1,"tecnica":1}
	assert(s.jornada.formacion.iniciar(alumno,0))
	for paso: int in 3:
		s.datos.evento_pendiente=-1
		assert(s.cerrar_dia(false) and s.cargar(perfil))
	e=s.equipo
	alumno=e.gladiadores[0]
	assert(alumno.carrera.maestros.has(uid))
	for i: int in 500:
		e.retirados.append({"nombre":g.nombre,"id_gladiador":"GLD-%06d"%(i+3),"retiro_dia":120,"motivo_retiro":"libertad","carrera":{"ingreso":1,"libertad":120,"actas":[[i+1,"Hito %d"%i]]}})
	var viejo: Dictionary=e.serializar()
	viejo.erase("siguiente_id")
	viejo.gladiadores[0].erase("id_gladiador")
	var migrado: M.Equipo=root.get_node("SaveManager").desde_json(JSON.stringify(viejo))
	assert(migrado.gladiadores[0].uid=="GLD-000503")
	assert(migrado.retirados[0].id_gladiador==uid)
	var inicio: int=Time.get_ticks_msec()
	var base: int=0
	for paso: int in 5:
		assert(s.guardar() and s.cargar(perfil))
		var bytes: int=FileAccess.get_file_as_bytes(root.get_node("SaveManager").ruta(perfil)).size()
		if paso==1: base=bytes
		if paso>1: assert(bytes==base)
		assert(s.datos.inventario["13"]==2 and s.datos.reservas["13"].size()==2)
		assert(s.datos.personal.doctore.uid==uid and s.equipo.gladiadores[0].uid==alumno.uid and uid!=alumno.uid)
		var b: B=B.new(s.equipo)
		assert(b.total==501 and b.discipulos[uid].size()==1 and b.salas[3].size()==1)
		for i: int in 500:
			var f: Dictionary=s.equipo.retirados[i+1]
			assert(f.id_gladiador=="GLD-%06d"%(i+3) and f.carrera.actas.size()==1 and f.carrera.actas[0][1]=="Hito %d"%i)
	print("OK archivo de 501 retirados, maestro homónimo, cinco recargas · ",base," bytes · ",Time.get_ticks_msec()-inicio," ms")
	assert(DirAccess.remove_absolute(root.get_node("SaveManager").ruta(perfil))==OK)
	quit()
