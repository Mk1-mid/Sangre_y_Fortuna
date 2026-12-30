extends PanelContainer

const Mentor = preload("res://scenes/ui/mentor.gd")
const Registro = preload("res://scenes/ui/registro_apodos.gd")
const Arte = preload("res://scenes/arena/legionario.gd")
const Reclutas = preload("res://scripts/core/reclutamiento.gd")
const Contratos = preload("res://scripts/core/contratos.gd")
const Politica = preload("res://scripts/core/politica.gd")
const F = preload("res://scripts/combat/fighter.gd")
const RECLUTAR: int = -1
const DESPENSA: int = -2

const Piloto=preload("res://scenes/ui/tema_piloto.gd")
var piloto: bool=false
const UI = preload("res://scenes/ui/flujo.gd")

const C = preload("res://scripts/core/catalogo.gd")
const M = preload("res://scripts/core/models.gd")
const EquipoUI = preload("res://scripts/core/equipamiento.gd")
const Fisico = preload("res://scripts/core/dano_fisico.gd")
const Hab = preload("res://scripts/combat/habilidades.gd")
const Formacion = preload("res://scripts/core/formacion.gd")
const Tactica = preload("res://scripts/combat/fighter_ai.gd")
const Personal = preload("res://scripts/core/personal.gd")
const Calculo = preload("res://scripts/combat/damage_calculator.gd")
const Maestras = preload("res://scripts/combat/maestrias.gd")
const TABS: Array = ["LUDUS","MERCADO","ARENA","COMPETENCIA"]
const INK: String = "2B2118"
const GOLD: String = "D9A441"
var tab: int = 0
var sub: int = 0
var seleccionado: int = 0
var filtro: String = "Todas"
const Rasgo = preload("res://scripts/core/propiedades_arma.gd")
var familias: Array[int] = [0,0]
var grado: int = 0
var orden_precio: int = 0
var disponibles: bool = false
var comparar_id: String = ""
var scroll_catalogo: int = 0
const Taller = preload("res://scenes/ui/taller.gd")
const Dominio = preload("res://scripts/core/dominio.gd")
var id_forja: String = ""
var indice_forja: int = -1
var paciente_abierto: int = -1

func abrir_forja(id: String = "", indice: int = -1) -> void:
	id_forja = id
	indice_forja = indice
	mostrar(0,-10)

func confirmar_desmontaje(id: String,indice: int) -> void:
	var aviso_forja: ConfirmationDialog = ConfirmationDialog.new()
	aviso_forja.title = "Desmontar "+EquipoUI.Arsenal.modelo(id).modelo
	aviso_forja.dialog_text = "Se perderá un ejemplar y su mejora. Recibirás 1 × "+GameState.Forja.retorno(id)+"."
	aviso_forja.ok_button_text = "Desmontar"
	aviso_forja.cancel_button_text = "Cancelar"
	for b: Button in [aviso_forja.get_ok_button(),aviso_forja.get_cancel_button()]:
		b.custom_minimum_size = Vector2(180,70)
		b.gui_input.connect(func(ev: InputEvent) -> void:
			if ev.is_action_pressed("ui_cancel"):
				b.accept_event()
				aviso_forja.hide())
	aviso_forja.confirmed.connect(trabajar.bind(id,indice,"Desmontar"))
	aviso_forja.visibility_changed.connect(func() -> void:
		if not aviso_forja.visible: aviso_forja.queue_free())
	columna.add_child(aviso_forja)
	aviso_forja.popup_centered()
	aviso_forja.get_cancel_button().grab_focus()

func trabajar(id: String,indice: int,accion: String) -> void:
	var resultado: String = "No se pudo completar la operación"
	if GameState.forjar(id,indice,accion):
		resultado = EquipoUI.Arsenal.modelo(id).modelo+" · "+accion
		if accion=="Desmontar": resultado = "+1 "+GameState.Forja.retorno(id)
	id_forja = ""
	mostrar(0,-10,resultado)
const Vestidor = preload("res://scenes/ui/vestidor.gd")
var ranura_actual: String = ""
var ir_a_bolsa: bool = false

func elegir_ranura(k: String, abrir: bool = false) -> void:
	ir_a_bolsa = abrir
	ranura_actual = k
	comparar_id = ""
	mostrar(0,-2)
const GRUPOS: Array = [["Familias","Espadas y dagas","Hachas y mazas","Lanzas y tridentes","Sicas y falx","Secundarias"],["Protecciones","Cascos","Petos","Brazales","Grebas","Escudos"]]
const CATEGORIAS: Array[String] = ["Armas","Armaduras","Materiales","Utilizables"]
var categoria: String = ""
var aviso: String = ""
var columna: VBoxContainer
var centro: VBoxContainer

func _ready() -> void:
	AudioManager.ambiente("villa")
	GameState.iniciar()
	mostrar(0)

func amplio() -> bool:
	var area: Vector2 = get_viewport_rect().size
	return area.x>=1500 and area.y>=840

func fila(p: Control) -> HBoxContainer:
	var r: HBoxContainer = HBoxContainer.new()
	r.add_theme_constant_override("separation",20 if amplio() else 12)
	p.add_child(r)
	return r

func caja(p: Control, estilo: String = "") -> VBoxContainer:
	var panel: PanelContainer = PanelContainer.new()
	panel.theme_type_variation = estilo
	panel.size_flags_horizontal = SIZE_EXPAND_FILL
	p.add_child(panel)
	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation",14 if amplio() else 9)
	panel.add_child(v)
	if estilo == "Papiro":
		UI.grano(panel)
	return v

func texto(p: Control, s: String, color: String = "E0DDD5", tam: int = 18) -> Label:
	var l: Label = Label.new()
	if tam >= 24: l.theme_type_variation = &"Inscripcion"
	l.text = s
	l.add_theme_font_size_override("font_size",maxi(20,tam) if piloto else tam)
	l.add_theme_color_override("font_color",Color(color))
	l.size_flags_horizontal = SIZE_EXPAND_FILL
	l.clip_text = true
	p.add_child(l)
	return l

func boton(p: Control, s: String, accion: Callable, activo: bool = false) -> Button:
	var b: Button = Button.new()
	b.text = s
	if piloto and (s.begins_with("Confirmar") or s=="Adoptar apodo"): b.theme_type_variation=&"Comprar"
	b.custom_minimum_size.y = 70 if piloto else 56
	b.size_flags_horizontal = SIZE_EXPAND_FILL
	if p is HBoxContainer and amplio():
		b.size_flags_vertical = SIZE_SHRINK_CENTER
	b.toggle_mode = activo
	b.button_pressed = activo
	b.pressed.connect(accion)
	p.add_child(b)
	UI.tacto(b)
	return b

const Arbol = preload("res://scenes/ui/arbol_habilidades.gd")
var arbol: Arbol
var pergamino: VBoxContainer
var habilidad_seleccionada: String = ""
var aviso_curso: String = ""

func elegir_piloto(t: int,seccion: int) -> bool:
	return GameState.equipo!=null and ((t==0 and (seccion==0 or (amplio() and seccion not in [-1,-10]))) or (t==1 and seccion in [0,1,2,3]) or (amplio() and GameState.Campana.pendiente(GameState.datos)))

