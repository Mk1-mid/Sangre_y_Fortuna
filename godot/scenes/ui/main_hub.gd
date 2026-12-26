extends PanelContainer

const Arte = preload("res://scenes/arena/legionario.gd")

const UI = preload("res://scenes/ui/flujo.gd")

const C = preload("res://scripts/core/catalogo.gd")
const M = preload("res://scripts/core/models.gd")
const EquipoUI = preload("res://scripts/core/equipamiento.gd")
const Hab = preload("res://scripts/combat/habilidades.gd")
const Maestras = preload("res://scripts/combat/maestrias.gd")
const TABS: Array = ["LUDUS","MERCADO","ARENA","COMPETENCIA"]
const INK: String = "2B2118"
const GOLD: String = "D9A441"
var tab: int = 0
var sub: int = 0
var seleccionado: int = 0
var aviso: String = ""
var columna: VBoxContainer
var centro: VBoxContainer

func _ready() -> void:
	GameState.iniciar()
	mostrar(0)

func fila(p: Control) -> HBoxContainer:
	var r: HBoxContainer = HBoxContainer.new()
	r.add_theme_constant_override("separation",12)
	p.add_child(r)
	return r

func caja(p: Control, estilo: String = "") -> VBoxContainer:
	var panel: PanelContainer = PanelContainer.new()
	panel.theme_type_variation = estilo
	panel.size_flags_horizontal = SIZE_EXPAND_FILL
	p.add_child(panel)
	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation",9)
	panel.add_child(v)
	if estilo == "Papiro":
		UI.grano(panel)
	return v

func texto(p: Control, s: String, color: String = "E0DDD5", tam: int = 18) -> Label:
	var l: Label = Label.new()
	l.text = s
	l.add_theme_font_size_override("font_size",tam)
	l.add_theme_color_override("font_color",Color(color))
	l.size_flags_horizontal = SIZE_EXPAND_FILL
	l.clip_text = true
	p.add_child(l)
	return l

func boton(p: Control, s: String, accion: Callable, activo: bool = false) -> Button:
	var b: Button = Button.new()
	b.text = s
	b.custom_minimum_size.y = 56
	b.size_flags_horizontal = SIZE_EXPAND_FILL
	b.toggle_mode = activo
	b.button_pressed = activo
	b.pressed.connect(accion)
	p.add_child(b)
	UI.tacto(b)
	return b

func mostrar(t: int, seccion: int = 0, mensaje: String = "") -> void:
	var entrada: bool = columna == null
	var cambio: bool = tab != t or sub != seccion
	tab = t
	sub = seccion
	if columna:
		remove_child(columna)
		columna.queue_free()
	columna = VBoxContainer.new()
	columna.add_theme_constant_override("separation",12)
	add_child(columna)
	var top: HBoxContainer = fila(caja(columna))
	var e: M.Equipo = GameState.equipo
	if e:
		var h: int = e.honra
		var titulo: String = "Honorable" if h >= 80 else "Respetable" if h >= 60 else "Neutral" if h >= 40 else "Turbio" if h >= 20 else "Corrupto de Roma"
		var puntos: int = GameState.datos.get("puntos_liga",0)
		var liga: String = "Leyenda" if puntos >= 500 else "Oro" if puntos >= 250 else "Plata" if puntos >= 100 else "Bronce"
		texto(top,"DÍA  %d" % GameState.datos.get("dia",1)).custom_minimum_size.x = 85
		texto(top,"◆  %d ORO" % e.dinero,GOLD,21).custom_minimum_size.x = 170
		texto(top,"Honra  %d  ·  %s" % [h,titulo]).custom_minimum_size.x = 280
		texto(top,"Liga  ·  "+liga).custom_minimum_size.x = 150
		boton(top,"▤  Misiones",mostrar.bind(3,2))
	boton(top,"Partidas",mostrar.bind(4),t == 4)
	var cab: HBoxContainer = fila(columna)
	texto(cab,["Barracas","Mercado","Arena","Competencia","Partidas"][t],GOLD,32)
	var leyenda: Label = texto(cab,mensaje if mensaje else "SANGRE POR FORTUNA   /   "+GameState.perfil)
	leyenda.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	columna.add_child(scroll)
	centro = VBoxContainer.new()
	centro.size_flags_horizontal = SIZE_EXPAND_FILL
	centro.add_theme_constant_override("separation",12)
	scroll.add_child(centro)
	if entrada:
		UI.aparecer(columna)
	elif cambio:
		UI.aparecer(centro)
	if not e or t == 4:
		partidas()
	else:
		match t:
			0: ludus(e)
			1: mercado(e)
			2: arena(e)
			3: competencia()
		var nav: HBoxContainer = fila(columna)
		for i: int in 4:
			boton(nav,TABS[i],mostrar.bind(i),t == i).custom_minimum_size.y = 66

