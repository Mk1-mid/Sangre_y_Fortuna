extends RefCounted

const P=preload("res://scripts/core/pronostico.gd")
const T=P.T
const M=P.M
const ZONAS: Array[String]=["cabeza","torso","brazo_der","brazo_izq","pierna_der","pierna_izq"]
const ANCHOS: Array[float]=[2.6,2.1,0.8,1.1,0.78,0.78,0.78,0.78,0.78,0.78,1.1,1.2,1.1,1.15,2.65]
const CAMPOS: Array[String]=["Atención","Zona","Oro","HP","Cab.","Torso","BD","BI","PD","PI","Ingreso","Alta","Fin baja","Vuelve","Acción"]
const TIPOS: Dictionary={"reposo":"Reposo","hambre":"Con hambre","triaje":"Triaje","actual":"En curso"}

static func celda(ui: Variant,r: HBoxContainer,valor: String,tono: String) -> Label:
	var i: int=r.get_child_count()
	var l: Label=ui.texto(r,valor,tono,17)
	if ui.piloto and i>=2 and i<14 and valor!=CAMPOS[i]: l.theme_type_variation=&"Cifra"
	l.size_flags_stretch_ratio=ANCHOS[i]
	l.horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT if i==0 else HORIZONTAL_ALIGNMENT_CENTER
	return l

static func fila(ui: Variant,p: Control,color: String) -> HBoxContainer:
	var franja: PanelContainer=PanelContainer.new()
	var fondo: StyleBoxFlat=StyleBoxFlat.new()
	fondo.bg_color=Color(color)
	fondo.content_margin_left=10
	fondo.content_margin_right=10
	fondo.border_width_bottom=1
	fondo.border_color=Color("ae8b58")
	franja.add_theme_stylebox_override("panel",fondo)
	p.add_child(franja)
	var r: HBoxContainer=ui.fila(franja)
	r.add_theme_constant_override("separation",2)
	r.custom_minimum_size.y=36 if ui.piloto else 42
	return r

