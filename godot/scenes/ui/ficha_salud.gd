extends Control

const S = preload("res://scenes/ui/silueta_corporal.gd")
const M = preload("res://scripts/core/models.gd")
const TINTAS: Array[String] = ["386446","9C7312","B2541C","982B2C","693775"]
var grados: Dictionary = {}

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),Color("30251D"))
	draw_rect(Rect2(Vector2.ZERO,size),Color("B48A49"),false,3)
	var escala: float = floorf(minf(size.x/32,size.y/50))
	var origen: Vector2 = ((size-Vector2(32,48)*escala)/2).floor()
	for i: int in S.ZONAS.size():
		var tinta: Color = S.COLORES[grados[S.ZONAS[i]]]
		for p: Array in S.PIEZAS[i]:
			var rect: Rect2 = Rect2(origen+Vector2(p[0],p[1])*escala,Vector2(p[2],p[3])*escala)
			draw_rect(rect,tinta)
			draw_rect(Rect2(rect.position,Vector2(escala,rect.size.y)),tinta.lightened(0.25))
			draw_rect(Rect2(rect.end.x-escala,rect.position.y,escala,rect.size.y),tinta.darkened(0.35))

func origen(m: Dictionary) -> String:
	var rasgos: Array[String] = [m.get("tipo","Sin registro")]
	if m.get("reincidente",false): rasgos.append("Reincidencia")
	if m.get("cirugia",false): rasgos.append("Sutura")
	if m.get("reliquia",false): rasgos.append("Reliquia")
	var medico: String = ", ".join(m.medicos) if m.get("medicos",[]) else "Sin registro"
	return "%s   ·   %s   ·   %s\n%s contra %s   ·   %s   ·   %s\nAtención médica   ·   %s" % [S.TITULOS[S.ZONAS.find(m.zona)],S.L.NOMBRES[m.gravedad] if m.has("gravedad") else "Sin registro"," / ".join(rasgos),("Día %d"%m.dia if m.has("dia") else "Sin registro"),m.get("rival","Sin registro"),m.get("arma","Sin registro"),m.get("resultado","Sin registro"),medico]

func marcas(ui: Variant,papel: Control,g: M.Gladiador) -> void:
	var fila: HBoxContainer = ui.fila(papel)
	custom_minimum_size=Vector2(240,360) if ui.piloto else Vector2(184,268)
	fila.add_child(self)
	var lista: VBoxContainer=VBoxContainer.new()
	fila.add_child(lista)
	lista.size_flags_horizontal=SIZE_EXPAND_FILL
	var registro: Array=g.salud.expediente.narrativa.get("marcas",[])
	for z: String in S.ZONAS: grados[z]=0
	var detalle: Label=ui.texto(lista,"Sin registro de marcas permanentes.",ui.INK,19)
	detalle.clip_text=false
	detalle.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	if registro: detalle.text=origen(registro.back())
	var scroll: ScrollContainer=ScrollContainer.new()
	scroll.custom_minimum_size.y=184
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	lista.add_child(scroll)
	var opciones: GridContainer=GridContainer.new()
	opciones.columns=2
	opciones.size_flags_horizontal=SIZE_EXPAND_FILL
	opciones.add_theme_constant_override("h_separation",10)
	opciones.add_theme_constant_override("v_separation",8)
	scroll.add_child(opciones)
	var centros: Array[Vector2]=[Vector2(16,5),Vector2(16,18),Vector2(6,21),Vector2(26,21),Vector2(11,37),Vector2(21,37)]
	var zonas: Array[String]=[]
	for i: int in range(registro.size()-1,-1,-1):
		var m: Dictionary=registro[i]
		grados[m.zona]=maxi(grados[m.zona],m.get("gravedad",0))
		var titulo: String="%s    ·    %s    /    %s"%[("Día %d"%m.dia if m.has("dia") else "Sin registro"),S.TITULOS[S.ZONAS.find(m.zona)],m.get("tipo","Sin registro")]
		ui.boton(opciones,titulo,detalle.set_text.bind(origen(m)))
		if m.zona in zonas: continue
		zonas.append(m.zona)
		var punto: TextureButton=TextureButton.new()
		punto.texture_normal=preload("res://scenes/ui/marca_pixel.gd").textura(m)
		punto.texture_filter=TEXTURE_FILTER_NEAREST
		punto.stretch_mode=TextureButton.STRETCH_SCALE
		punto.size=Vector2(70,70) if ui.piloto else Vector2(48,48)
		add_child(punto)
		var offset: Vector2=centros[S.ZONAS.find(m.zona)]-Vector2(16,24)
		resized.connect(func() -> void: ubicar(punto,offset))
		ubicar(punto,offset)
		punto.pressed.connect(detalle.set_text.bind(origen(m)))

