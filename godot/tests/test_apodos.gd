extends SceneTree

const M = preload("res://scripts/core/models.gd")
const A = preload("res://scripts/core/apodos.gd")
const D = preload("res://scripts/core/duelo.gd")
const C = preload("res://scripts/core/carrera.gd")

func _initialize() -> void:
	create_timer(55).timeout.connect(quit.bind(1))
	probar.call_deferred()

func topes() -> void:
	for i: int in 7:
		assert(A.P.rango({"prestigio":A.P.CORTES[i]})==A.P.RANGOS[i])
	var c: Dictionary={"racha":1}
	for n: int in 100: A.P.victoria(c,0,false,false,false)
	assert(c.prestigio==30)
	for n: int in 100: A.P.victoria(c,1,false,false,false)
	assert(c.prestigio==60)
	c.racha=5
	for n: int in 2: A.P.victoria(c,0,true,true,true)
	assert(c.prestigio==72)
	c.racha=10
	for n: int in 2: A.P.victoria(c,1,true,true,true)
	assert(c.prestigio==77)
	A.P.victoria(c,2,false,false,false)
	assert(c.prestigio==80)
	for n: int in 10: A.P.victoria(c,3,false,false,false)
	assert(c.prestigio==100)

func distinciones() -> void:
	var g: M.Gladiador=M.Gladiador.new({"nombre":"Tito","tipo":"Murmillo"})
	g.carrera={"ingreso":1,"fundador_inicial":true}
	g.dominio={"ambidestreza":20,"hacha":20,"daga":20,"martillo":20}
	for n: int in 3: g.salud.expediente.ingresos.append({"tipo":"cirugia","estado":"alta"})
	g.salud.expediente.narrativa.marcas=[{},{},{},{},{}]
	g.salud.historial=[{"gravedad":4}]
	A.evaluar(g,100)
	assert(not g.carrera.apodos.has("fundador") and not g.carrera.apodos.has("operado"))
	for i: int in 100:
		var dual: bool=i<10
		var arma: String="Hacha" if dual else ["Khopesh Egipcio","Falx Dacia","Katana Misteriosa"][i%3]
		g.weapon=M.Weapon.new({"nombre":arma,"arquetipo":"hacha" if dual else "espada_corta","es_historica":not dual})
		g.weapon.cronica.ids_caidos=["GLD-000002"]
		g.izquierda=M.Weapon.new({"nombre":"Hacha","arquetipo":"hacha"}) if dual else null
		var d: D=D.new(g,0,3,0)
		d.vida[1]=0
		d.causa_final="veneno" if i<5 else "sangrado" if i<10 else "golpe"
		d.vida[0]=4 if i<5 else 100
		g.estado="critico" if i<5 else "sano"
		d.manos[0].izquierda=i==20
		d.parte.bloqueos=1
		d.parte.esquivas=1
		d.parte.recibido=96 if i<5 else 0
		d.parte.cortante=i>=10
		d.estados[1].aplicar("ruptura")
		d.parte.aturdidos=1
		C.cerrar(g,d,i+101)
		g.combates_totales+=1
		g.combates_ganados+=1
		A.combate(g,d,i+101)
		if i==8: assert(not g.carrera.apodos.has("hachas") and not g.carrera.apodos.has("mejor"))
		if i==98: assert(not g.carrera.apodos.has("centurion"))
	A.evaluar(g,202)
	for k: String in A.REGLAS: assert(g.carrera.apodos.has(k),k)
	assert(g.carrera.pendientes.size()==30 and A.REGLAS.size()==30)
	var antiguo: M.Gladiador=M.Gladiador.new({"tipo":"Secutor"})
	antiguo.salud.historial=[{"gravedad":4}]
	A.migrar(antiguo,80)
	var regreso: D=D.new(antiguo,0,0,1)
	regreso.vida[1]=0
	C.cerrar(antiguo,regreso,81)
	A.combate(antiguo,regreso,81)
	assert(antiguo.carrera.prestigio==1 and not antiguo.carrera.has("retorno"))
	var viejo: M.Gladiador=M.Gladiador.new({"tipo":"Murmillo","combates_totales":50})
	A.evaluar(viejo,400)
	assert(viejo.carrera.apodos.keys()==["combates"] and A.P.valor(viejo.carrera)==0)
	viejo.salud.historial=[{"gravedad":4}]
	for i: int in 2:
		var duelo: D=D.new(viejo,0,0,1)
		duelo.vida[i]=0
		C.cerrar(viejo,duelo,401+i)
		A.combate(viejo,duelo,401+i)
	assert(not viejo.carrera.apodos.has("retorno") and viejo.carrera.prestigio==3)

func probar() -> void:
	seed(314)
	topes()
	distinciones()
	var s: Variant=root.get_node("GameState")
	var perfil: String="apodos_%d"%Time.get_ticks_usec()
	assert(s.nueva(perfil,preload("res://tests/plantilla.gd").DUELO))
	var g: M.Gladiador=s.equipo.gladiadores[0]
	s.duelo=D.new(g,0,0,1)
	s.duelo.vida[1]=0
	s.duelo.vida[0]=4
	s.duelo.manos[0].izquierda=true
	s.duelo.parte.recibido=96
	assert(s.finalizar()!="" and s.finalizar()=="")
	assert(s.cerrar_dia(true) and s.cargar(perfil))
	g=s.equipo.gladiadores[0]
	assert(g.carrera.prestigio==6 and g.carrera.pendientes.size()==2)
	var oro: int=s.equipo.dinero
	assert(not s.elegir_apodo(g.uid,"leyenda",true))
	var hub: Variant=load("res://scenes/ui/main_hub.tscn").instantiate()
	root.add_child(hub)
	for ancho: int in [1280,1600]:
		root.size=Vector2i(ancho,ancho*9/16)
		root.content_scale_size=root.size
		for pagina: int in [0,-13,-15]:
			hub.ver(0,pagina)
			for i: int in 6: await process_frame
			assert(hub.centro.get_combined_minimum_size().x<=ancho-32)
			if "--captura" in OS.get_cmdline_user_args():
				await create_timer(0.35).timeout
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png("res://.godot/apodos%d_%d.png"%[ancho,-pagina])
	hub.mostrar(0)
	for opcion: String in ["Adoptar apodo","Conservar actual"]:
		var pulsado: bool=false
		for b: Button in hub.centro.find_children("*","Button",true,false):
			if b.text==opcion:
				b.pressed.emit()
				pulsado=true
				break
		assert(pulsado)
		await process_frame
	assert(g.carrera.pendientes.is_empty() and g.carrera.favorito=="transferencia")
	assert(s.elegir_apodo(g.uid,"aliento",true) and s.cargar(perfil))
	g=s.equipo.gladiadores[0]
	assert(A.nombre(g)=="Ferox «El Último Aliento»" and g.carrera.pendientes.is_empty())
	assert(s.equipo.dinero==oro and g.carrera.prestigio==6)
	hub.free()
	assert(DirAccess.remove_absolute(root.get_node("SaveManager").ruta(perfil))==OK)
	print("OK 30 apodos, 7 rangos, topes, retorno, ceremonia, recarga y dos formatos")
	quit()