func partidas() -> void:
	var p: VBoxContainer = caja(centro,"Pizarra")
	texto(p,"Perfil local   /   Guardado automático al comprar, vender o asignar talentos",GOLD)
	var r: HBoxContainer = fila(p)
	var campo: LineEdit = LineEdit.new()
	campo.placeholder_text = "Nombre de la nueva partida"
	campo.custom_minimum_size.x = 390
	campo.virtual_keyboard_enabled = true
	r.add_child(campo)
	boton(r,"Crear partida",func() -> void: cambiar(campo.text.strip_edges(),true))
	if GameState.equipo:
		boton(r,"Guardar ahora",func() -> void: mostrar(4,0,"Guardada" if GameState.guardar() else "Error de guardado"))
	boton(p,"Menú de inicio",func() -> void: get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn"))
	for nombre: String in UI.perfiles():
		boton(p,"Cargar   ·   "+nombre,cambiar.bind(nombre,false))

func cambiar(nombre: String, crear: bool) -> void:
	if UI.abrir(nombre,crear):
		seleccionado = 0
		mostrar(0)
	else:
		mostrar(4,0,"Nombre inválido, ocupado o partida dañada")

func barra(p: Control, nombre: String, valor: int, limite: int, color: String) -> void:
	var r: HBoxContainer = fila(p)
	texto(r,"%s   %d / %d" % [nombre,valor,limite],INK,16).custom_minimum_size.x = 135
	var b: ProgressBar = ProgressBar.new()
	b.size_flags_horizontal = SIZE_EXPAND_FILL
	b.size_flags_stretch_ratio = 3
	b.size_flags_vertical = SIZE_SHRINK_CENTER
	b.custom_minimum_size.y = 12
	b.show_percentage = false
	b.max_value = limite
	b.value = valor
	for k: String in ["background","fill"]:
		var estilo: StyleBoxFlat = StyleBoxFlat.new()
		estilo.bg_color = Color(color if k == "fill" else "C8B085")
		b.add_theme_stylebox_override(k,estilo)
	r.add_child(b)

func ludus(e: M.Equipo) -> void:
	if GameState.resumen != "":
		var papel: VBoxContainer = caja(centro,"Papiro")
		var linea_dia: HBoxContainer = fila(papel)
		var nota: Label = texto(linea_dia,GameState.resumen,INK,18)
		nota.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		nota.size_flags_stretch_ratio = 6
		if pendiente():
			boton(linea_dia,"Ver evento",mostrar.bind(3,3))
		boton(linea_dia,"Cerrar",papel.queue_free)
		GameState.resumen = ""
	if sub in [-2,-3]:
		detalle(e.gladiadores[seleccionado])
		return
	var jornada: HBoxContainer = fila(centro)
	boton(jornada,"Instalaciones y herrero",mostrar.bind(0,-1),sub == -1)
	boton(jornada,"Evento pendiente" if pendiente() else "Eventos",mostrar.bind(3,3))
	boton(jornada,"Descansar / Pasar día",pasar_dia).disabled = pendiente()
	if sub == -1:
		instalaciones()
		return
	var r: HBoxContainer = fila(centro)
	var lista: VBoxContainer = VBoxContainer.new()
	lista.size_flags_horizontal = SIZE_EXPAND_FILL
	lista.size_flags_stretch_ratio = 1.65
	lista.add_theme_constant_override("separation",10)
	r.add_child(lista)
	texto(lista,"GLADIADORES    %d / %d     ·     %d literas" % [e.gladiadores.size(),e.espacios_totales,e.literas],GOLD)
	for i: int in e.gladiadores.size():
		var g: M.Gladiador = e.gladiadores[i]
		var tarjeta: HBoxContainer = fila(caja(lista,"Papiro"))
		if g.estado == "sano" and g.hp_actual > 0 and g.ocupacion == "disponible":
			tarjeta.add_child(preload("res://scenes/ui/practica.gd").new(g,i))
		else:
			var sello: Control = Arte.retrato(g.tipo)
			tarjeta.add_child(sello)
			UI.respirar(sello,2.2 + i * 0.2)
		var panel: VBoxContainer = VBoxContainer.new()
		panel.size_flags_horizontal = SIZE_EXPAND_FILL
		panel.add_theme_constant_override("separation",10)
		tarjeta.add_child(panel)
		var linea: HBoxContainer = fila(panel)
		texto(linea,g.nombre,INK,26).custom_minimum_size.x = 145
		texto(linea,"%s   ·   Nv. %d   ·   %s" % [g.tipo,g.nivel,g.estado],INK).custom_minimum_size.x = 270
		boton(linea,"Talentos   +%d" % g.puntos_talento,ficha.bind(i),sub == i+1)
		barra(panel,"HP",g.hp_actual+g.extra_hp(),g.hp+g.extra_hp(),"9E2A2B")
		barra(panel,"XP",g.xp,g.xp_para_siguiente_nivel(),"4E7A51")
		texto(panel,"Arma · %s     /     Armadura · %s" % [g.weapon.nombre if g.weapon else "Vacía",g.armor.nombre if g.armor else "Vacía"],INK,16)
		var accesos_g: HBoxContainer = fila(panel)
		texto(accesos_g,"ATQ %d   DEF %.1f" % [g.ataque_total(),g.defensa_total()],INK).custom_minimum_size.x = 160
		boton(accesos_g,"Equipo",ver.bind(i,-2))
		boton(accesos_g,"Habilidades",ver.bind(i,-3))
	var lateral: VBoxContainer = caja(r,"Pizarra")
	if sub > 0:
		var g: M.Gladiador = e.gladiadores[seleccionado]
		texto(lateral,g.nombre+"   /   Talentos",GOLD,23)
		boton(lateral,"Habilidades y maestrías",ver.bind(seleccionado,-3))
		for rama: String in ["fuerza","resistencia","agilidad","tecnica"]:
			var n: int = g.arbol_talentos.get(rama,0)
			boton(lateral,rama.capitalize()+"    "+"◆ ".repeat(n)+"◇ ".repeat(5-n),talento.bind(g,rama)).disabled = n >= 5 or g.puntos_talento < 1
		boton(lateral,"Volver al ludus",mostrar.bind(0))
	else:
		texto(lateral,"SERVICIOS DEL LUDUS",GOLD,21)
		var fm: Dictionary = GameState.datos.get("facilities",{})
		texto(lateral,"Entreno   ·   %d disponibles" % e.gladiadores.filter(func(g: M.Gladiador) -> bool: return g.ocupacion == "disponible" and g.estado == "sano").size())
		texto(lateral,"Herrero y forja   ·   Nv. %d" % fm.get("herrero_nivel",1))
		texto(lateral,"Médico   ·   Nv. %d" % fm.get("medico_nivel",1))
		texto(lateral,"INSTALACIONES",GOLD,21)
		for lugar: String in ["Cantera","Granja","Aserradero"]:
			var info: Dictionary = e.instalaciones.get(lugar.to_lower(),{}) if e.instalaciones is Dictionary else {}
			texto(lateral,lugar+"   ·   "+("Nv. %d" % info.get("nivel",1) if info.get("comprada",false) else "Sin construir"))
		var accesos: HBoxContainer = fila(lateral)
		boton(accesos,"Mercado",mostrar.bind(1))
		UI.respirar(boton(accesos,"Ir a la Arena",mostrar.bind(2)),1.6)

func ver(i: int, pagina: int) -> void:
	seleccionado = i
	mostrar(0,pagina)

func usar(g: M.Gladiador, id: String, quitar: bool) -> void:
	var mensaje: String = EquipoUI.aplicar(GameState.datos,g,id,quitar)
	mostrar(tab,3 if tab == 1 else -2,GameState.confirmar(mensaje))

func detalle(g: M.Gladiador) -> void:
	var nav: HBoxContainer = fila(centro)
	boton(nav,"Barracas",mostrar.bind(0))
	boton(nav,"Equipo",mostrar.bind(0,-2),sub == -2)
	boton(nav,"Talentos",ficha.bind(seleccionado))
	boton(nav,"Habilidades",mostrar.bind(0,-3),sub == -3)
	texto(centro,"%s   /   %s    ·    HP %d/%d    ATQ %d    DEF %.1f    AGI %.1f" % [g.nombre,g.tipo,g.hp_actual+g.extra_hp(),g.hp+g.extra_hp(),g.ataque_total(),g.defensa_total(),g.velocidad_total()],GOLD,22)
	if sub == -3:
		habilidades(g)
		return
	var slots: HBoxContainer = fila(centro)
	for k: String in ["Arma","Armadura"]:
		var obj: Variant = g.weapon if k == "Arma" else g.armor
		var linea: HBoxContainer = fila(caja(slots,"Papiro"))
		texto(linea,k+"   ·   "+(obj.nombre if obj else "Vacía"),INK).custom_minimum_size.x = 340
		if obj:
			boton(linea,"Quitar",usar.bind(g,EquipoUI.id_de(obj.nombre),true))
	for efecto: String in g.pociones:
		texto(centro,"Próximo duelo   ·   +%d %s" % [g.pociones[efecto],EquipoUI.ATR[efecto]],GOLD)
	texto(centro,"INVENTARIO DEL LUDUS",GOLD)
	for item: Array in C.ITEMS:
		var cantidad: int = GameState.datos.get("inventario",{}).get(item[0],0)
		if cantidad < 1: continue
		var r: HBoxContainer = fila(caja(centro,"Pizarra"))
		texto(r,"%s   × %d" % [item[1],cantidad])
		texto(r,EquipoUI.descripcion(item[0]),GOLD)
		boton(r,"Usar" if int(item[0]) >= 27 else "Equipar",usar.bind(g,item[0],false))
	boton(centro,"Ir al mercado",mostrar.bind(1))

func alternar(g: M.Gladiador, nombre: String) -> void:
	if nombre in g.desactivadas:
		g.desactivadas.erase(nombre)
	else:
		g.desactivadas.append(nombre)
	mostrar(0,-3,GameState.confirmar(nombre))

func habilidades(g: M.Gladiador) -> void:
	var etiquetas: Dictionary = {"FUERZA":"ATQ","HP_MAX":"HP","AGILIDAD":"AGI","DEFENSA":"DEF","CRITICO":"CRIT","ESQUIVA":"ESQ"}
	for h: Array in Hab.CATALOGO.get(g.tipo,[]):
		var r: HBoxContainer = fila(caja(centro,"Pizarra"))
		var activa: bool = h[2] != ""
		var estado: bool = h[0] not in g.desactivadas
		texto(r,("Activa" if activa else "Pasiva")+"   ·   "+h[0],GOLD).custom_minimum_size.x = 350
		var bonos: PackedStringArray = []
		for k: String in h[1]:
			bonos.append("%+.0f%% %s" % [h[1][k]*100,etiquetas[k]])
		var condicion: String = "Permanente"
		if activa:
			condicion = "HP ≤ %.0f%%" % (h[3]*100) if h[2] == "SALUD_BAJO" else "%d %s" % [h[3],h[2].to_lower().replace("_"," ")]
			condicion += "   ·   %d ataques" % h[4]
		texto(r,condicion+"\n"+"   ".join(bonos)).custom_minimum_size.x = 460
		boton(r,"Equipada · Quitar" if estado else "Disponible · Equipar",alternar.bind(g,h[0]),estado)
	texto(centro,"MAESTRÍAS   /   NIVEL 5",GOLD,22)
	var efectos: Dictionary = {"fuerza":"+25% ATQ con HP > 50%","resistencia":"+30% DEF con HP < 30%","agilidad":"+40% ESQ por un turno tras 3 esquivas","tecnica":"+20% XP en combate"}
	for rama: String in Maestras.NOMBRES:
		var nivel: int = g.arbol_talentos.get(rama,0)
		var r: HBoxContainer = fila(caja(centro,"Papiro"))
		texto(r,Maestras.NOMBRES[rama],INK,20)
		texto(r,efectos[rama],INK).custom_minimum_size.x = 420
		texto(r,rama.capitalize()+"   ·   "+("Desbloqueada" if nivel >= 5 else "%d/5  ·  faltan %d" % [nivel,5-nivel]),INK)

func ficha(i: int) -> void:
	seleccionado = i
	mostrar(0,i+1)

func talento(g: M.Gladiador, rama: String) -> void:
	g.arbol_talentos[rama] = g.arbol_talentos.get(rama,0)+1
	g.puntos_talento -= 1
	if not GameState.guardar():
		g.arbol_talentos[rama] -= 1
		g.puntos_talento += 1
		mostrar(0,sub,"No se pudo guardar")
	else:
		mostrar(0,sub)

func opciones(nombres: Array) -> void:
	var r: HBoxContainer = fila(centro)
	for i: int in nombres.size():
		boton(r,nombres[i],mostrar.bind(tab,i),sub == i)

func mercado(e: M.Equipo) -> void:
	if sub >= 4:
		var id_obj: String = str(sub-3)
		var p: VBoxContainer = caja(centro,"Pizarra")
		texto(p,C.ITEMS[sub-4][1]+"   ·   "+EquipoUI.descripcion(id_obj),GOLD,23)
		for g: M.Gladiador in e.gladiadores:
			var destino: HBoxContainer = fila(p)
			destino.add_child(Arte.retrato(g.tipo,2))
			boton(destino,"%s   ·   HP %d/%d   ·   ATQ %d   DEF %.1f" % [g.nombre,g.hp_actual+g.extra_hp(),g.hp+g.extra_hp(),g.ataque_total(),g.defensa_total()],usar.bind(g,id_obj,false))
		boton(p,"Volver al inventario",mostrar.bind(1,3))
		return
	opciones(["Armas","Armaduras","Pociones","Inventario"])
	texto(centro,"Honra   %+.0f%%     /     Reventa al 50%% del precio ajustado" % ((e.modificador_mercado()-1)*100),GOLD)
	var hay: bool = false
	for item: Array in C.ITEMS:
		var n: int = GameState.datos.get("inventario",{}).get(item[0],0)
		var id: int = int(item[0])
		var tipo: int = 0 if id <= 13 else 1 if id <= 26 else 2
		if (sub == 3 and n == 0) or (sub != 3 and sub != tipo):
			continue
		hay = true
		var r: HBoxContainer = fila(caja(centro,"Papiro"))
		texto(r,"%s    × %d\n%s" % [item[1],n,EquipoUI.descripcion(item[0])],INK,18).custom_minimum_size.x = 355
		var bloqueado: bool = item[3] > GameState.datos.get("facilities",{}).get("herrero_nivel",1)
		var precio: int = GameState.precio(item,false)
		boton(r,"Herrero Nv. %d" % item[3] if bloqueado else "Comprar   %d oro" % precio,operar.bind(item,false)).disabled = bloqueado or precio > e.dinero
		boton(r,"Vender   %d oro" % GameState.precio(item,true),operar.bind(item,true)).disabled = n == 0
		if sub == 3:
			boton(r,"Usar en…" if tipo == 2 else "Equipar a…",mostrar.bind(1,id+3))
	if not hay:
		texto(centro,"Tu inventario está vacío.")

func operar(item: Array, venta: bool) -> void:
	var ok: bool = GameState.comerciar(item,venta)
	mostrar(1,sub,("Venta" if venta else "Compra")+"  ·  "+item[1] if ok else "Operación cancelada")

func arena(e: M.Equipo) -> void:
	if pendiente():
		boton(centro,"Resolver el evento pendiente antes de combatir",mostrar.bind(3,3))
		return
	opciones(["Novato","Normal","Experto","Legendaria"])
	var p: VBoxContainer = caja(centro,"Pizarra")
	var puntos: int = [10,20,40,80][sub]
	texto(p,"ANÁLISIS PREVIO     /     Victoria +%d pts     ·     Derrota +%d pts" % [puntos,puntos/2],GOLD,22)
	texto(p,"Duelo automático 1 contra 1. La barra dorada indica la resistencia. Al agotarla, el gladiador retrocede.")
	for g: M.Gladiador in e.gladiadores:
		var r: HBoxContainer = fila(caja(p,"Papiro"))
		r.add_child(Arte.retrato(g.tipo,2))
		texto(r,g.nombre+"   ·   "+g.tipo,INK,22)
		texto(r,"HP %d/%d    ATQ %d    DEF %.1f" % [g.hp_actual+g.extra_hp(),g.hp+g.extra_hp(),g.ataque_total(),g.defensa_total()],INK).custom_minimum_size.x = 340
		texto(r,g.estado+"   /   "+g.ocupacion,"9E2A2B" if g.hp_actual < g.hp else "4E7A51")
		boton(r,"Combatir",combatir.bind(e.gladiadores.find(g))).disabled = not g in GameState.jornada.aptos()

func competencia() -> void:
	opciones(["Patricios","Top 10","Misiones  ·  23","Eventos  ·  12"])
	var p: VBoxContainer = caja(centro,"Pizarra")
	match sub:
		0:
			var rivales: Array = GameState.datos.get("patricios",{}).get("patricios",[])
			if rivales.is_empty():
				texto(p,"No hay patricios registrados en esta partida.")
			var historial: Array = GameState.datos.get("patricios",{}).get("historial_npc",[])
			if historial.size(): texto(p,"Último duelo   ·   "+str(historial[-1]),GOLD)
			for rival: Dictionary in rivales:
				var r: HBoxContainer = fila(p)
				texto(r,rival.nombre,GOLD,21)
				texto(r,"Honra %d    ·    Afinidad %+d    ·    Victorias %d" % [rival.honra,rival.afinidad,rival.victorias])
		1:
			var r: HBoxContainer = fila(p)
			var registros: Array = []
			for f: String in DirAccess.get_files_at(SaveManager.DIRECTORIO):
				if not f.begins_with("save_") or not f.ends_with(".json"):
					continue
				var nombre: String = f.trim_prefix("save_").trim_suffix(".json")
				var e: M.Equipo = SaveManager.cargar_equipo_partida(nombre)
				if not e:
					continue
				var victorias: int = 0
				var nivel: int = 0
				for g: M.Gladiador in e.gladiadores:
					victorias += g.combates_ganados
					nivel = maxi(nivel,g.nivel)
				registros.append({"perfil":nombre,"victorias":victorias,"oro":e.dinero,"nivel":nivel})
			for k: String in ["victorias","oro","nivel"]:
				var v: VBoxContainer = caja(r)
				texto(v,"TOP 10   /   "+k.to_upper(),GOLD)
				registros.sort_custom(func(a: Dictionary,b: Dictionary) -> bool: return a[k] > b[k])
				for i: int in mini(10,registros.size()):
					texto(v,"%d.  %s   ·   %d" % [i+1,registros[i].perfil,registros[i][k]])
			texto(p,"Clasificación de las partidas de este dispositivo.")
		2:
			for m: Array in C.MIS:
				var progreso: Variant = GameState.progreso
				var meta: Array = progreso.METAS[m[0]]
				var n: int = progreso.valor(m[0])
				var cobrada: bool = m[0] in progreso.p.cobradas
				var r: HBoxContainer = fila(p)
				texto(r,m[1],GOLD,21).custom_minimum_size.x = 350
				texto(r,"%d / %d   ·   %d oro   +%d XP" % [mini(n,meta[0]),meta[0],meta[1],meta[2]])
				boton(r,"Cobrada" if cobrada else "Reclamar",reclamar.bind(m[0])).disabled = cobrada or n < meta[0]
				texto(p,m[2])
		3:
			if pendiente():
				var id: int = GameState.datos.evento_pendiente
				texto(p,"HOY    /    "+C.EV[id],GOLD,24)
				var opciones_evento: Array = GameState.jornada.OPCIONES[id]
				for i: int in opciones_evento.size():
					boton(p,opciones_evento[i],resolver.bind(i))
			else:
				texto(p,"Sin eventos pendientes. Cada día hay un 35 % de probabilidad de recibir uno.",GOLD)
			texto(p,"CRÓNICAS DE ROMA",GOLD)
			for evento: String in C.EV:
				texto(p,"◆    "+evento)

func pendiente() -> bool:
	return GameState.datos.get("evento_pendiente",-1) >= 0

func combatir(indice: int) -> void:
	if GameState.duelo != null or pendiente() or GameState.datos.get("fin_arena",false):
		return
	GameState.duelo = GameState.Duelo.new(GameState.equipo.gladiadores[indice],indice,sub)
	get_tree().change_scene_to_file("res://scenes/arena/arena.tscn")

func instalaciones() -> void:
	var j: Variant = GameState.jornada
	texto(centro,"El herrero debe alcanzar el nivel 2 para construir. Cada propiedad genera oro al pasar el día.",GOLD)
	for k: String in ["herrero","cantera","granja","aserradero"]:
		var r: HBoxContainer = fila(caja(centro,"Papiro"))
		var nivel: int = j.nivel(k)
		texto(r,k.capitalize()+"   ·   Nv. %d" % nivel,INK,22)
		texto(r,"Equipo del mercado" if k == "herrero" else "+%d oro / día" % j.INGRESOS[nivel],INK)
		var precio: int = j.costo(k)
		var accion: String = "Construir" if nivel == 0 else "Mejorar"
		boton(r,"%s   %d oro" % [accion,precio] if precio else "Nivel máximo",construir.bind(k)).disabled = not precio or precio > GameState.equipo.dinero or (k != "herrero" and j.nivel("herrero") < 2)
		if k != "herrero" and nivel > 0:
			for g: M.Gladiador in j.aptos():
				var turno: HBoxContainer = fila(centro)
				texto(turno,g.nombre+"   ·   50 XP/día",GOLD)
				for dias: int in [1,3,5]:
					var riesgo: int = {1:5,3:12,5:20}[dias]
					boton(turno,"%d d   ·   riesgo %d%%" % [dias,riesgo],asignar.bind(k,g,dias)).disabled = pendiente()
	for g: M.Gladiador in GameState.equipo.gladiadores:
		if g.dias_ocupado > 0:
			texto(centro,"%s   ·   %s   ·   %d días restantes" % [g.nombre,g.razon_ocupacion,g.dias_ocupado])
	texto(centro,"Materiales   ·   "+str(GameState.equipo.materiales))
	boton(centro,"Volver a barracas",mostrar.bind(0))

func construir(k: String) -> void:
	if GameState.jornada.mejorar(k):
		mostrar(0,-1,GameState.confirmar(k.capitalize()+"   ·   mejora completada"))

func asignar(k: String, g: M.Gladiador, dias: int) -> void:
	if GameState.jornada.asignar(k,g,dias):
		mostrar(0,-1,GameState.confirmar(g.nombre+" asignado a "+k))

func pasar_dia() -> void:
	if pendiente(): return
	mostrar(0,0,"" if GameState.cerrar_dia(false) else "No se pudo guardar el día")

func resolver(op: int) -> void:
	var nota: String = GameState.jornada.resolver(op)
	mostrar(3,3,GameState.confirmar(nota) if nota else "Revisa oro, honra o disponibilidad")

func reclamar(id: String) -> void:
	if GameState.progreso.cobrar(id):
		mostrar(3,2,GameState.confirmar("Recompensa recibida"))

