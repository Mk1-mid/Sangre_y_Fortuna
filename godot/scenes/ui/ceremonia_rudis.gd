extends VBoxContainer

const R=preload("res://scripts/core/retiro.gd")
const Personal=preload("res://scripts/core/personal.gd")
const A=preload("res://scripts/core/apodos.gd")
const Arte=preload("res://scenes/arena/legionario.gd")
const ACCIONES: Dictionary={"libertad":"Conceder libertad","doctore":"Ofrecer puesto de Doctore","contrato":"Firmar contrato libre","ceremonia":"Último combate","rechazar":"Rechazar"}
var ui: Variant
var uid: String
var opciones: Dictionary
var aviso: Label
var confirmar: Button
var elegida: String=""

func construir(hub: Variant,g: R.M.Gladiador) -> void:
	ui=hub
	uid=g.uid
	var c: Dictionary=g.carrera
	var s: Dictionary=c.solicitud
	var p: VBoxContainer=ui.caja(self,"Papiro")
	var cab: HBoxContainer=ui.fila(p)
	cab.add_child(Arte.individual(g,4 if ui.piloto else 2))
	var titulo: VBoxContainer=VBoxContainer.new()
	titulo.size_flags_horizontal=SIZE_EXPAND_FILL
	titulo.size_flags_stretch_ratio=3
	cab.add_child(titulo)
	ui.texto(titulo,"La rudis   ·   "+A.nombre(g),"82271F",25)
	ui.linea_curso(titulo,"Petición del día %d   ·   %s   ·   %d victorias en %d duelos   ·   Prestigio %d"%[s.dia," / ".join(s.motivos),g.combates_ganados,g.combates_totales,A.P.valor(c)],ui.INK)
	if ui.amplio():
		ui.linea_curso(titulo,"«He peleado por esta casa. Hoy te pido la espada de madera y mi libertad.»","783722")
	var mencion: String=R.V.mencion(g)
	if mencion!="": ui.linea_curso(titulo,"En su recuperación   ·   "+mencion,"386446")
	ui.boton(cab,"Volver a la Villa",ui.mostrar.bind(0))
	var doc: Dictionary=R.profesor(g)
	var reserva: bool=GameState.datos.doctore.contratado or GameState.equipo.literas<3
	opciones={
		"libertad":"Retiro libre. +10 Honra y +5 moral al resto. Recuperas su equipo y plaza.",
		"doctore":"Libertad y retiro. +10 Honra y +5 moral. %s · %s · %s."%[Personal.CALIDAD[doc.nivel],doc.especialidad,"en reserva" if reserva else "titular"],
		"contrato":"Libertad irreversible. Conserva su plaza 30 días y cobra 20 de cada 100 de victoria. Luego se retira.",
		"ceremonia":"Libertad garantizada. Sin muerte ni nuevas lesiones. +10 Honra, otros +5 si gana y +5 moral al resto.",
		"rechazar":"−8 Honra, −20 moral para el solicitante y −5 al resto. Puede volver a pedir libertad."}
	var tabla: VBoxContainer=ui.caja(self,"Papiro")
	tabla.add_theme_constant_override("separation",4)
	for op: String in ACCIONES:
		var fila: HBoxContainer=ui.fila(tabla)
		var b: Button=ui.boton(fila,ACCIONES[op],seleccionar.bind(op))
		if op=="rechazar": b.theme_type_variation=&"Peligro"
		b.disabled=not g.libre() or ui.pendiente() or (op=="ceremonia" and (not g.apto() or g.grado_carga()==4))
		var l: Label=ui.texto(fila,opciones[op],ui.INK,17)
		l.clip_text=false
		l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		l.size_flags_stretch_ratio=3
	var pie: HBoxContainer=ui.fila(self)
	var nota: String="Elige una respuesta y confirma. Puedes volver a la Villa sin decidir."
	if not g.apto() or g.grado_carga()==4: nota="El duelo requiere alta médica y equipo sin exceso de carga."
	if not g.libre(): nota="La solicitud se conserva hasta que termine su ocupación."
	if ui.pendiente(): nota="Resuelve primero el evento del día."
	aviso=ui.texto(pie,nota,ui.GOLD,17)
	aviso.clip_text=false
	aviso.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	aviso.size_flags_stretch_ratio=3
	confirmar=ui.boton(pie,"Confirmar decisión",aceptar)
	confirmar.disabled=true

func seleccionar(op: String) -> void:
	elegida=op
	aviso.text=ACCIONES[op]+"   ·   "+opciones[op]
	confirmar.disabled=false

func aceptar() -> void:
	if not GameState.decidir_rudis(uid,elegida):
		aviso.text="No se pudo registrar la decisión. Revisa la disponibilidad y el guardado."
		return
	if elegida=="ceremonia":
		get_tree().change_scene_to_file("res://scenes/arena/arena.tscn")
	else:
		ui.seleccionado=0
		ui.mostrar(0,0,"Rudis · "+ACCIONES[elegida])