func ubicar(punto: TextureButton,offset: Vector2) -> void:
	punto.position=((size-punto.size)*0.5+offset*floorf(minf(size.x/32,size.y/50))).round()

func construir(ui: Variant,g: M.Gladiador,nivel: int,historia: bool) -> void:
	var papel: VBoxContainer = ui.caja(ui.centro,"Papiro")
	var cab: HBoxContainer = ui.fila(papel)
	var baja: bool = g.salud.baja()
	var estado: String = "Fallecido" if g.estado=="muerto" else "Baja médica" if baja else "En tratamiento" if g.ocupacion=="medico" else "Apto" if g.apto() else g.ocupacion.capitalize()
	var titulo: Label = ui.texto(cab,g.nombre+"   ·   "+Ajustes.estado(estado),"932B25" if baja else ui.INK,24)
	titulo.size_flags_stretch_ratio=2
	ui.boton(cab,"Enfermería",ui.mostrar.bind(0,-5))
	ui.boton(cab,"Ver diagnóstico" if historia else "Historial médico",ui.mostrar.bind(0,-11 if historia else -12))
	var modos: HBoxContainer = ui.fila(papel)
	ui.boton(modos,"Salud actual",ui.mostrar.bind(0,-11),ui.sub==-11)
	ui.boton(modos,"Marcas de carrera",ui.mostrar.bind(0,-14),ui.sub==-14)
	if ui.sub==-14:
		marcas(ui,papel,g)
		return
	if historia:
		historial(ui,papel,g)
		queue_free()
		return
	var fila: HBoxContainer = ui.fila(papel)
	custom_minimum_size=Vector2(184,250)
	fila.add_child(self)
	var tabla: VBoxContainer = VBoxContainer.new()
	tabla.size_flags_horizontal=SIZE_EXPAND_FILL
	tabla.add_theme_constant_override("separation",9)
	fila.add_child(tabla)
	for i: int in S.ZONAS.size():
		var zona: String = S.ZONAS[i]
		var valor: float = g.salud.puntos[zona]
		var grado: int = S.L.grado(valor)
		grados[zona]=grado
		var r: HBoxContainer = ui.fila(tabla)
		r.custom_minimum_size.y=33
		ui.texto(r,S.TITULOS[i],ui.INK).custom_minimum_size.x=123
		var barra: ProgressBar = ProgressBar.new()
		barra.show_percentage=false
		barra.step=0.5
		barra.value=valor
		barra.custom_minimum_size=Vector2(120,14)
		barra.size_flags_horizontal=SIZE_EXPAND_FILL
		barra.size_flags_stretch_ratio=2
		barra.size_flags_vertical=SIZE_SHRINK_CENTER
		for estilo: String in ["background","fill"]:
			var fondo: StyleBoxFlat = StyleBoxFlat.new()
			fondo.bg_color=Color("C5AF86") if estilo=="background" else Color(TINTAS[grado])
			barra.add_theme_stylebox_override(estilo,fondo)
		r.add_child(barra)
		var cifra: String = str(int(valor)) if valor==floorf(valor) else str(valor).replace(".",",")
		var lectura: Label=ui.texto(r,cifra+" / 100",ui.INK,17)
		if ui.piloto: lectura.theme_type_variation=&"Cifra"
		lectura.custom_minimum_size.x=124 if ui.piloto else 95
		ui.texto(r,S.L.NOMBRES[grado],TINTAS[grado],17).custom_minimum_size.x=130
		var salida: String = "Baja · "+S.L.NOMBRES[int(g.salud.bajas[zona])] if zona in g.salud.bajas else ""
		ui.texto(r,salida,"932B25",16).custom_minimum_size.x=190
	var nota: String = "Sin trauma pendiente"
	if g.salud.maximo()>0:
		var meta: String = "Fin de baja (<40)" if baja else "Recuperación total"
		nota="%s   ·   Reposo con comida %d d   ·   Con hambre %d d   ·   Atención base continua Nv. %d en %d d" % [meta,g.salud.dias(10),g.salud.dias(5),nivel,g.salud.dias(S.L.MEDICO[nivel])]
	if g.ocupacion=="medico" and g.estado!="muerto":
		var estancia: String="Triaje en curso" if g.razon_ocupacion=="triaje" else "Tratamiento restante %d d"%g.dias_ocupado
		nota="%s · Baja por trauma ≈ %d d · Despensa prevista tras el alta"%[estancia,preload("res://scripts/core/pronostico.gd").calcular(GameState.jornada,g,"actual").baja]
	ui.linea_curso(papel,nota,ui.INK)
	if baja: ui.linea_curso(papel,"La última columna indica la gravedad al salir de la Arena. Cada zona en baja debe bajar de 40. Completa también el tratamiento en curso.","832C24")

