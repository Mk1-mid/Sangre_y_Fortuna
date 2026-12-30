extends RefCounted

const A = preload("res://scripts/core/apodos.gd")
const M = preload("res://scripts/core/models.gd")

static func elegir(ui: Variant,uid: String,clave: String,adoptar: bool) -> void:
	var ok: bool=ui.get_node("/root/GameState").elegir_apodo(uid,clave,adoptar)
	ui.mostrar(0,ui.sub,"" if ok else "No se pudo guardar el apodo")

static func ceremonia(ui: Variant,e: M.Equipo) -> void:
	for g: M.Gladiador in e.gladiadores:
		if g.estado=="muerto" or not g.carrera.get("pendientes",[]): continue
		var clave: String=g.carrera.pendientes[0]
		ui.get_node("/root/AudioManager").efecto("apodo")
		var datos: Array=A.REGLAS[clave]
		var papel: VBoxContainer=ui.caja(ui.centro,"Papiro")
		var fila: HBoxContainer=ui.fila(papel)
		fila.add_child(preload("res://scenes/arena/legionario.gd").individual(g,3))
		var mensaje: Label=ui.texto(fila,"NUEVO APODO    ·    %s «%s»    ·    %s\n%s"%[g.nombre,datos[1],g.uid,datos[2]],"783722",18)
		mensaje.size_flags_stretch_ratio=3
		mensaje.clip_text=false
		mensaje.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		ui.boton(fila,"Adoptar apodo",elegir.bind(ui,g.uid,clave,true))
		ui.boton(fila,"Conservar actual",elegir.bind(ui,g.uid,clave,false))
		return

static func lista(ui: Variant,g: M.Gladiador) -> void:
	var papel: VBoxContainer=ui.caja(ui.centro,"Papiro")
	var fila: HBoxContainer=ui.fila(papel)
	var ganados: Dictionary=g.carrera.get("apodos",{})
	var favorito: String=g.carrera.get("favorito","")
	var rotulo: Label=ui.texto(fila,"%s   ·   %d / 30   ·   Prestigio %d"%[A.nombre(g),ganados.size(),A.P.valor(g.carrera)],"783722",20)
	rotulo.size_flags_stretch_ratio=3
	rotulo.clip_text=false
	rotulo.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	ui.boton(fila,"Sin apodo",elegir.bind(ui,g.uid,"",true)).disabled=favorito==""
	ui.boton(fila,"Volver a carrera",ui.mostrar.bind(0,-13))
	for obtenido: bool in [true,false]:
		for k: String in A.REGLAS:
			if ganados.has(k)!=obtenido: continue
			var r: HBoxContainer=ui.fila(papel)
			var regla: Array=A.REGLAS[k]
			ui.texto(r,regla[1],"386446" if obtenido else "783722",18)
			var condicion: Label=ui.texto(r,regla[2],ui.INK,17)
			condicion.size_flags_stretch_ratio=2
			condicion.clip_text=false
			condicion.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
			if obtenido:
				ui.boton(r,"En uso" if k==favorito else "Adoptar apodo",elegir.bind(ui,g.uid,k,true),k==favorito).disabled=k==favorito
			else: ui.texto(r,"Por conseguir","795F45",16)