func mostrar(t: int, seccion: int = 0, mensaje: String = "") -> void:
	if t!=0 or seccion!=-5: paciente_abierto=-1
	if t!=0 or seccion!=-2: ranura_actual = ""
	if tab!=t or sub!=seccion: comparar_id = ""
	if tab!=t or sub!=seccion: habilidad_seleccionada = ""
	aviso_curso = mensaje
	var entrada: bool = columna == null
	var cambio: bool = tab != t or sub != seccion
	tab = t
	sub = seccion
	var salas: Dictionary = {-17:"atrio",-5:"hospital",-4:"barracas",-16:"atrio"}
	AudioManager.ambiente(salas.get(sub,"barracas" if sub>0 else "villa") if t==0 else "villa")
	if columna:
		remove_child(columna)
		columna.queue_free()
	piloto=elegir_piloto(t,seccion)
	columna = VBoxContainer.new()
	if piloto: columna.theme=Piloto.crear(theme)
	columna.add_theme_constant_override("separation",10 if piloto else 18 if amplio() else 12)
	add_child(columna)
	if SaveManager.fin_demo(GameState.datos.get("dia",1)):
		var cierre: VBoxContainer=caja(columna,"Pizarra")
		cierre.size_flags_vertical=SIZE_SHRINK_CENTER
		texto(cierre,"Sangre por Fortuna   ·   Fin de la demo",GOLD,36)
		texto(cierre,"Diez jornadas en "+GameState.perfil+"   ·   %d oro   ·   %d de honra"%[GameState.equipo.dinero,GameState.equipo.honra],GOLD,24)
		texto(cierre,"Gracias por jugar. Añade Sangre por Fortuna a tu lista de deseados en Steam.")
		boton(cierre,"Menú de inicio",func() -> void: get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")).grab_focus()
		return
	var top: HBoxContainer = fila(caja(columna))
	if piloto: top.add_theme_constant_override("separation",10)
	var e: M.Equipo = GameState.equipo
	if e:
		var h: int = e.honra
		var titulo: String = "Honorable" if h >= 80 else "Respetable" if h >= 60 else "Neutral" if h >= 40 else "Turbio" if h >= 20 else "Corrupto de Roma"
		var puntos: int = GameState.datos.get("puntos_liga",0)
		var liga: String = Reclutas.LIGAS[Reclutas.liga(puntos)]
		var dia: Label = texto(top,"DÍA  %d" % GameState.datos.get("dia",1),"E0DDD5",20)
		dia.theme_type_variation = &"Cifra"
		dia.custom_minimum_size.x = 85
		var oro: Label = texto(top,"◆  %d ORO" % e.dinero,GOLD,21)
		oro.theme_type_variation = &"Cifra"
		oro.custom_minimum_size.x = 170
		if piloto:
			var faltan: int=GameState.jornada.comensales(true).size()
			var comida: Button=boton(top,"Raciones  %d"%e.raciones+(" · %d con hambre"%faltan if faltan else ""),mostrar.bind(1,DESPENSA))
			comida.theme_type_variation=&"Filtro"
			comida.size_flags_stretch_ratio=1.35 if faltan else 1.0
		texto(top,"Honra  %d  ·  %s" % [h,titulo]).custom_minimum_size.x = 242 if piloto else 280
		texto(top,"Liga  ·  "+liga).custom_minimum_size.x = 150
		boton(top,"▤  Misiones",mostrar.bind(3,2)).disabled=GameState.Campana.pendiente(GameState.datos)
	boton(top,"Partidas",mostrar.bind(4),t == 4).disabled=GameState.Campana.pendiente(GameState.datos)
	var cab: HBoxContainer = fila(columna)
	cab.visible = not piloto and not (t==0 and sub in [-3,-16,-17])
	var titulo_ludus: String = {0:"Villa romana",-1:"Instalaciones",-5:"Enfermería",-7:"Personal",-8:"Personal",-9:"Personal",-10:"Forja"}.get(sub,"Barracas")
	texto(cab,[titulo_ludus,"Mercado","Arena","Competencia","Partidas"][t],GOLD,32)
	if e and t != 4:
		var hambre: int = GameState.jornada.comensales(true).size()
		var estado_comida: String = "Raciones  %d" % e.raciones
		if hambre: estado_comida += "   ·   %d con hambre" % hambre
		boton(cab,estado_comida,mostrar.bind(1,DESPENSA))
	var leyenda: Label = texto(cab,mensaje if mensaje else "SANGRE POR FORTUNA   /   "+GameState.perfil)
	if mensaje=="" and GameState.datos.get("corona",{}).get("estado","")=="sucesion":
		leyenda.text="Lanista · "+str(GameState.datos.corona.destino)+"   /   "+GameState.perfil
	leyenda.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	columna.add_child(scroll)
	centro = VBoxContainer.new()
	if not cab.visible: centro.size_flags_vertical = SIZE_EXPAND_FILL
	centro.size_flags_horizontal = SIZE_EXPAND_FILL
	centro.add_theme_constant_override("separation",10 if piloto else 16 if amplio() else 9)
	scroll.add_child(centro)
	if piloto and mensaje and sub!=-3: linea_curso(centro,mensaje,GOLD)
	if entrada:
		UI.aparecer(columna)
	elif cambio:
		UI.aparecer(centro)
	if e and (GameState.Campana.pendiente(GameState.datos) or (t==0 and sub==-18 and GameState.datos.has("corona"))):
		cab.visible=false
		var cierre: Variant=preload("res://scenes/ui/ceremonia_roma.gd").new()
		centro.add_child(cierre)
		if entrada or cambio: AudioManager.efecto("victoria")
		cierre.construir(self,GameState.datos.corona)
		Mandos.preparar(centro)
		return
	if not e or t == 4:
		partidas()
	else:
		match t:
			0: ludus(e)
			1: mercado(e)
			2: arena(e)
			3: competencia()
		var nav: HBoxContainer = fila(columna)
		if amplio(): nav.add_theme_constant_override("separation",24)
		for i: int in 4:
			var acceso: Button = boton(nav,TABS[i],mostrar.bind(i),t == i)
			acceso.theme_type_variation = &"Principal"
			acceso.custom_minimum_size.y = 80 if piloto else 66
	if e: Mentor.mostrar(self)
	Mandos.preparar(centro)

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
	boton(p,"Ajustes",preload("res://scenes/ui/ajustes.gd").abrir)
	boton(p,"Opciones de audio",func() -> void: mostrar(4,1))
	if GameState.equipo: boton(p,"Repetir tutorial",Mentor.cerrar.bind(self,"repetir"))
	if sub==1:
		AudioManager.controles(p)
		boton(p,"Volver a partidas",mostrar.bind(4))
		return
	boton(p,"Menú de inicio",func() -> void: get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn"))
	for nombre: String in UI.perfiles():
		boton(p,"Cargar   ·   "+nombre,cambiar.bind(nombre,false))

func fundar(nombre: String, era: bool=false) -> void:
	var ruta: String = SaveManager.ruta(nombre)
	if ruta=="" or FileAccess.file_exists(ruta):
		if not era: mostrar(4,0,"Elige un nombre válido y sin usar.")
		return
	preload("res://scenes/ui/creador.gd").new().abrir(self,nombre,escuela_lista,null,era)

func escuela_lista() -> void:
	seleccionado = 0
	mostrar(0)

func renombrar(g: M.Gladiador) -> void:
	preload("res://scenes/ui/creador.gd").new().abrir(self,GameState.perfil,mostrar.bind(0,sub,"Nombre guardado"),g)

func cambiar(nombre: String, crear: bool) -> void:
	if crear:
		fundar(nombre)
		return
	if UI.abrir(nombre,crear):
		seleccionado = 0
		mostrar(0)
	else:
		mostrar(4,0,"Nombre inválido, ocupado o partida dañada")

func barra(p: Control, nombre: String, valor: int, limite: int, color: String) -> void:
	var r: HBoxContainer = fila(p)
	var cifra: Label = texto(r,"%s   %d / %d" % [nombre,valor,limite],INK,16)
	cifra.theme_type_variation = &"Cifra"
	cifra.custom_minimum_size.x = 135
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
		estilo.set_corner_radius_all(5)
		estilo.bg_color = Color(color if k == "fill" else "C8B085")
		b.add_theme_stylebox_override(k,estilo)
	r.add_child(b)

var parcela: String = ""

func visitar(k: String) -> void:
	parcela = k
	match k:
		"barracas": mostrar(0,-4)
		"medico": mostrar(0,-5)
		_: mostrar(0,-1)

func contratar_personal(puesto: String,nombre: String) -> void:
	if GameState.jornada.formacion.personal.contratar(puesto,nombre):
		mostrar(0,sub,GameState.confirmar(nombre+" contratado"))
	else:
		mostrar(0,sub,"Revisa el oro y las ofertas disponibles")

func personal_ludus(e: M.Equipo) -> void:
	var indice: int = -7-sub
	var puesto: String = Personal.PUESTOS[indice]
	var f: Formacion = GameState.jornada.formacion
	var personal: Personal = f.personal
	var activo: Dictionary = personal.activos.get(puesto,{})
	var nav: HBoxContainer = fila(centro)
	for i: int in 3:
		boton(nav,Personal.TITULOS[i],mostrar.bind(0,-7-i),indice==i)
	boton(nav,"Volver",mostrar.bind(0,[-4,-5,-1][indice]))
	var panel: VBoxContainer = caja(centro,"Pizarra")
	var vacante: bool = indice==0 and not f.estado.contratado
	if indice==0:
		for ficha_doc: Dictionary in e.retirados:
			if not ficha_doc.has("reserva_doc"): continue
			var doc: Dictionary=ficha_doc.reserva_doc
			var accion_doc: String="Sustituir titular por" if not vacante else "Nombrar a"
			boton(panel,"%s %s  ·  %s  ·  %s"%[accion_doc,doc.nombre,Personal.CALIDAD[doc.nivel],doc.especialidad],ascender_liberto.bind(doc.uid)).disabled=pendiente() or f.nivel()<2
	if activo.is_empty():
		texto(panel,"Doctore · Puesto libre" if vacante else Personal.TITULOS[indice]+" del Ludus · Servicio base sin especialidad",GOLD,21)
	else:
		texto(panel,"%s  ·  %s  ·  Afinidad %d/100%s" % [activo.nombre,Personal.CALIDAD[activo.nivel],activo.afinidad,"  ·  Leal" if activo.afinidad>=70 else ""],GOLD,21)
		linea_curso(panel,Personal.efecto(activo),"E8D8B5")
	linea_curso(panel,"+5 de afinidad al día. A partir de 70 mejora la especialidad. Al sustituir al titular, el nuevo comienza en 0.","CDDAE2")
	var bloqueado: bool = indice==0 and f.nivel()<2
	if bloqueado: boton(centro,"Se requieren Barracas Nv. 2 · Ampliar literas",mostrar.bind(1,RECLUTAR))
	if pendiente(): boton(centro,"Resolver evento para contratar",mostrar.bind(3,3))
	texto(centro,"CANDIDATOS   ·   Próxima rotación el día %d   ·   Pago único" % (personal.ciclo()*3+4),GOLD)
	for c: Dictionary in personal.candidatos(puesto):
		var r: HBoxContainer = fila(caja(centro,"Papiro"))
		texto(r,c.nombre+"   ·   "+Personal.CALIDAD[c.nivel],INK,19).custom_minimum_size.x = 300
		linea_curso(r,Personal.efecto(c),INK)
		var pago: int = Personal.COSTES[c.nivel]
		var accion: String = "Contratar" if activo.is_empty() else "Sustituir"
		var b: Button = boton(r,"%s · %d oro" % [accion,pago],contratar_personal.bind(puesto,c.nombre))
		b.size_flags_horizontal = SIZE_SHRINK_END
		b.disabled = bloqueado or pendiente() or e.dinero<pago

func ascender_liberto(uid: String) -> void:
	mostrar(0,-7,"Nuevo Doctore" if GameState.decidir_rudis(uid,"promover") else "No se pudo nombrar al Doctore")

func ludus(e: M.Equipo) -> void:
	if sub==-16 and seleccionado>=0 and seleccionado<e.gladiadores.size() and e.gladiadores[seleccionado].carrera.has("solicitud"):
		var ceremonia: Variant=preload("res://scenes/ui/ceremonia_rudis.tscn").instantiate()
		centro.add_child(ceremonia)
		AudioManager.efecto("rudis")
		ceremonia.construir(self,e.gladiadores[seleccionado])
		return
	if sub in [0,-4]:
		for i: int in e.gladiadores.size():
			var solicitante: M.Gladiador=e.gladiadores[i]
			if solicitante.estado!="muerto" and solicitante.carrera.has("solicitud"):
				boton(centro,"RUDIS   ·   "+Registro.A.nombre(solicitante)+"   ·   Solicita su libertad",ver.bind(i,-16))
	if sub==-10:
		Taller.construir(self,id_forja,indice_forja)
		return
	if sub in [-7,-8,-9]:
		personal_ludus(e)
		return
	if sub==0: Registro.ceremonia(self,e)
	if GameState.resumen != "":
		var papel: VBoxContainer = caja(centro,"Papiro")
		var linea_dia: HBoxContainer = fila(papel)
		var nota: Label = texto(linea_dia,GameState.resumen,INK,18)
		nota.clip_text = false
		nota.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		nota.size_flags_stretch_ratio = 6
		if pendiente():
			boton(linea_dia,"Ver evento",mostrar.bind(3,3))
		boton(linea_dia,"Cerrar",papel.queue_free)
		GameState.resumen = ""
	if piloto and sub>0: navegacion_ficha()
	if sub in [-2,-3,-6,-11,-12,-13,-14,-15]:
		detalle(e.gladiadores[seleccionado])
		return
	if sub==-17:
		var atrio: Variant=preload("res://scenes/ui/memorial.tscn").instantiate()
		centro.add_child(atrio)
		atrio.abrir(self,e,GameState.datos.get("dia",1))
		return
	var jornada: HBoxContainer = fila(centro)
	jornada.visible=not (piloto and sub>0)
	if sub == 0:
		parcela = ""
		jornada.add_theme_constant_override("separation",10)
		var villa_nombre: Label=texto(jornada,"Villa romana",GOLD,26)
		villa_nombre.custom_minimum_size.x=206
		villa_nombre.size_flags_horizontal=SIZE_SHRINK_BEGIN
		boton(jornada,"Atrium",mostrar.bind(0,-17))
		boton(jornada,"Instalaciones",mostrar.bind(0,-1))
	else:
		boton(jornada,"Volver a la villa",mostrar.bind(0))
	boton(jornada,"Evento pendiente" if pendiente() else "Eventos",mostrar.bind(3,3))
	var descanso: Button=boton(jornada,"Pasar día" if piloto else "Descansar / Pasar día",pasar_dia)
	descanso.disabled=pendiente()
	if piloto: descanso.theme_type_variation=&"Auxiliar"
	if sub in [0,-4] and Reclutas.emergencia(e):
		boton(jornada,"Sin luchadores · Reclutar",mostrar.bind(1,RECLUTAR))
	elif sub == -4:
		boton(jornada,"Reclutar",mostrar.bind(1,RECLUTAR))
	if sub == -4: boton(jornada,"Doctore",mostrar.bind(0,-7))
	if sub == -5: boton(jornada,"Personal médico",mostrar.bind(0,-8))
	if sub == -1: boton(jornada,"Herreros",mostrar.bind(0,-9))
	if sub == 0:
		centro.size_flags_vertical = SIZE_EXPAND_FILL
		var villa: Variant = preload("res://scenes/ui/ludus_villa.tscn").instantiate()
		villa.visitar.connect(visitar)
		centro.add_child(villa)
		return
	if sub == -5:
		var salud: VBoxContainer = caja(centro,"Papiro")
		var h: Hospital=GameState.jornada.hospital
		var a: Rescate=GameState.jornada.auxilio
		var cabecera: HBoxContainer=fila(salud)
		texto(cabecera,"%s · Nv. %d · Camas %d/%d" % [Sala.TITULOS[h.nivel()],h.nivel(),h.ocupadas(),h.nivel()],INK,24)
		if h.precio()>0:
			boton(cabecera,"Mejorar · +1 cama · %d oro"%h.precio(),accion_medica.bind(h.mejorar,"Enfermería mejorada")).disabled=pendiente() or e.dinero<h.precio()
		var sala: Sala=Sala.new()
		sala.name="Valetudinarium"
		salud.add_child(sala)
		sala.preparar(e,h.nivel(),paciente_abierto)
		sala.elegido.connect(abrir_camilla)
		if paciente_abierto>=0 and paciente_abierto<e.gladiadores.size():
			var elegido: M.Gladiador=e.gladiadores[paciente_abierto]
			if elegido.libre() or elegido.ocupacion=="medico":
				RegistroMedico.construir(self,salud,elegido,GameState.jornada.tratamientos)
				enfocar_registro(salud.get_child(-1))
		var ayuda: HBoxContainer=fila(salud)
		if a.deuda()>0:
			texto(ayuda,"%s · Deuda %d oro · Vence día %d"%[a.patron,a.deuda(),a.registro.vence],INK)
		else:
			boton(ayuda,"%s · Pedir 100 oro · Devolver 120 en 10 días"%a.patron,accion_medica.bind(a.pedir,"Auxilio recibido · +100 oro")).disabled=pendiente()
		if a.registro.get("turnos",0)>0:
			texto(ayuda,"Trabajo comunitario · %d d para cobrar 40 oro"%a.registro.turnos,INK)
		elif a.emergencia():
			boton(ayuda,"Trabajo comunitario · 2 d · +40 oro · −3 honra",accion_medica.bind(a.trabajo,"Trabajo iniciado")).disabled=pendiente()
		texto(salud,"Triaje gratis con menos de 35 oro y sin luchadores libres con 75 % de HP y sin baja. Recupera 15 % de HP y 12 de trauma al día.",INK)
		for gladiador: M.Gladiador in e.gladiadores:
			var paciente: HBoxContainer = fila(salud)
			var beneficio: String = gladiador.beneficio_medico()
			var estado: String = "Baja médica" if gladiador.salud.baja() else gladiador.estado
			texto(paciente,gladiador.nombre+"   ·   "+Ajustes.estado(estado)+("\n"+beneficio if beneficio else ""),INK)
			var signos: VBoxContainer = VBoxContainer.new()
			signos.size_flags_horizontal=SIZE_EXPAND_FILL
			signos.custom_minimum_size.x=260
			paciente.add_child(signos)
			barra(signos,"HP",gladiador.hp_actual+gladiador.extra_hp(),gladiador.hp+gladiador.extra_hp(),"9E2A2B")
			if gladiador.ocupacion == "medico":
				texto(paciente,"Triaje en curso" if gladiador.razon_ocupacion=="triaje" else "Tratamiento · %d d" % gladiador.dias_ocupado,INK)
			elif gladiador.libre() and (gladiador.hp_actual < gladiador.hp or gladiador.salud.maximo()>0):
				if a.disponible(gladiador):
					boton(paciente,"Triaje gratis",accion_medica.bind(a.triaje.bind(gladiador),"Triaje iniciado"))
				else:
					boton(paciente,"Sin camas" if h.ocupadas()>=h.nivel() else "Curar · 35 oro",curar.bind(gladiador)).disabled = e.dinero < 35 or not h.admite(gladiador)
			boton(paciente,"Salud",ver.bind(e.gladiadores.find(gladiador),-11))
			var id_paciente: int=e.gladiadores.find(gladiador)
			boton(paciente,"Equipo y pociones",ver.bind(id_paciente,-2))
			if gladiador.estado=="muerto": boton(paciente,"Historial",ver.bind(id_paciente,-12))
			if gladiador.estado!="muerto":
				var info: HBoxContainer=fila(salud)
				var baja: int=gladiador.salud.dias(10) if gladiador.salud.baja() else 0
				if gladiador.ocupacion=="medico": baja=Pronostico.calcular(GameState.jornada,gladiador,"actual").get("baja",0)
				var detalle: String="Baja por trauma ≈ %d d · Estimación de recuperación"%baja if baja else "Sin baja por trauma"
				if gladiador.ocupacion=="medico":
					detalle=Terapias.NOMBRES.get(gladiador.razon_ocupacion,"Triaje")+"  "+gladiador.zona_medica.replace("_"," ")+"  ·  "+detalle
				linea_curso(info,detalle,INK)
				boton(info,"Historial médico",ver.bind(id_paciente,-12))
				if gladiador.libre() or gladiador.ocupacion=="medico":
					boton(info,"Cerrar tratamientos" if paciente_abierto==id_paciente else "Tratamientos",alternar_terapias.bind(id_paciente))

		boton(salud,"Ver utilizables",abrir_categoria.bind("Utilizables"))
		return
	if sub == -1:
		instalaciones()
		return
	if sub>0:
		var g: M.Gladiador = e.gladiadores[seleccionado]
		var lateral: VBoxContainer = caja(centro,"Pizarra")
		if piloto: lateral.add_theme_constant_override("separation",10)
		texto(lateral,g.nombre+"   /   Talentos   ·   %d puntos disponibles" % g.puntos_talento,GOLD,23)
		if not piloto: boton(lateral,"Habilidades y Doctore",mostrar.bind(0,-3))
		for rama: String in ["fuerza","resistencia","agilidad","tecnica"]:
			var n: int = g.arbol_talentos.get(rama,0)
			var pasos: PackedStringArray = []
			for i: int in 5:
				pasos.append("%d. %s" % [i+1,bonus_talento(rama,i)])
			var linea: HBoxContainer=fila(lateral) if piloto else null
			var destino: Control=linea if piloto else lateral
			var subir: Button=boton(destino,rama.capitalize().replace("Tecnica","Técnica")+"    "+"◆ ".repeat(n)+"◇ ".repeat(5-n),talento.bind(g,rama))
			subir.disabled = n >= 5 or g.puntos_talento < 1
			if piloto:
				subir.custom_minimum_size.x=290
				subir.size_flags_horizontal=SIZE_FILL
				subir.theme_type_variation=&"Comprar"
				var tabla: VBoxContainer=caja(linea,"Papiro")
				var niveles: HBoxContainer=fila(tabla)
				for j: int in 5:
					var paso: Label=texto(niveles,pasos[j],"355B38" if j<n else "852c22" if j==n else INK)
					paso.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
					paso.clip_text=false
					paso.custom_minimum_size.y=48
					paso.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
			else:
				linea_curso(lateral,"    ·    ".join(pasos),"E8D8B5")
		boton(lateral,"Volver al patio",mostrar.bind(0,-4))
		return
	centro.size_flags_vertical = SIZE_EXPAND_FILL
	var r: HBoxContainer = fila(centro)
	r.size_flags_vertical = SIZE_EXPAND_FILL
	var patio: Variant = preload("res://scenes/ui/ludus_barracas.tscn").instantiate()
	r.add_child(patio)
	patio.preparar(e)
	var panel: VBoxContainer = caja(r,"Papiro")
	panel.custom_minimum_size.x = 452 if piloto else 354
	panel.add_theme_constant_override("separation",11 if amplio() else 4)
	var vivos: Array[int] = []
	for i: int in e.gladiadores.size():
		if e.gladiadores[i].estado!="muerto": vivos.append(i)
	var plazas: int = e.espacios_totales
	var detalle_plazas: String = "%d literas" % (plazas/2) if plazas%2==0 else "%d plazas" % plazas
	texto(panel,"GLADIADORES   %d / %d    ·    %s" % [vivos.size(),plazas,detalle_plazas],INK,17)
	if vivos.is_empty():
		texto(panel,"Tu escuela necesita reclutas.",INK)
		boton(panel,"Reclutar en el Mercado",mostrar.bind(1,RECLUTAR))
		return
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.custom_minimum_size.y = 124 if amplio() else 76
	if amplio(): scroll.size_flags_vertical = SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(scroll)
	var lista: VBoxContainer = VBoxContainer.new()
	lista.add_theme_constant_override("separation",10 if amplio() else 4)
	lista.size_flags_horizontal = SIZE_EXPAND_FILL
	scroll.add_child(lista)
	var ficha_actual: VBoxContainer = VBoxContainer.new()
	ficha_actual.add_theme_constant_override("separation",10 if amplio() else 4)
	panel.add_child(ficha_actual)
	var opciones_patio: Dictionary = {}
	patio.elegido.connect(seleccionar_patio.bind(patio,ficha_actual,opciones_patio,scroll))
	for i: int in vivos:
		var g: M.Gladiador = e.gladiadores[i]
		var estado: String = patio.actividad(g)
		if not g.en_estudio.is_empty(): estado = "En formación"
		if g.dias_ocupado>0: estado += " · %d d" % g.dias_ocupado
		var b: Button = boton(lista,g.nombre+"   ·   "+estado,patio.elegido.emit.bind(i))
		b.clip_text = true
		b.toggle_mode = true
		b.add_theme_font_size_override("font_size",20 if piloto else 16)
		opciones_patio[i] = b
	patio.elegido.emit(seleccionado if seleccionado in vivos else vivos[0])

func seleccionar_patio(i: int,patio: Control,panel: VBoxContainer,opciones_patio: Dictionary,scroll: ScrollContainer) -> void:
	seleccionado = i
	patio.set("seleccionado",i)
	patio.queue_redraw()
	for indice: int in opciones_patio:
		opciones_patio[indice].set_pressed_no_signal(indice==i)
	scroll.ensure_control_visible.call_deferred(opciones_patio[i])
	for hijo: Node in panel.get_children():
		panel.remove_child(hijo)
		hijo.queue_free()
	var g: M.Gladiador = GameState.equipo.gladiadores[i]
	var identidad: Label=texto(panel,"%s  ·  %s  ·  Nv. %d  ·  Prestigio %d" % [Registro.A.nombre(g),g.tipo,g.nivel,Registro.A.P.valor(g.carrera)],INK,18)
	identidad.clip_text=false
	identidad.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	var condicion: HBoxContainer = fila(panel)
	var tono: String = "9E2A2B" if g.moral < 40 else "355B38" if g.moral >= 80 else INK
	texto(condicion,"Moral %d\n%s" % [g.moral,g.animo()],tono,16)
	var alivio: String = " · −%d próx." % g.balsamo if g.balsamo else ""
	texto(condicion,"Fatiga %d%s\n%s" % [g.fatiga,alivio,g.cansancio()],"9E2A2B" if g.fatiga >= 80 else "804313" if g.fatiga >= 60 else INK,16)
	if g.carrera.has("libertad"):
		texto(panel,"Liberto · %d días de contrato"%maxi(0,int(g.carrera.vence)-int(GameState.datos.dia)),INK,16)
	var datos: String = "%d años · %s" % [g.edad,g.potencial] if g.edad > 0 else ""
	if g.hambriento: datos += (" · " if datos else "")+"Hambre −10 RES"
	if datos: texto(panel,datos,"9E2A2B" if g.hambriento else INK,16)
	barra(panel,"HP",g.hp_actual+g.extra_hp(),g.hp+g.extra_hp(),"9E2A2B")
	barra(panel,"XP",g.xp,g.xp_para_siguiente_nivel(),"4E7A51")
	var a: HBoxContainer = fila(panel)
	boton(a,"Equipo",ver.bind(i,-2))
	boton(a,"Salud",ver.bind(i,-11))
	boton(a,"Talentos +%d" % g.puntos_talento,ficha.bind(i))
	var b: HBoxContainer = fila(panel)
	boton(b,"Habilidades",ver.bind(i,-3))
	boton(b,"Maestrías",ver.bind(i,-6))
	boton(b,"Carrera",ver.bind(i,-13))

func ver(i: int, pagina: int) -> void:
	seleccionado = i
	mostrar(0,pagina)

const Terapias = preload("res://scripts/core/tratamientos.gd")

func alternar_terapias(i: int) -> void:
	paciente_abierto=-1 if paciente_abierto==i else i
	mostrar(0,-5)

const RegistroMedico=preload("res://scenes/ui/registro_medico.gd")
const Sala=preload("res://scenes/ui/enfermeria.gd")
const Pronostico=preload("res://scripts/core/pronostico.gd")

func abrir_camilla(i: int) -> void:
	paciente_abierto=i
	mostrar(0,-5)

func enfocar_registro(panel: Control) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	if is_instance_valid(panel) and panel.is_inside_tree():
		var scroll: ScrollContainer=centro.get_parent()
		scroll.scroll_vertical+=roundi(panel.global_position.y-scroll.global_position.y)

func ingresar_terapia(g: M.Gladiador,tipo: String,zona: OptionButton) -> void:
	var parte: String=str(zona.get_selected_metadata()) if zona else ""
	var antes: int=g.hp_actual
	if GameState.jornada.tratamientos.ingresar(g,tipo,parte):
		paciente_abierto=-1
		mostrar(0,-5,GameState.confirmar(g.nombre+" · "+Terapias.NOMBRES[tipo]+" · HP %d → %d · Descansa para completar"%[antes,g.hp_actual]))

const Hospital = preload("res://scripts/core/enfermeria.gd")
const Rescate = preload("res://scripts/core/auxilio.gd")

func accion_medica(accion: Callable,mensaje: String) -> void:
	if accion.call(): mostrar(0,-5,GameState.confirmar(mensaje))

func curar(g: M.Gladiador) -> void:
	if GameState.jornada.curar(g):
		mostrar(0,-5,GameState.confirmar("Tratamiento de %d día(s)" % g.dias_ocupado))

func usar(g: M.Gladiador, id: String, quitar: bool, izquierda: bool = false) -> void:
	ranura_actual = ""
	comparar_id = ""
	var mensaje: String = EquipoUI.aplicar(GameState.datos,g,id,quitar,izquierda)
	mostrar(tab,3 if tab == 1 else -2,GameState.confirmar(mensaje))

func boton_izquierda(p: Control,g: M.Gladiador,id: String) -> void:
	if EquipoUI.ranura(id)!="weapon" and not EquipoUI.lateral(id): return
	var motivo: String = EquipoUI.bloqueo(g,id,true)
	var b: Button = boton(p,"Izquierda",usar.bind(g,id,false,true))
	b.disabled = motivo!=""
	b.tooltip_text = motivo
	b.size_flags_horizontal = SIZE_SHRINK_END

func navegacion_ficha() -> HBoxContainer:
	var nav: HBoxContainer = fila(centro)
	boton(nav,"Barracas",mostrar.bind(0,-4))
	boton(nav,"Equipo",elegir_ranura.bind(""),sub == -2)
	boton(nav,"Talentos",ficha.bind(seleccionado),sub>0)
	boton(nav,"Habilidades",mostrar.bind(0,-3),sub == -3)
	boton(nav,"Maestrías",mostrar.bind(0,-6),sub == -6)
	boton(nav,"Salud",mostrar.bind(0,-11),sub in [-11,-12,-14])
	boton(nav,"Carrera",mostrar.bind(0,-13),sub in [-13,-15])
	if piloto:
		nav.add_theme_constant_override("separation",8)
		for b: Button in nav.get_children(): b.theme_type_variation=&"Filtro"
	return nav

func detalle(g: M.Gladiador) -> void:
	var nav: HBoxContainer=navegacion_ficha()
	if sub==-15:
		Registro.lista(self,g)
		return
	if sub==-13:
		boton(nav,"Renombrar",renombrar.bind(g))
		preload("res://scenes/ui/ficha_carrera.gd").construir(self,g,GameState.datos.get("dia",1))
		return
	if sub in [-11,-12,-14]:
		var nivel: int = clampi(GameState.datos.get("facilities",{}).get("medico_nivel",1),1,5)
		preload("res://scenes/ui/ficha_salud.gd").new().construir(self,g,nivel,sub==-12)
		return
	if sub == -3:
		habilidades(g)
		return
	texto(centro,"%s   /   %s    ·    HP %d/%d    ATQ %d    DEF %.1f    AGI %.1f" % [g.nombre,g.tipo,g.hp_actual+g.extra_hp(),g.hp+g.extra_hp(),g.ataque_total(),g.defensa_total(),g.velocidad_total()],GOLD,22)
	if sub == -6:
		maestrias(g)
		return
	var equipo_visual: Vestidor = Vestidor.new()
	centro.add_child(equipo_visual)
	equipo_visual.construir(self,g)
	var practica: VBoxContainer = caja(centro,"Pizarra")
	boton(nav,"Dominio",enfocar_bolsa.bind(practica.get_parent()))
	var acceso: HBoxContainer = fila(practica)
	texto(acceso,"DOMINIO DE ARMAS",GOLD,19)
	boton(acceso,"Ir a la Forja",abrir_forja)
	var familias_vistas: Array = g.dominio.keys()
	for familia: String in [F.arma_para(g.tipo,g.weapon.arquetipo if g.weapon else ""),g.izquierda.arquetipo if g.izquierda else "",Dominio.DUAL]:
		if familia and familia not in familias_vistas: familias_vistas.append(familia)
	for familia: String in familias_vistas:
		linea_curso(practica,Dominio.resumen(g.dominio,familia),"E0DDD5")
	for lado: String in EquipoUI.RANURAS.keys()+["izquierda"]:
		var pieza_mod: Variant = g.get(lado)
		if pieza_mod and pieza_mod.modificacion:
			linea_curso(practica,("Mano secundaria" if lado=="izquierda" else EquipoUI.RANURAS[lado])+" · "+Taller.atributos(EquipoUI.id_de(pieza_mod.nombre),pieza_mod.serializar()),GOLD)
	for w: M.Weapon in [g.weapon,g.izquierda]:
		if w:
			var clave: String = EquipoUI.id_de(w.nombre)
			if clave: detalle_arma(centro,clave,w.cronica)
	if g.izquierda:
		var recarga: String = "1,2" if EquipoUI.id_de(g.izquierda.nombre)=="46" else "1,4"
		texto(centro,"Dual · Izquierda al 55% de daño y 65% de stamina · Recarga "+recarga+" s",GOLD)
	for efecto: String in g.pociones:
		texto(centro,"Próximo duelo   ·   +%d %s" % [g.pociones[efecto],EquipoUI.ATR[efecto]],GOLD)
	var acciones: HBoxContainer = fila(centro)
	texto(acciones,"INVENTARIO DEL LUDUS" if ranura_actual=="" else Vestidor.TITULOS[ranura_actual],GOLD)
	boton(acciones,"Volver al equipo",elegir_ranura.bind(""))
	var izq: bool = ranura_actual.ends_with("_izq")
	if ranura_actual:
		var pieza: Variant = g.get(ranura_actual)
		if ranura_actual=="escudo" and g.izquierda:
			pieza = g.izquierda
			izq = true
		if pieza:
			var clave: String = EquipoUI.id_de(pieza.nombre)
			if clave: boton(acciones,"Quitar · "+pieza.nombre,usar.bind(g,clave,true,izq))
	if comparar_id: vista_previa(centro,comparar_id,g)
	var cantidad_visible: int = 0
	for item: Array in C.ITEMS:
		var id: String = item[0]
		var cantidad: int = GameState.datos.get("inventario",{}).get(id,0)
		if cantidad < 1: continue
		var slot: String = EquipoUI.ranura(id)
		var lado: bool = ranura_actual.ends_with("_izq") or (ranura_actual=="escudo" and slot=="weapon")
		if ranura_actual and not (ranura_actual=="escudo" and slot=="weapon") and EquipoUI.destino_de(id,lado)!=ranura_actual: continue
		if ranura_actual=="escudo" and slot=="weapon" and EquipoUI.Arsenal.modelo(id).empunadura not in ["una_mano","secundaria","pareada"]: continue
		cantidad_visible += 1
		var r: HBoxContainer = fila(caja(centro,"Pizarra"))
		insignia(r,id)
		texto(r,"%s   × %d" % [item[1],cantidad])
		linea_curso(r,descripcion_copia(id),GOLD)
		var motivo: String = EquipoUI.bloqueo(g,id,lado)
		var accion: String = "Usar" if slot=="pocion" else "Equipar"
		if EquipoUI.lateral(id) and not ranura_actual: accion = "Derecha"
		if slot!="pocion": boton(r,"Comparar",comparar.bind(id),comparar_id==id)
		boton(r,motivo if motivo else accion,usar.bind(g,id,false,lado)).disabled = motivo!=""
		if not ranura_actual: boton_izquierda(r,g,id)
	if cantidad_visible==0: texto(centro,"Sin piezas disponibles en el inventario.")
	if ranura_actual or comparar_id or ir_a_bolsa:
		ir_a_bolsa = false
		enfocar_bolsa(acciones)
	boton(centro,"Ir al mercado",mostrar.bind(1))

func alternar(g: M.Gladiador, nombre: String) -> void:
	if GameState.duelo!=null or g not in GameState.equipo.gladiadores: return
	if g.cambiar_habilidad(nombre):
		mostrar(0,-3,GameState.confirmar(nombre))

func priorizar(g: M.Gladiador,nombre: String) -> void:
	if GameState.duelo!=null or g not in GameState.equipo.gladiadores: return
	if g.subir_prioridad(nombre):
		mostrar(0,-3,GameState.confirmar("Prioridad actualizada"))

func linea_curso(p: Control, s: String, tono: String) -> void:
	var l: Label = texto(p,s,tono,17)
	l.clip_text = false
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

func contratar_doctore() -> void:
	if GameState.jornada.formacion.contratar():
		mostrar(0,-3,GameState.confirmar("Doctore contratado"))

func estudiar(g: M.Gladiador,i: int) -> void:
	if GameState.jornada.formacion.iniciar(g,i):
		mostrar(0,-3,GameState.confirmar(g.nombre+" estudia "+g.en_estudio))

func habilidades(g: M.Gladiador) -> void:
	if Hab.arbol(g.tipo).is_empty(): return
	var panel: HBoxContainer = fila(centro)
	panel.size_flags_vertical = SIZE_EXPAND_FILL
	arbol = Arbol.new()
	panel.add_child(arbol)
	pergamino = caja(panel,"Papiro")
	pergamino.get_parent().custom_minimum_size.x = 450
	pergamino.get_parent().size_flags_horizontal = SIZE_FILL
	arbol.personal.connect(mostrar.bind(0,-7))
	arbol.elegido.connect(elegir_habilidad)
	arbol.iniciar(g,GameState.jornada.formacion,habilidad_seleccionada)

func elegir_habilidad(i: int) -> void:
	var g: M.Gladiador = arbol.alumno
	var h: Array = arbol.nodos[i]
	habilidad_seleccionada = h[0]
	for hijo: Node in pergamino.get_children():
		pergamino.remove_child(hijo)
		hijo.queue_free()
	var f: Formacion = arbol.cursos
	var titulo: String = "Legado" if i>=16 else Formacion.etiqueta(i)
	var categoria: String = Hab.categoria(g.tipo,h)
	texto(pergamino,g.nombre+"   ·   "+g.tipo+"   /   "+titulo+("   ·   "+categoria if titulo!=categoria else ""),INK,18)
	var cabecera: HBoxContainer = fila(pergamino)
	var icono: TextureRect = TextureRect.new()
	icono.custom_minimum_size = Vector2(60,60)
	icono.texture_filter = TEXTURE_FILTER_NEAREST
	icono.texture = Arbol.Iconos.obtener(g.tipo,i,h[0])
	cabecera.add_child(icono)
	texto(cabecera,h[0],"842A23",22)
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = SIZE_EXPAND_FILL
	pergamino.add_child(scroll)
	var p: VBoxContainer = VBoxContainer.new()
	p.size_flags_horizontal = SIZE_EXPAND_FILL
	scroll.add_child(p)
	if aviso_curso!="":
		linea_curso(p,aviso_curso,"814121")
		aviso_curso = ""
	if g.en_estudio!="":
		linea_curso(p,"%s · %d d restantes" % [g.en_estudio,g.dias_ocupado],"285D59")
	if f.nivel()<2:
		boton(pergamino,"Ampliar Barracas a Nv. 2",mostrar.bind(1,RECLUTAR))
	elif not f.estado.contratado:
		boton(pergamino,"Doctore base · %d oro" % Formacion.COSTE,contratar_doctore).disabled = GameState.equipo.dinero<Formacion.COSTE or pendiente()
	var etiquetas: Dictionary = {"FUERZA":"ATQ","HP_MAX":"HP","AGILIDAD":"AGI","DEFENSA":"DEF","CRITICO":"CRIT","ESQUIVA":"ESQ"}
	var bonos: PackedStringArray = []
	if h.size()>5 and h[5]!="": bonos.append(h[5])
	if h[0]=="Filo Envenenado": bonos.append("Al herir, veneno 6 s · 1 HP/s por carga (máx. 2) · −35% recuperación de stamina")
	for k: String in h[1]:
		bonos.append("%+.0f%% %s" % [h[1][k]*100,etiquetas[k]])
	if h[2]!="":
		if h.size()==5:
			bonos.append("HP ≤ %.0f%%" % (h[3]*100) if h[2]=="SALUD_BAJO" else "%d %s" % [h[3],h[2].to_lower().replace("_"," ").replace("criticos","críticos")])
		if h[4]>1 or not h[1].is_empty(): bonos.append("1 ataque" if h[4]==1 else "%d ataques" % h[4])
		if categoria=="Insignia" or h[0] in ["Superviviente","Segundo viento"]: bonos.append("Una vez por duelo")
		elif categoria=="Reactiva": bonos.append("Recarga %d s" % Hab.RECARGA_REACTIVA)
		else: bonos.append("Coste extra %d stamina · Recarga %d s" % [Hab.coste(h[0]),Hab.recarga(h[0])])
	linea_curso(p," · ".join(bonos),INK)
	var par: Array = arbol.pareja(i)
	if not par.is_empty():
		p.add_child(HSeparator.new())
		linea_curso(p,"Sinergia   ·   %s + %s" % [arbol.nodos[par[0]][0],arbol.nodos[par[1]][0]],"842A23")
		linea_curso(p,par[2],INK)
	if h[0] in g.aprendidas:
		linea_curso(p,"Cambio gratuito · Toca una ranura para revisar su técnica.","425839")
		if categoria=="Activa": linea_curso(p,"Prioridad en empate · "+" → ".join(g.activas_ordenadas()),INK)
		var grupo: String = Hab.grupo(g.tipo,h)
		var nombres: Array[String] = g.ranuras(grupo)
		var estado: bool = h[0] in nombres
		var lleno: bool = not estado and nombres.size()>=Hab.CUPOS[grupo]
		var accion: String = "Equipada · Quitar" if estado else "Disponible · Equipar"
		if lleno: accion = "Sin ranura · Quita otra"
		boton(pergamino,accion,alternar.bind(g,h[0]),estado).disabled = lleno
		if categoria=="Activa" and estado and g.activas_ordenadas().find(h[0])>0:
			boton(pergamino,"Subir prioridad",priorizar.bind(g,h[0]))
		return
	var req: Dictionary = Formacion.requisitos(g.tipo,i)
	var partes: PackedStringArray = []
	for k: String in req:
		partes.append("%s %d/%d" % [k.capitalize().replace("Tecnica","Técnica"),g.arbol_talentos.get(k,0),req[k]])
	if h[0]!=g.en_estudio:
		partes.append("%d oro · %d d" % [f.precio(i),f.dias(i,g.tipo)])
	if i>0: linea_curso(p,"Técnica previa · "+arbol.nodos[Formacion.anterior(i)][0],INK)
	linea_curso(p," · ".join(partes),"814121")
	var motivo: String = f.bloqueo(g,i)
	boton(pergamino,"Entrenar" if motivo=="" else motivo,estudiar.bind(g,i)).disabled = motivo!=""

func bonus_talento(rama: String,i: int) -> String:
	var par: Array = Calculo.RAMAS[rama][i]
	var nombres: Dictionary = {"ATK":"ATQ","DEFENSA":"DEF","SPD":"velocidad","CRITICO":"crítico","HP_MAX":"HP máx.","ESQUIVA":"esquiva","XP_BONUS":"XP"}
	var cuando: Dictionary = {"fuerza":" con HP > 50%","resistencia":" con HP < 30%","agilidad":" tras 3 esquivas hasta atacar","tecnica":" en combate"}
	return "+%.0f%% %s" % [par[1]*100,nombres[par[0]]] + (cuando[rama] if i==4 else "")

func maestrias(g: M.Gladiador) -> void:
	texto(centro,"MAESTRÍAS   /   NIVEL 5",GOLD,22)
	for rama: String in Maestras.NOMBRES:
		var nivel: int = g.arbol_talentos.get(rama,0)
		var r: HBoxContainer = fila(caja(centro,"Papiro"))
		texto(r,Maestras.NOMBRES[rama],INK,20)
		texto(r,bonus_talento(rama,4),INK).custom_minimum_size.x = 420
		texto(r,rama.capitalize()+"   ·   "+("Desbloqueada" if nivel >= 5 else "%d/5  ·  faltan %d" % [nivel,5-nivel]),INK)

func ficha(i: int) -> void:
	seleccionado = i
	mostrar(0,i+1)

func talento(g: M.Gladiador, rama: String) -> void:
	if g.puntos_talento<1 or g.arbol_talentos.get(rama,0)>=5: return
	g.arbol_talentos[rama] = g.arbol_talentos.get(rama,0)+1
	g.puntos_talento -= 1
	if not GameState.guardar():
		g.arbol_talentos[rama] -= 1
		g.puntos_talento += 1
		mostrar(0,sub,"No se pudo guardar")
	else:
		mostrar(0,sub)

func opciones(nombres: Array) -> HBoxContainer:
	var r: HBoxContainer = fila(centro)
	for i: int in nombres.size():
		boton(r,nombres[i],mostrar.bind(tab,i),sub == i)
	return r

func filtrar(tipo: String) -> void:
	filtro = tipo
	mostrar(1,sub)

func abrir_categoria(nombre: String) -> void:
	comparar_id = ""
	categoria = nombre
	mostrar(1,3)

func categoria_objeto(id: String) -> String:
	match EquipoUI.ranura(id):
		"weapon": return "Armas"
		"pocion": return "Utilizables"
		_: return "Armaduras"

func materiales_visibles(e: M.Equipo) -> PackedStringArray:
	var nombres: PackedStringArray = []
	for nombre: String in e.materiales:
		if e.materiales[nombre] > 0: nombres.append(nombre)
	nombres.sort()
	return nombres

func inventario(e: M.Equipo) -> void:
	var cantidades: Dictionary = {}
	var materiales: PackedStringArray = materiales_visibles(e)
	for nombre: String in materiales:
		cantidades["Materiales"] = int(cantidades.get("Materiales",0))+int(e.materiales[nombre])
	var bolsa: Dictionary = GameState.datos.get("inventario",{})
	for item: Array in C.ITEMS:
		var grupo: String = categoria_objeto(item[0])
		cantidades[grupo] = int(cantidades.get(grupo,0))+maxi(0,bolsa.get(item[0],0))
	if categoria.is_empty():
		categoria = "Armas"
		for grupo: String in CATEGORIAS:
			if cantidades.get(grupo,0)>0:
				categoria = grupo
				break
	var filtros: HBoxContainer = fila(centro)
	for grupo: String in CATEGORIAS:
		boton(filtros,"%s   ·   %d" % [grupo,cantidades.get(grupo,0)],abrir_categoria.bind(grupo),categoria==grupo)
	if categoria != "Materiales": return
	if materiales.is_empty():
		texto(centro,"No tienes materiales. Asigna gladiadores a la Cantera, Granja o Aserradero para obtenerlos.")
		return
	var tabla: VBoxContainer = caja(centro,"Papiro")
	for nombre: String in materiales:
		var r: HBoxContainer = fila(tabla)
		var origen: String = ""
		for k: String in GameState.jornada.MATERIALES:
			if nombre in GameState.jornada.MATERIALES[k]: origen = k.capitalize()
		texto(r,nombre,INK,21)
		texto(r,origen,"633b24",17)
		texto(r,"× %d" % e.materiales[nombre],INK,21).horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

func insignia(p: Control,id: String) -> void:
	var d: Dictionary = EquipoUI.DATOS[id]
	var tier: int = d.get("tier",1)
	var placa: PanelContainer = PanelContainer.new()
	var estilo: StyleBoxFlat = StyleBoxFlat.new()
	estilo.set_corner_radius_all(9)
	estilo.bg_color = Color("30231e")
	estilo.border_color = Color(["baac8b","71c4ad","aa98ee","ffc153"][tier-1])
	estilo.set_border_width_all(2)
	placa.add_theme_stylebox_override("panel",estilo)
	p.add_child(placa)
	var banda: HBoxContainer = fila(placa)
	var icono: TextureRect = TextureRect.new()
	icono.texture = Arte.pieza(id)
	icono.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icono.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icono.texture_filter = TEXTURE_FILTER_NEAREST
	icono.custom_minimum_size = Vector2(55,52)
	banda.add_child(icono)
	if not d.has("tipo"):
		texto(banda,"T%d" % tier,estilo.border_color.to_html(false),16).custom_minimum_size.x = 31

func contratar(id: String) -> void:
	var indice: int = GameState.reclutar(id)
	if indice < 0:
		mostrar(1,RECLUTAR,"No se pudo completar la contratación")
		return
	seleccionado = indice
	mostrar(0,-4,GameState.equipo.gladiadores[indice].nombre+" se unió al Ludus")
	renombrar(GameState.equipo.gladiadores[indice])

func ampliar() -> void:
	mostrar(1,RECLUTAR,"Dos plazas nuevas" if GameState.ampliar_barracas() else "No se pudo ampliar")

func reclutamiento(e: M.Equipo) -> void:
	var libres: int = Reclutas.plazas(e)
	var costo: int = Reclutas.costo_litera(e)
	var cabecera: HBoxContainer = fila(centro)
	var aviso_plazas: String = "%d plazas libres   ·   Nuevos candidatos cada día" % libres
	if not libres: aviso_plazas = "Barracas llenas · Amplía o libera plazas" if costo else "Barracas llenas · Libera una plaza"
	texto(cabecera,aviso_plazas,GOLD,20)
	if costo:
		boton(cabecera,"+2 plazas   ·   %d oro" % costo,ampliar).disabled = e.dinero < costo
	else:
		boton(cabecera,"Ver Barracas",mostrar.bind(0,-4))
	if Reclutas.emergencia(e) and not libres:
		texto(centro,"Los pacientes conservan su plaza. Pasa el día en la Villa para completar los tratamientos.")
	var lista: Array = Reclutas.disponibles(e)
	if lista.is_empty(): texto(centro,"No quedan candidatos hoy. Vuelve mañana.")
	var grid: GridContainer = GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation",20 if amplio() else 12)
	grid.add_theme_constant_override("v_separation",18 if amplio() else 12)
	centro.add_child(grid)
	for oferta: Dictionary in lista:
		var g: M.Gladiador = M.Gladiador.new(oferta.ficha)
		var precio: int = Reclutas.precio(e,oferta)
		var tarjeta: VBoxContainer = caja(grid,"Papiro")
		var linea: HBoxContainer = fila(tarjeta)
		var marco: Control = Control.new()
		marco.custom_minimum_size = Vector2(120,100)
		marco.texture_filter = TEXTURE_FILTER_NEAREST
		linea.add_child(marco)
		var actor: Arte = Arte.new()
		marco.add_child(actor)
		actor.preparar(g.tipo,false)
		actor.atuendo = EquipoUI.apariencia(g)
		actor.position = Vector2(48,95)
		var arma: String = F.arma_para(g.tipo,g.weapon.arquetipo if g.weapon else "")
		actor.posar("idle",0,arma,F.ALCANCES[arma],Vector2.RIGHT)
		var ficha_recluta: VBoxContainer = VBoxContainer.new()
		ficha_recluta.size_flags_horizontal = SIZE_EXPAND_FILL
		linea.add_child(ficha_recluta)
		texto(ficha_recluta,"%s   ·   %s   ·   Nv. %d" % [g.nombre,g.tipo,g.nivel],INK,21)
		texto(ficha_recluta,"%d años   ·   %s   ·   %s" % [g.edad,g.potencial,"Emergencia" if oferta.auxilio else g.weapon.nombre],"783520",17)
		texto(ficha_recluta,"HP %d   ATQ %d   DEF %.1f   FUE %.1f   AGI %.1f" % [g.hp,g.attack,g.defense,g.fuerza,g.agilidad],INK,16)
		var etiqueta: String = "Reclutar" if e.dinero >= precio else "Falta oro"
		if not libres: etiqueta = "Sin plazas"
		boton(tarjeta,"%s   ·   %d oro" % [etiqueta,precio],contratar.bind(oferta.id)).disabled = not libres or e.dinero < precio

func comprar_comida() -> void:
	var ok: bool = GameState.comprar_raciones()
	mostrar(1,DESPENSA,"Provisiones recibidas" if ok else "No se pudo completar la compra")

func despensa(e: M.Equipo) -> void:
	var j: Variant = GameState.jornada
	var consumo: int = j.comensales().size()
	var cosecha: int = j.produccion()
	var papel: VBoxContainer = caja(centro,"Papiro")
	texto(papel,"Despensa del Ludus   ·   %d raciones" % e.raciones,INK,25)
	texto(papel,"Granja Nv. %d   ·   +%d al día     /     %d gladiadores   ·   −%d al día" % [j.nivel("granja"),cosecha,consumo,consumo],INK,20)
	var balance: int = e.raciones+cosecha-consumo
	texto(papel,"Mañana quedarán %d raciones" % balance if balance >= 0 else "Mañana faltarán %d raciones" % (-balance),INK if balance >= 0 else "9E2A2B")
	var nombres: PackedStringArray = []
	for g: M.Gladiador in j.comensales(true): nombres.append(g.nombre)
	if nombres.size():
		var aviso_hambre: Label = texto(papel,"Con hambre (−10 % de resistencia máxima)   ·   "+", ".join(nombres),"9E2A2B")
		aviso_hambre.clip_text = false
		aviso_hambre.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	texto(papel,"Cada compra alimenta primero a quienes tienen hambre. El resto se guarda.",INK)
	var acciones: HBoxContainer = fila(papel)
	boton(acciones,"Comprar %d raciones   ·   %d oro" % [j.RACIONES_PACK,j.PRECIO_PACK],comprar_comida).disabled = e.dinero < j.PRECIO_PACK
	boton(acciones,"Ver Granja",visitar.bind("granja"))

func selector_mercado(p: Control,lista: Array,opcion: int,campo: String) -> void:
	var b: OptionButton = OptionButton.new()
	for opcion_texto: String in lista: b.add_item(opcion_texto)
	b.selected = opcion
	b.custom_minimum_size.y = 70 if piloto else 56
	b.size_flags_horizontal = SIZE_EXPAND_FILL
	b.item_selected.connect(func(i: int) -> void:
		comparar_id=""
		if campo=="clase": filtro="Todas" if i==0 else lista[i]
		elif campo=="familia": familias[sub] = i
		else: set(campo,i)
		mostrar(1,sub))
	p.add_child(b)

func coincide(id: String) -> bool:
	var d: Dictionary = EquipoUI.DATOS[id]
	if grado!=0 and grado!=d.tier: return false
	if disponibles and d.tier>GameState.datos.get("facilities",{}).get("herrero_nivel",1): return false
	var grupo: int = familias[sub]
	if grupo==0: return true
	if sub==1: return d.slot==["","casco","armor","brazo","pierna","escudo"][grupo]
	if grupo==5: return EquipoUI.Arsenal.modelo(id).empunadura in ["una_mano","secundaria","pareada"]
	return d.arquetipo in [[],["espada_corta","espada_larga","daga"],["hacha","hacha_grande","martillo","maza"],["lanza","tridente"],["sica","falx"]][grupo]

func comparar(id: String) -> void:
	if tab==1 and comparar_id=="": scroll_catalogo = centro.get_parent().scroll_vertical
	comparar_id = "" if comparar_id==id else id
	ir_a_bolsa = tab==0
	mostrar(tab,sub)
	if tab==1 and comparar_id=="":
		var actual: Control = centro
		await get_tree().process_frame
		await get_tree().process_frame
		if actual==centro: centro.get_parent().scroll_vertical = scroll_catalogo

func enfocar_bolsa(acciones: Control) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	if is_instance_valid(acciones) and acciones.get_parent()==centro:
		var scroll: ScrollContainer = centro.get_parent()
		scroll.scroll_vertical = int(acciones.position.y)

func detalle_arma(p: Control,id: String,h: Dictionary) -> void:
	var efecto: String = Rasgo.detalle(id)
	linea_curso(p,EquipoUI.Arsenal.modelo(id).modelo+" · "+Fisico.etiqueta(id)+(" · "+efecto if efecto else ""),GOLD)
	if EquipoUI.R.EFECTOS.has(id): linea_curso(p,EquipoUI.R.ficha(id,h),"E8D8B5")

const TablaEquipo = preload("res://scenes/ui/tabla_equipo.gd")

func descripcion_copia(id: String) -> String:
	var copias: Array = GameState.datos.get("reservas",{}).get(id,[])
	if copias and copias.back().get("modificacion",""):
		return Taller.atributos(id,copias.back())
	return EquipoUI.descripcion(id)

func vista_previa(p: Control,id: String, solo: M.Gladiador = null) -> void:
	var panel: VBoxContainer = caja(p,"Papiro")
	if not solo and not piloto: enfocar_bolsa(panel.get_parent())
	panel.add_theme_constant_override("separation",7)
	var titulo: HBoxContainer = fila(panel)
	insignia(titulo,id)
	var ficha_item: VBoxContainer = VBoxContainer.new()
	ficha_item.size_flags_horizontal = SIZE_EXPAND_FILL
	titulo.add_child(ficha_item)
	var descripcion: String = descripcion_copia(id) if solo or sub==3 else EquipoUI.descripcion(id)
	linea_curso(ficha_item,EquipoUI.Arsenal.modelo(id).modelo+"   ·   "+descripcion,"702819")
	var reservas: Array = GameState.datos.get("reservas",{}).get(id,[]) if solo or sub==3 else []
	if EquipoUI.ranura(id)=="weapon":
		var efecto: String = Rasgo.detalle(id)
		linea_curso(ficha_item,Fisico.etiqueta(id)+("   ·   "+efecto if efecto else ""),INK)
		if EquipoUI.R.EFECTOS.has(id):
			linea_curso(panel,EquipoUI.R.ficha(id,reservas.back().get("cronica",{}) if reservas else {}),INK)
	else:
		linea_curso(ficha_item,Fisico.proteccion(id),INK)
	if piloto and sub in [0,1]:
		var compra_actual: Button=ofrecer(titulo,C.ITEMS[int(id)-1])
		compra_actual.size_flags_horizontal=SIZE_SHRINK_END
		compra_actual.name="CompraComparada"
	boton(titulo,"Cerrar comparación",comparar.bind(id)).size_flags_horizontal = SIZE_SHRINK_END
	var tabla: TablaEquipo = TablaEquipo.new()
	tabla.piloto=piloto
	panel.add_child(tabla)
	var dual: bool = false
	for g: M.Gladiador in GameState.equipo.gladiadores:
		if g.estado=="muerto" or (solo and g!=solo): continue
		for izq: bool in [false,true]:
			if izq and not EquipoUI.lateral(id) and EquipoUI.ranura(id)!="weapon": continue
			if EquipoUI.bloqueo(g,id,izq)!="": continue
			var destino: String = EquipoUI.destino_de(id,izq)
			if solo and ranura_actual and ("escudo" if destino=="izquierda" else destino)!=ranura_actual: continue
			var anterior: Variant = g.get(destino)
			var copia: M.Gladiador = M.Gladiador.new(g.serializar())
			var bolsa: Dictionary = {"inventario":{}}
			if reservas: bolsa.reservas = {id:reservas.duplicate(true)}
			bolsa.inventario[id] = 1
			var mensaje: String = EquipoUI.aplicar(bolsa,copia,id,false,izq)
			var zona: String = "Mano secundaria" if destino=="izquierda" else EquipoUI.RANURAS[destino]
			if destino=="izquierda":
				dual = true
				if g.escudo: anterior = g.escudo
			if destino=="escudo" and g.izquierda: anterior = g.izquierda
			var reemplazo: String = anterior.nombre if anterior else "Libre"
			if EquipoUI.Arsenal.dos_manos(id) and (g.escudo or g.izquierda):
				reemplazo += " + "+(g.escudo.nombre if g.escudo else g.izquierda.nombre)
			tabla.fila(g,copia,zona,reemplazo,mensaje if bolsa.inventario[id]>0 else "")
	if tabla.filas==0:
		tabla.hide()
		linea_curso(panel,"Ningún gladiador compatible para esta selección.","90261c")
	else:
		linea_curso(panel,"Valor previsto arriba · Cambio debajo · Verde favorable · Rojo desfavorable"+("     /     Mano secundaria · 55 % de daño y 65 % de stamina" if dual else ""),INK)


func ofrecer(p: Control,item: Array) -> Button:
	var bloqueado: bool=item[3]>GameState.jornada.nivel("herrero")
	var precio: int=GameState.precio(item,false)
	var compra: Button=boton(p,"Herrero Nv. %d"%item[3] if bloqueado else "Comprar   %d oro"%precio,operar.bind(item,false))
	compra.theme_type_variation=&"Comprar"
	compra.disabled=bloqueado or precio>GameState.equipo.dinero
	return compra

func mercado(e: M.Equipo) -> void:
	if sub >= 4:
		var id_obj: String = str(sub-3)
		var p: VBoxContainer = caja(centro,"Pizarra")
		linea_curso(p,C.ITEMS[sub-4][1]+"   ·   "+descripcion_copia(id_obj),GOLD)
		if EquipoUI.ranura(id_obj)=="weapon": texto(p,Fisico.etiqueta(id_obj),GOLD,17)
		for g: M.Gladiador in e.gladiadores:
			var destino: HBoxContainer = fila(p)
			destino.add_child(Arte.individual(g,2))
			var motivo: String = EquipoUI.bloqueo(g,id_obj)
			if EquipoUI.lateral(id_obj) or (EquipoUI.ranura(id_obj)=="weapon" and EquipoUI.Arsenal.modelo(id_obj).empunadura=="secundaria"):
				texto(destino,g.nombre+" · "+g.tipo)
				if EquipoUI.lateral(id_obj): boton(destino,"Derecha",usar.bind(g,id_obj,false))
				boton_izquierda(destino,g,id_obj)
				continue
			if motivo:
				boton(destino,g.nombre+"   ·   "+motivo,usar.bind(g,id_obj,false)).disabled = true
				continue
			boton(destino,"%s   ·   HP %d/%d   ·   ATQ %d   DEF %.1f" % [g.nombre,g.hp_actual+g.extra_hp(),g.hp+g.extra_hp(),g.ataque_total(),g.defensa_total()],usar.bind(g,id_obj,false))
			boton_izquierda(destino,g,id_obj)
		boton(p,"Volver al inventario",mostrar.bind(1,3))
		return
	var nav: HBoxContainer = opciones(["Armas","Armaduras","Pociones","Inventario"])
	boton(nav,"Reclutar",mostrar.bind(1,RECLUTAR),sub == RECLUTAR)
	boton(nav,"Despensa" if piloto else "Raciones",mostrar.bind(1,DESPENSA),sub == DESPENSA)
	if sub == DESPENSA:
		despensa(e)
		return
	if sub == RECLUTAR:
		reclutamiento(e)
		return
	if piloto:
		nav.add_theme_constant_override("separation",10)
		for btn: Button in nav.get_children(): btn.theme_type_variation=&"Principal"
		var cabecera: HBoxContainer=fila(centro)
		texto(cabecera,"Mercado   /   "+("Comparación" if comparar_id else "Inventario" if sub==3 else "Catálogo"),GOLD,24)
		var regla: Label=texto(cabecera,"Honra  %+.0f %%     ·     Reventa al 50 %% del precio original"%((e.modificador_mercado()-1)*100),"E8D8B5")
		regla.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	if sub == 3:
		inventario(e)
		if categoria == "Materiales": return
		if comparar_id: vista_previa(centro,comparar_id)
	else:
		if sub in [0,1]:
			var orden: HBoxContainer = fila(centro)
			orden.add_theme_constant_override("separation",10)
			selector_mercado(orden,["Todas las clases"]+EquipoUI.CLASES,EquipoUI.CLASES.find(filtro)+1,"clase")
			selector_mercado(orden,GRUPOS[sub],familias[sub],"familia")
			selector_mercado(orden,["Todos los tiers","T1","T2","T3","T4"],grado,"grado")
			selector_mercado(orden,["Por tier","Precio ↑","Precio ↓","Peso ↑","Peso ↓"],orden_precio,"orden_precio")
			boton(orden,"Herrero disponible",func() -> void:
				disponibles = not disponibles
				comparar_id=""
				mostrar(1,sub),disponibles).theme_type_variation=&"Filtro"
			if comparar_id!="": vista_previa(centro,comparar_id)
	if comparar_id: texto(centro,"INVENTARIO" if sub==3 else "MERCANCÍA DISPONIBLE",GOLD,20)
	var hay: bool = false
	var ofertas: Array = C.ITEMS.duplicate()
	ofertas.sort_custom(func(a: Array,b: Array) -> bool:
		if sub in [0,1] and orden_precio!=0:
			var x: float = GameState.precio(a,false) if orden_precio<=2 else EquipoUI.DATOS[a[0]].get("peso",0)
			var y: float = GameState.precio(b,false) if orden_precio<=2 else EquipoUI.DATOS[b[0]].get("peso",0)
			if x!=y: return x<y if orden_precio in [1,3] else x>y
		return EquipoUI.DATOS[a[0]].get("tier",0) < EquipoUI.DATOS[b[0]].get("tier",0))
	for item: Array in ofertas:
		var n: int = GameState.datos.get("inventario",{}).get(item[0],0)
		var id: int = int(item[0])
		var historica: bool = EquipoUI.R.EFECTOS.has(item[0])
		if historica and sub!=3: continue
		var tipo: int = {"weapon":0,"pocion":2}.get(EquipoUI.ranura(item[0]),1)
		if (sub == 3 and (n <= 0 or categoria_objeto(item[0]) != categoria)) or (sub != 3 and sub != tipo):
			continue
		var clases: Array = EquipoUI.clases(item[0])
		if sub in [0,1] and filtro!="Todas" and filtro not in clases: continue
		if sub in [0,1] and not coincide(item[0]): continue
		hay = true
		var r: HBoxContainer = fila(caja(centro,"Papiro"))
		r.set_meta("oferta",item[0])
		insignia(r,item[0])
		var info: VBoxContainer = VBoxContainer.new()
		info.custom_minimum_size.x = 465
		info.size_flags_horizontal=SIZE_EXPAND_FILL
		info.size_flags_stretch_ratio=2.8
		r.add_child(info)
		var slot: String = EquipoUI.RANURAS.get(EquipoUI.ranura(item[0]),"Poción")
		if EquipoUI.lateral(item[0]): slot = EquipoUI.ranura(item[0]).capitalize()
		if EquipoUI.Arsenal.dos_manos(item[0]): slot = "Dos manos"
		elif tipo==0 and EquipoUI.Arsenal.modelo(item[0]).empunadura=="secundaria": slot = "Secundaria"
		if tipo!=2 and sub!=3: slot += " · Peso %.1f" % EquipoUI.DATOS[item[0]].peso
		texto(info,"%s  × %d   ·   %s" % [item[1],n,slot],INK,19)
		if historica:
			var copias: Array = GameState.datos.get("reservas",{}).get(item[0],[])
			texto(info,EquipoUI.descripcion(item[0])+" · Reliquia",INK,17)
			linea_curso(info,EquipoUI.R.ficha(item[0],copias.back().get("cronica",{}) if copias else {}),INK)
		elif sub==3:
			linea_curso(info,descripcion_copia(item[0]),INK)
		else:
			texto(info,"%s   ·   Herrero Nv. %d" % [EquipoUI.descripcion(item[0]),item[3]],INK,17)
		if tipo==0: texto(info,Fisico.etiqueta(item[0]),"793523",17)
		if tipo==0 and Rasgo.detalle(item[0])!="": texto(info,Rasgo.detalle(item[0]),"355B38",16)
		if tipo==1: texto(info,Fisico.proteccion(item[0]),"793523",16)
		texto(info,"Todas las clases" if clases.size()==5 else " · ".join(clases),"633b24",17)
		if tipo!=2: boton(r,"Comparar",comparar.bind(item[0]),comparar_id==item[0]).theme_type_variation=&"Auxiliar"
		if sub != 3:
			var rebaja: int = GameState.jornada.formacion.personal.descuento(item[0])
			if rebaja>0: texto(info,"Especialidad del herrero · −%d%%" % rebaja,"355B38",17)
			ofrecer(r,item)
		if not historica:
			var protegida: bool = n>0 and not GameState.Forja.vendible(GameState.datos,item[0])
			var venta: Button=boton(r,"Personalizada" if protegida else "Vender   %d oro" % GameState.precio(item,true),operar.bind(item,true))
			venta.theme_type_variation=&"Vender"
			venta.disabled=n==0 or protegida
		if sub == 3:
			boton(r,"Usar en…" if tipo == 2 else "Equipar a…",mostrar.bind(1,id+3))
	if not hay:
		texto(centro,"No tienes %s en el inventario." % categoria.to_lower() if sub == 3 else "Sin objetos para esta selección.")

func operar(item: Array, venta: bool) -> void:
	var posicion: int = centro.get_parent().scroll_vertical
	var ok: bool = GameState.comerciar(item,venta)
	mostrar(1,sub,("Venta" if venta else "Compra")+"  ·  "+item[1] if ok else "Operación cancelada")

	var lista: Control = centro
	await get_tree().process_frame
	await get_tree().process_frame
	if lista!=centro or not is_instance_valid(lista): return
	var tienda: ScrollContainer = lista.get_parent()
	tienda.scroll_vertical = posicion
	if Mandos.dispositivo=="": return
	for fila_item: HBoxContainer in lista.find_children("*","HBoxContainer",true,false):
		if fila_item.get_meta("oferta","")!=item[0]: continue
		for accion: Button in fila_item.get_children().filter(func(h: Node) -> bool: return h is Button):
			if accion.disabled: continue
			accion.grab_focus()
			tienda.ensure_control_visible(accion)
			return

func arena(e: M.Equipo) -> void:
	var activo: Dictionary = GameState.jornada.contratos.estado.activo
	if not activo.is_empty():
		var ficha: HBoxContainer = fila(centro)
		var aviso: Label = texto(ficha,"%s   ·   Hasta el día %d\n%s   ·   %s" % [activo.patricio,activo.vence,Contratos.objetivo(activo),Contratos.premio(activo)],GOLD,18)
		aviso.size_flags_stretch_ratio = 4
		boton(ficha,"Ver contrato",mostrar.bind(3,4))
	if pendiente():
		boton(centro,"Resolver el evento pendiente antes de combatir",mostrar.bind(3,3))
		return
	var final_roma: bool=GameState.Campana.disponible(GameState.datos)
	if final_roma:
		texto(centro,"Campeonato Final de Roma   ·   Vence en Legendaria para coronar tu escuela. Si pierdes puedes reintentarlo.",GOLD,19)
	elif not GameState.datos.has("corona"):
		texto(centro,"Campeonato Final de Roma   ·   Alcanza la liga Leyenda y gana en Legendaria.   %d / 500 pts"%GameState.datos.get("puntos_liga",0),GOLD,18)
	else:
		boton(centro,"Campeones de Roma   ·   Ver legado",mostrar.bind(0,-18))
	var nav: HBoxContainer = opciones(["Novato","Normal","Experto","Final · Legendaria" if final_roma else "Legendaria"])
	if activo.is_empty(): boton(nav,"Contratos",mostrar.bind(3,4))
	var p: VBoxContainer = caja(centro,"Pizarra")
	var puntos: int = [10,20,40,80][sub]
	texto(p,"ANÁLISIS PREVIO     /     Victoria +%d pts     ·     Derrota +%d pts" % [puntos,puntos/2],GOLD,22)
	texto(p,"Al caer, riesgo de muerte del %d%%. Si sobrevive, queda crítico." % (5 if sub == 2 else 10) if sub >= 2 else "Primera caída a 1 HP. Si ya está herido o crítico, al caer puede morir (5 %) o quedar crítico.")
	for g: M.Gladiador in e.gladiadores:
		var tarjeta: VBoxContainer = caja(p,"Papiro")
		var r: HBoxContainer = fila(tarjeta)
		r.add_child(Arte.individual(g,2))
		linea_curso(tarjeta,Tactica.ESTILOS.get(g.tipo,""),"674324")
		linea_curso(tarjeta,g.resumen_carga(),"932B25" if g.grado_carga()==4 else INK)
		var alta: String = ""
		if g.beneficio_medico()!="": alta = "\n"+g.beneficio_medico()
		var nombre_arena: Label=texto(r,Registro.A.nombre(g)+"\n"+g.tipo+" · Prestigio %d"%Registro.A.P.valor(g.carrera)+"\n"+g.condicion()+alta,INK,17)
		nombre_arena.custom_minimum_size.x=255
		nombre_arena.clip_text=false
		nombre_arena.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		texto(r,"HP %d/%d    ATQ %.1f    DEF %.1f\nResistencia máxima %d" % [g.hp_actual+g.extra_hp(),g.hp+g.extra_hp(),g.ataque_arena(),g.defensa_total(),g.resistencia()],INK,17).custom_minimum_size.x = 310
		texto(r,Ajustes.estado("Baja médica" if g.salud.baja() else g.estado+"   /   "+g.ocupacion),"9E2A2B" if g.hp_actual < g.hp or g.salud.baja() else "4E7A51")
		if g.hambriento: texto(r,"Hambre · −10 % RES","9E2A2B",16).custom_minimum_size.x = 160
		boton(r,"Disputar final" if final_roma and sub==3 else "Combatir",combatir.bind(e.gladiadores.find(g))).disabled = g.grado_carga()==4 or not g in GameState.jornada.aptos()

func firmar(id: String) -> void:
	var ok: bool = GameState.aceptar_contrato(id)
	mostrar(3,4,"Contrato firmado" if ok else "No se pudo firmar el contrato")

func contratos(p: VBoxContainer) -> void:
	var estado: Dictionary = GameState.jornada.contratos.estado
	var firmado: bool = not estado.activo.is_empty()
	var lista: Array = [estado.activo] if firmado else estado.ofertas
	texto(p,"Contrato activo" if firmado else "Ofertas del día   ·   Elige un patrocinador",GOLD,22)
	texto(p,"Solo cuenta la Arena oficial. Si vence un contrato firmado, pierdes %d de afinidad con su patrocinador." % Contratos.PENALIZACION)
	for c: Dictionary in lista:
		var papel: VBoxContainer = caja(p,"Papiro")
		var r: HBoxContainer = fila(papel)
		var detalle: VBoxContainer = VBoxContainer.new()
		detalle.size_flags_horizontal = SIZE_EXPAND_FILL
		detalle.size_flags_stretch_ratio = 4
		r.add_child(detalle)
		texto(detalle,"%s   ·   Hasta el día %d incluido" % [c.patricio,c.vence],"783520",17)
		texto(detalle,Contratos.objetivo(c),INK,21)
		texto(detalle,Contratos.premio(c),"355B38",18)
		if firmado:
			boton(r,"Ir a la Arena",mostrar.bind(2))
		else:
			boton(r,"Firmar",firmar.bind(c.id))

func pedir_favor(noble: Dictionary) -> void:
	var nota: String = GameState.jornada.politica.favor(noble,GameState.datos.get("dia",1))
	mostrar(3,0,GameState.confirmar(nota) if nota else "Necesitas un paciente en tratamiento")

func evento_politico(p: VBoxContainer,id: int) -> void:
	var pol: Politica = GameState.jornada.politica
	var dia: int = GameState.datos.get("dia",1)
	var noble: Dictionary = pol.referente(id,dia)
	var titulo: String = noble.nombre+"   ·   "+Politica.rango(noble.afinidad)
	if id == Politica.RUMOR: titulo += "   /   Rival: "+pol.nobles[dia%pol.nobles.size()].nombre
	texto(p,titulo,GOLD,20)
	if Politica.CRISIS.has(id):
		texto(p,Politica.CRISIS[id][3])
	var respuestas: Array = pol.opciones(id)
	for i: int in respuestas.size():
		if Politica.CRISIS.has(id) and i in [2,3]:
			boton(p,respuestas[i],mostrar.bind(3,i+3))
		else:
			var b: Button = boton(p,respuestas[i],resolver.bind(i))
			if Politica.CRISIS.has(id) and i < 2:
				b.disabled = (pol.e.dinero if i==0 else pol.e.raciones) < Politica.CRISIS[id][i]

func elegir_aporte(p: VBoxContainer) -> void:
	var id: int = GameState.datos.get("evento_pendiente",-1)
	boton(p,"Volver a las respuestas",mostrar.bind(3,3))
	if not Politica.CRISIS.has(id): return
	var dias: int = Politica.CRISIS[id][2]
	var pol: Politica = GameState.jornada.politica
	if sub == 6:
		texto(p,"Elige una instalación construida. Al ceder trabajadores ganas 2 de honra y 4 de afinidad.",GOLD)
		for k: String in Politica.RECURSOS:
			var ingreso: int = GameState.jornada.ingreso(k)
			var nota: String = "Sin construir" if ingreso == 0 else "Ya cedió trabajadores"
			if pol.disponible(k):
				nota = "%d → %d oro/día" % [ingreso,ingreso/2]
				if k=="granja": nota += " · −%d raciones/día" % GameState.jornada.nivel(k)
			boton(p,"%s   ·   %s   ·   %d días" % [k.capitalize(),nota,dias],resolver.bind(3,[],k)).disabled = not pol.disponible(k)
		return
	texto(p,"Elige 1 o 2 gladiadores. Cada uno regresará en %d días con +75 XP y +15 fatiga." % dias,GOLD)
	texto(p,"Por cada regreso ganas 2 de honra y 5 de afinidad. La escolta sigue consumiendo raciones.")
	var elegidos: Array[int] = []
	var enviar: Button = boton(p,"Enviar escolta",resolver.bind(2,elegidos,""))
	enviar.disabled = true
	var libres: Array = GameState.jornada.aptos()
	if libres.is_empty(): texto(p,"No hay gladiadores disponibles.")
	for g: M.Gladiador in libres:
		var indice: int = pol.e.gladiadores.find(g)
		var elegir: Button = boton(p,"%s   ·   %s   ·   Nv. %d" % [g.nombre,g.tipo,g.nivel],seleccionar_escolta.bind(indice,elegidos,enviar))
		elegir.toggle_mode = true
		elegir.set_meta("indice",indice)
		elegir.add_to_group("candidatos_escolta")

func seleccionar_escolta(indice: int, elegidos: Array[int], enviar: Button) -> void:
	if indice in elegidos: elegidos.erase(indice)
	elif elegidos.size() < 2: elegidos.append(indice)
	enviar.disabled = elegidos.is_empty()
	enviar.text = "Enviar escolta (%d/2)" % elegidos.size()
	for b: Button in get_tree().get_nodes_in_group("candidatos_escolta"):
		b.set_pressed_no_signal(b.get_meta("indice") in elegidos)
		b.disabled = elegidos.size()==2 and not b.button_pressed

func competencia() -> void:
	opciones(["Patricios","Top 10","Misiones  ·  23","Eventos  ·  %d" % C.EV.size(),"Contratos"])
	var p: VBoxContainer = caja(centro,"Pizarra")
	match sub:
		5,6: elegir_aporte(p)
		4: contratos(p)
		0:
			var dia: int = GameState.datos.get("dia",1)
			var desde: int = GameState.jornada.politica.estado.favor_desde
			texto(p,"Hostil ≤ −25   ·   Aliado ≥ 50   ·   Contratos aliados +25 oro   ·   Favor médico desde 80 de honra",GOLD)
			if dia < desde: texto(p,"Próximo favor disponible el día %d" % desde)
			var rivales: Array = GameState.datos.get("patricios",{}).get("patricios",[])
			if rivales.is_empty():
				texto(p,"No hay patricios registrados en esta partida.")
			var historial: Array = GameState.datos.get("patricios",{}).get("historial_npc",[])
			if historial.size(): texto(p,"Último duelo   ·   "+str(historial[-1]),GOLD)
			for rival: Dictionary in rivales:
				var r: HBoxContainer = fila(p)
				texto(r,rival.nombre+" · "+Politica.rango(rival.afinidad),GOLD,18)
				texto(r,"Honra %d    ·    Afinidad %+d    ·    Victorias %d" % [rival.honra,rival.afinidad,rival.victorias])
				if rival.afinidad >= 50 and GameState.equipo.honra >= 80 and dia >= desde:
					boton(r,"Favor · −1 día de Médico",pedir_favor.bind(rival))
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
				var meta: Array = progreso.metas[m[0]]
				var n: int = progreso.valor(m[0])
				var cobrada: bool = m[0] in progreso.p.cobradas
				var r: HBoxContainer = fila(p)
				texto(r,m[1],GOLD,21).custom_minimum_size.x = 350
				texto(r,"%d / %d   ·   %d oro   +%d XP" % [mini(n,meta[0]),meta[0],meta[1],meta[2]])
				var activa: bool = progreso.activa(m[0])
				boton(r,"Cobrada" if cobrada else "Reclamar" if activa else "Bloqueada",reclamar.bind(m[0])).disabled = cobrada or not activa or n < meta[0]
				var aviso: String = "" if activa or cobrada or m[0]=="auto_racha_10" else " · Cobra primero la misión anterior de esta cadena"
				texto(p,m[2]+aviso)
		3:
			if pendiente():
				var id: int = GameState.datos.evento_pendiente
				texto(p,"HOY    /    "+C.EV[id],GOLD,24)
				if Formacion.OPCIONES.has(id):
					for i: int in Formacion.OPCIONES[id].size():
						boton(p,Formacion.OPCIONES[id][i],resolver.bind(i))
				elif id >= Politica.SABOTAJE:
					evento_politico(p,id)
				else:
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
	if GameState.equipo.gladiadores[indice] not in GameState.jornada.aptos(): return
	if GameState.equipo.gladiadores[indice].grado_carga()==4: return
	GameState.duelo = GameState.Duelo.new(GameState.equipo.gladiadores[indice],indice,sub,-1,GameState.datos.get("dificultad_campana",1),GameState.datos.get("dia",1))
	get_tree().change_scene_to_file("res://scenes/arena/arena.tscn")

func instalaciones() -> void:
	var j: Variant = GameState.jornada
	if parcela in ["","herrero"]: boton(centro,"Forja · Personalizar y desmontar",abrir_forja)
	texto(centro,"El herrero debe alcanzar el nivel 2 para construir. Cada propiedad genera oro al pasar el día.",GOLD)
	for k: String in ["herrero","cantera","granja","aserradero"]:
		if parcela != "" and parcela != k: continue
		var r: HBoxContainer = fila(caja(centro,"Papiro"))
		var nivel: int = j.nivel(k)
		texto(r,k.capitalize()+"   ·   Nv. %d" % nivel,INK,22)
		var reduccion: int = j.politica.dias(k)
		var detalle_ingreso: String = "Equipo del mercado" if k == "herrero" else "+%d oro / día" % j.ingreso(k)
		if reduccion: detalle_ingreso += " · −50 %% base (%d d)" % reduccion
		texto(r,detalle_ingreso,INK)
		var precio: int = j.costo(k)
		var accion: String = "Construir" if nivel == 0 else "Mejorar"
		boton(r,"%s   %d oro" % [accion,precio] if precio else "Nivel máximo",construir.bind(k)).disabled = not precio or precio > GameState.equipo.dinero or (k != "herrero" and j.nivel("herrero") < 2)
		if k == "granja":
			texto(centro,"Granja   ·   %d raciones al día   ·   2 por nivel y 2 por trabajador asignado" % j.produccion(),GOLD)
		if k != "herrero" and nivel > 0:
			for g: M.Gladiador in j.aptos():
				var turno: HBoxContainer = fila(centro)
				texto(turno,g.nombre+"   ·   50 XP/día",GOLD)
				for dias: int in [1,3,5]:
					var riesgo: int = {1:5,3:12,5:20}[dias]
					boton(turno,"%d d   ·   riesgo %d%%" % [dias,riesgo],asignar.bind(k,g,dias)).disabled = pendiente()
	for g: M.Gladiador in GameState.equipo.gladiadores:
		if g.dias_ocupado > 0:
			var plazo: String = "1 día restante" if g.dias_ocupado == 1 else "%d días restantes" % g.dias_ocupado
			texto(centro,"%s   ·   %s   ·   %s" % [g.nombre,g.razon_ocupacion,plazo])
	var existencias: PackedStringArray = []
	for nombre: String in materiales_visibles(GameState.equipo):
		existencias.append("%s × %d" % [nombre,GameState.equipo.materiales[nombre]])
	var almacen: HBoxContainer = fila(centro)
	var resumen_materiales: Label = texto(almacen,"   ·   ".join(existencias) if existencias.size() else "Sin materiales almacenados")
	resumen_materiales.clip_text = false
	resumen_materiales.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	resumen_materiales.size_flags_stretch_ratio = 4
	boton(almacen,"Ver materiales",abrir_categoria.bind("Materiales"))
	if parcela == "herrero": boton(centro,"Ver armas del mercado",mostrar.bind(1,0))
	boton(centro,"Volver a barracas",mostrar.bind(0,-4))

func construir(k: String) -> void:
	if GameState.jornada.mejorar(k):
		mostrar(0,-1,GameState.confirmar(k.capitalize()+"   ·   mejora completada"))

func asignar(k: String, g: M.Gladiador, dias: int) -> void:
	if GameState.jornada.asignar(k,g,dias):
		mostrar(0,-1,GameState.confirmar(g.nombre+" asignado a "+k))

func pasar_dia() -> void:
	if pendiente(): return
	mostrar(0,0,"" if GameState.cerrar_dia(false) else "No se pudo guardar el día")

func resolver(op: int, elegidos: Array = [], instalacion: String = "") -> void:
	var nota: String = GameState.jornada.resolver(op,elegidos,instalacion)
	mostrar(3,3,GameState.confirmar(nota) if nota else "Revisa oro, honra o disponibilidad")

func reclamar(id: String) -> void:
	if GameState.progreso.cobrar(id):
		mostrar(3,2,GameState.confirmar("Recompensa recibida"))