const T = preload("res://scripts/core/tratamientos.gd")
const ESTADOS: Dictionary={"curso":"En curso","alta":"Alta","suspendido":"Suspendido","favor":"Alta por favor","interrumpido":"Interrumpido","fallecido":"Fallecido"}

func fila_ingreso(ui: Variant,p: Control,valores: Array,tono: String,fondo: String) -> void:
	var panel: PanelContainer=PanelContainer.new()
	var estilo: StyleBoxFlat=StyleBoxFlat.new()
	estilo.bg_color=Color(fondo)
	estilo.content_margin_left=12
	estilo.content_margin_right=12
	estilo.content_margin_top=7
	estilo.content_margin_bottom=7
	panel.add_theme_stylebox_override("panel",estilo)
	p.add_child(panel)
	var fila: HBoxContainer=ui.fila(panel)
	fila.add_theme_constant_override("separation",9)
	for i: int in valores.size():
		var l: Label=ui.texto(fila,valores[i],tono,17)
		l.size_flags_stretch_ratio=[0.9,2.6,1.5,1.3,0.7,0.84,0.68,1.55][i]
		l.clip_text=false
		l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		if i in [4,5,6]: l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER

func historial(ui: Variant,papel: VBoxContainer,g: M.Gladiador) -> void:
	var total: Dictionary=g.salud.expediente.resumen(g.salud.historial)
	var registros: Array=g.salud.expediente.ingresos
	papel.add_theme_constant_override("separation",6)
	var cifras: HBoxContainer=ui.fila(papel)
	for s: String in ["1 ingreso" if registros.size()==1 else "%d ingresos"%registros.size(),"1 cirugía" if total.cirugias==1 else "%d cirugías"%total.cirugias,"%d d en cama"%total.estancia,"%d d de baja"%total.baja,"Gasto · %d oro"%total.oro]:
		ui.texto(cifras,s,"732c24",20).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var zonas: PackedStringArray=[]
	for i: int in S.ZONAS.size():
		var veces: int=total.reincidencias.get(S.ZONAS[i],0)
		if veces: zonas.append("%s ×%d"%[S.TITULOS[i],veces])
	ui.linea_curso(papel,"Reincidencias   ·   "+("Ninguna" if zonas.is_empty() else "    /    ".join(zonas)),ui.INK)
	for lazo: Dictionary in preload("res://scripts/core/vinculos.gd").resumen(g).values():
		var rango: String=preload("res://scripts/core/vinculos.gd").rango(lazo.valor)
		ui.linea_curso(papel,"%s   ·   %s   ·   %d / 100"%[lazo.nombre,rango,lazo.valor],"386446")
	if registros.is_empty():
		ui.linea_curso(papel,"Sin ingresos médicos registrados.",ui.INK)
	else:
		fila_ingreso(ui,papel,["Ingreso","Médico y especialidad","Tratamiento","Zona","Oro","En cama","Baja","Evolución"],"ffedc5","54331f")
		var parcial: bool=false
		for i: int in range(registros.size()-1,-1,-1):
			var r: Dictionary=registros[i]
			var equipo: PackedStringArray=[]
			for m: Dictionary in r.equipo:
				var linea: String=m.nombre
				if m.especialidad!="—": linea+=" · "+str(m.especialidad)
				if r.equipo.size()>1: linea="D%d "%m.desde+linea
				equipo.append(linea)
			var evolucion: String=ESTADOS.get(r.estado,"—")
			if r.alta: evolucion+=" · D%d"%r.alta
			if r.seguimiento: evolucion+="\nSigue de baja"
			elif r.fin_baja: evolucion+="\nFin baja · D%d"%r.fin_baja
			elif r.has("continuacion"): evolucion+="\nReingreso"
			var zona: String=S.TITULOS[S.ZONAS.find(r.zona)] if r.zona in S.ZONAS else "—"
			var tipo: String=T.NOMBRES.get(r.tipo,"Triaje" if r.tipo=="triaje" else "Sin datos")
			parcial=parcial or r.legado
			fila_ingreso(ui,papel,["D%d%s"%[r.inicio,"*" if r.legado else ""],"\n".join(equipo),tipo,zona,str(int(r.oro)),"%d d"%r.estancia,"%d d"%r.baja,evolucion],ui.INK,"e5cfa6" if i%2 else "f1e1be")
		if parcial: ui.linea_curso(papel,"* Ingreso anterior al registro. Día, personal y jornadas desde la primera carga. Coste según la tarifa original.",ui.INK)
		ui.linea_curso(papel,"La baja incluye el reposo posterior al alta hasta la recuperación o el siguiente ingreso. El total también incluye bajas sin ingreso.",ui.INK)
	ui.texto(papel,"Lesiones de Arena","70261e",21)
	if g.salud.historial.is_empty():
		ui.linea_curso(papel,"Sin lesiones moderadas o mayores registradas.",ui.INK)
		return
	fila_historial(ui,papel,["DÍA","RIVAL","RESULTADO","ZONA","GRAVEDAD MÁX.","ARMA","DAÑO"],"674324")
	for i: int in range(g.salud.historial.size()-1,-1,-1):
		var h: Dictionary = g.salud.historial[i]
		var zona: String = S.TITULOS[S.ZONAS.find(h.zona)]
		var grado: int = h.gravedad
		fila_historial(ui,papel,[str(int(h.dia)),h.rival,h.resultado,zona,"%s · %d"%[S.L.NOMBRES[grado],floori(h.maximo)],h.arma,h.tipo],ui.INK,TINTAS[grado])

func fila_historial(ui: Variant,papel: VBoxContainer,celdas: Array,tono: String,gravedad: String = "") -> void:
	var fila: HBoxContainer = ui.fila(papel)
	for i: int in celdas.size():
		var etiqueta: Label = ui.texto(fila,celdas[i],gravedad if i==4 and gravedad else tono,17)
		etiqueta.size_flags_stretch_ratio=[0.4,1,1.1,1,1.4,1.1,1][i]
		etiqueta.clip_text=false
		etiqueta.custom_minimum_size.y=26
		etiqueta.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	papel.add_child(HSeparator.new())