static func construir(ui: Variant,p: Control,g: M.Gladiador,t: T) -> void:
	var panel: VBoxContainer=ui.caja(p,"Papiro")
	panel.add_theme_constant_override("separation",3)
	var titulo: HBoxContainer=ui.fila(panel)
	ui.boton(titulo,"Camillas",ui.alternar_terapias.bind(t.h.equipo.gladiadores.find(g)))
	ui.texto(titulo,"Pronóstico · "+g.nombre+"   /   Día %d"%GameState.datos.get("dia",1),"69271d",24).size_flags_stretch_ratio=2.4
	if g.ocupacion!="medico":
		var cama: Button=ui.boton(titulo,"Reposo gratis · 8 %",ui.ingresar_terapia.bind(g,"camilla",null))
		cama.disabled=not t.permite(g,"camilla")
		cama.size_flags_stretch_ratio=1.5
	ui.boton(titulo,"Salud e historial",ui.ver.bind(t.h.equipo.gladiadores.find(g),-11))
	ui.linea_curso(panel,"Trauma al volver · BD / BI = brazos derecho e izquierdo · PD / PI = piernas. Alta y fin de baja son días del calendario. * Puede volver herido.",ui.INK)
	ui.linea_curso(panel,"Sin combatir · +4 % HP al día fuera, +8 % en cama. Reposo gratis ocupa una cama 1 día. Tras el ingreso se proyecta la despensa real.",ui.INK)
	var ingresado: bool=g.ocupacion=="medico"
	if ingresado: ui.linea_curso(panel,"Ingreso en curso. Las alternativas simulan empezar hoy desde el estado actual. El ingreso se mantiene.","852c22")
	var cab: HBoxContainer=fila(ui,panel,"54331f")
	for campo: String in CAMPOS: celda(ui,cab,campo,"ffe8b5")
	var hoy: HBoxContainer=fila(ui,panel,"c9ad7b")
	celda(ui,hoy,"Hoy","4d2f19")
	celda(ui,hoy,"Baja médica" if g.salud.baja() else "Sin baja","702626")
	celda(ui,hoy,"—",ui.INK)
	celda(ui,hoy,str(g.hp_actual),ui.INK)
	for z: String in ZONAS: celda(ui,hoy,str(ceili(g.salud.puntos[z])),ui.INK)
	for i: int in 5: celda(ui,hoy,"—",ui.INK)
	var opciones: Array[String]=["reposo","hambre"]
	if ingresado: opciones.push_front("actual")
	if GameState.jornada.auxilio.disponible(g): opciones.append("triaje")
	for k: String in T.NOMBRES:
		if k!="camilla": opciones.append(k)
	for tipo: String in opciones:
		var r: HBoxContainer=fila(ui,panel,"efdeba" if panel.get_child_count()%2 else "e1c99e")
		celda(ui,r,TIPOS.get(tipo,T.NOMBRES.get(tipo,"")),ui.INK)
		var selector: OptionButton=null
		if tipo in ["rehab","cirugia"]:
			selector=OptionButton.new()
			selector.custom_minimum_size.y=70 if ui.piloto else 56
			selector.size_flags_horizontal=Control.SIZE_EXPAND_FILL
			selector.size_flags_stretch_ratio=ANCHOS[1]
			selector.fit_to_longest_item=false
			selector.clip_text=true
			r.add_child(selector)
			for z: String in ZONAS:
				if g.salud.puntos[z]<=0 or (tipo=="cirugia" and not g.salud.bajas.has(z)): continue
				selector.add_item(z.capitalize().replace("Brazo ","B. ").replace("Pierna ","P. ") if ui.piloto else z.capitalize())
				selector.set_item_metadata(selector.item_count-1,z)
			if selector.item_count==0:
				selector.add_item("—")
				selector.disabled=true
			selector.item_selected.connect(actualizar.bind(r,g,tipo,selector))
		else:
			celda(ui,r,g.zona_medica.capitalize() if tipo=="actual" else "—",ui.INK)
		celda(ui,r,str(T.PRECIOS.get(tipo,0)),ui.INK)
		for i: int in range(3,14): celda(ui,r,"—",ui.INK)
		if not ingresado and T.PRECIOS.has(tipo):
			var b: Button=ui.boton(r,"Ingresar · %d oro"%T.PRECIOS[tipo],ui.ingresar_terapia.bind(g,tipo,selector))
			if ui.piloto: b.theme_type_variation=&"Comprar"
			b.size_flags_stretch_ratio=ANCHOS[14]
			b.add_theme_font_size_override("font_size",20 if ui.piloto else 16)
			b.clip_text=true
			var parte: String=str(selector.get_selected_metadata()) if selector else ""
			b.disabled=not t.permite(g,tipo,parte)
			if t.h.nivel()<T.NIVEL[tipo]: b.text="Requiere Nv. %d"%T.NIVEL[tipo]
			elif not t.indicado(g,tipo,parte): b.text="No indicado"
			elif t.h.ocupadas()>=t.h.nivel(): b.text="Sin camas"
			elif t.h.equipo.dinero<T.PRECIOS[tipo]: b.text="Sin fondos"
			elif b.disabled: b.text="Evento pendiente"
		elif tipo=="triaje":
			var b: Button=ui.boton(r,"Iniciar",ui.accion_medica.bind(GameState.jornada.auxilio.triaje.bind(g),"Triaje iniciado"))
			if ui.piloto: b.theme_type_variation=&"Comprar"
			b.size_flags_stretch_ratio=ANCHOS[14]
		else:
			celda(ui,r,"Referencia" if ingresado and tipo!="actual" else "—",ui.INK)
		actualizar(0,r,g,tipo,selector)
		if tipo=="integral": r.name="UltimoTratamiento"
	if t.h.nivel()>=4:
		ui.linea_curso(panel,"Integral · −30 fatiga al alta. Los puntos sobrantes cubren próximos esfuerzos hasta 30, sin acumular reservas.",ui.INK)

static func actualizar(_indice: int,r: HBoxContainer,g: M.Gladiador,tipo: String,selector: OptionButton) -> void:
	var zona: String=str(selector.get_selected_metadata()) if selector else ""
	var a: Dictionary=P.calcular(GameState.jornada,g,tipo,zona)
	if a.is_empty():
		if r.get_child(14) is Label: r.get_child(14).text="No disponible"
		return
	r.get_child(3).text=str(a.hp)
	for i: int in 6:
		var n: float=a.trauma[ZONAS[i]]
		var l: Label=r.get_child(4+i)
		l.text=str(ceili(n)) if floorf(n)==n else "%.1f"%n
		l.add_theme_color_override("font_color",Color("932722" if n>=40 else "345332"))
	r.get_child(10).text="%d d"%a.estancia if a.estancia else "—"
	r.get_child(11).text=str(a.alta) if a.estancia else "—"
	r.get_child(12).text=str(a.fin_baja) if a.baja else "—"
	r.get_child(13).text=str(a.vuelta)+("*" if a.herido else "")
	if a.suspendido: r.get_child(0).text="Triaje suspendido"
