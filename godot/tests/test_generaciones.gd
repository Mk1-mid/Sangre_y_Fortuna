extends "res://tests/test_economia_medica.gd"

const B=preload("res://scripts/core/memorial.gd")
var completos: bool="--generaciones" in OS.get_cmdline_user_args()

func existencias(s: Variant) -> Dictionary:
	var total: Dictionary={}
	for k: String in s.datos.get("inventario",{}):
		var cantidad: float=s.datos.inventario[k]
		assert(cantidad==floorf(cantidad) and cantidad>=0)
		total[k]=int(cantidad)
	for g: M.Gladiador in s.equipo.gladiadores:
		for lado: String in ["weapon","izquierda","escudo","casco","armor","brazo_der","brazo_izq","pierna_der","pierna_izq"]:
			var pieza: Variant=g.get(lado)
			if pieza:
				var id: String=E.id_de(pieza.nombre)
				assert(not id.is_empty())
				total[id]=int(total.get(id,0))+1
	return total

func comprobar(c: Dictionary) -> void:
	var s: Variant=c.s
	var vistos: Dictionary={}
	var peleas: int=0
	var ganadas: int=0
	var placas: Array=s.equipo.retirados.duplicate()
	for g: M.Gladiador in s.equipo.gladiadores: placas.append(g.serializar())
	for f: Dictionary in placas:
		var uid: String=f.id_gladiador
		assert(not uid.is_empty() and not vistos.has(uid))
		vistos[uid]=f.nombre
		if c.ids.has(uid): assert(c.ids[uid]==f.nombre)
		peleas+=int(f.combates_totales)
		ganadas+=int(f.combates_ganados)
		var anteriores: Dictionary={}
		for h: Array in f.carrera.get("actas",[]):
			var clave: String=str(h)
			assert(not anteriores.has(clave))
			anteriores[clave]=true
	for uid: String in c.ids: assert(vistos.has(uid))
	c.ids=vistos
	assert(peleas==c.combates and ganadas==c.victorias)
	for id: String in E.R.EFECTOS:
		var n: int=s.datos.get("inventario",{}).get(id,0)
		for g: M.Gladiador in s.equipo.gladiadores:
			for w: M.Weapon in [g.weapon,g.izquierda]:
				if w and E.id_de(w.nombre)==id: n+=1
		assert(n<=1)

func guardar_y_leer(c: Dictionary) -> int:
	var s: Variant=c.s
	var piezas: Dictionary=existencias(s)
	var antes: String=JSON.stringify([s.equipo.dinero,s.datos.get("inventario",{}),s.datos.get("corona",{}),s.equipo.retirados.size()])
	var escuela: String=s.perfil
	s.perfil=c.archivo
	assert(s.persistir() and s.cargar(s.perfil))
	s.perfil=escuela
	if existencias(s)!=piezas:
		push_error("Cambio en inventario %s -> %s"%[piezas,existencias(s)])
		quit(1)
		return 0
	var despues: String=JSON.stringify([s.equipo.dinero,s.datos.get("inventario",{}),s.datos.get("corona",{}),s.equipo.retirados.size()])
	assert(JSON.stringify(JSON.parse_string(antes))==JSON.stringify(JSON.parse_string(despues)))
	comprobar(c)
	return FileAccess.get_file_as_bytes(root.get_node("SaveManager").ruta(c.archivo)).size()

func probar() -> void:
	print("MEM INICIO ",OS.get_static_memory_usage())
	var partidas: Array[Dictionary]=[]
	for i: int in 3:
		var c: Dictionary=iniciar(3,i)
		c.s.perfil="Generaciones"+str(i)
		c.archivo="f110_%d_%d"%[Time.get_ticks_usec(),i]
		c.merge({"roma":true,"tope":[2,4,10][i],"estrella":i==1,"ids":{},"rudis":0,"primera":0,"sucesion":0})
		for g: M.Gladiador in c.s.equipo.gladiadores: M.Equipo.Identidad.ingreso(c.s.equipo,g,1,0)
		partidas.append(c)
	var fin: int=730 if completos else 4
	if "--agresiva" in OS.get_cmdline_user_args():
		fin=365 if "--semanal" in OS.get_cmdline_user_args() else 450
	for dia: int in range(1,fin+1):
		var motores: Dictionary={}
		for c: Dictionary in partidas:
			var s: Variant=c.s
			seed(381000+c.serie*1000+dia)
			evento(c)
			for g: M.Gladiador in s.equipo.gladiadores:
				if not g.carrera.has("solicitud") or not g.libre(): continue
				var uid: String=g.uid
				if not c.primera:
					c.primera=dia
					guardar_y_leer(c)
				var antes: Dictionary=existencias(s)
				assert(s.decidir_rudis(uid,"doctore" if c.rudis==0 else "libertad"))
				assert(antes==existencias(s) and not s.decidir_rudis(uid,"libertad"),"Inventario tras retiro %s -> %s"%[antes,existencias(s)])
				c.rudis+=1
				break
			var m: Motor=preparar(c,dia)
			if m: motores[m]=c
		for paso: int in 7200:
			if motores.is_empty(): break
			await physics_frame
			for m: Motor in motores.keys():
				seed(38000000+motores[m].serie*10000000+dia*8000+paso)
				m.avanzar(1.0/60)
				if m.duelo.terminado():
					motores.erase(m)
					m.free()
		assert(motores.is_empty())
		for c: Dictionary in partidas:
			cerrar(c,dia)
			var s: Variant=c.s
			if s.Campana.pendiente(s.datos):
				guardar_y_leer(c)
				assert(s.continuar_era("sucesion","Lucio"))
				guardar_y_leer(c)
				c.sucesion=dia
			if dia%25==0: comprobar(c)
			if dia in [100,365,fin]:
				var tam: int=guardar_y_leer(c)
				var b: B=B.new(s.equipo)
				assert(b.total==c.rudis+c.muertes and s.equipo.retirados.size()==c.rudis)
				print("BAL ",[dia,c.tope,c.combates,c.victorias,c.oro,c.deuda,c.hambre,c.primera,c.rudis,c.muertes,b.total,c.sucesion,c.max_paron,tam,OS.get_static_memory_usage(),Performance.get_monitor(Performance.OBJECT_NODE_COUNT)])
		if dia%50==0: print("Jornada ",dia)
	for c: Dictionary in partidas:
		assert(c.bloqueos==0)
		assert(DirAccess.remove_absolute(root.get_node("SaveManager").ruta(c.archivo))==OK)
		c.s.free()
		c.clear()
	await process_frame
	print("MEM FIN ",OS.get_static_memory_usage())
	print("OK tres generaciones de ",fin," días")
	quit()
