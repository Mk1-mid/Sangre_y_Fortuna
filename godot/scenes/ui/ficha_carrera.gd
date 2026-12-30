extends RefCounted

const A = preload("res://scripts/core/apodos.gd")
const M = preload("res://scripts/core/models.gd")
const TINTA: String = "783722"

static func renglon(ui: Variant,p: Control,pares: Array) -> void:
	var f: HBoxContainer = ui.fila(p)
	for par: Array in pares:
		ui.texto(f,par[0],TINTA,17)
		var valor: Label = ui.texto(f,str(int(par[1])) if par[1] is float else str(par[1]),ui.INK,18)
		if ui.piloto and valor.text.get_slice(" ",0).is_valid_float(): valor.theme_type_variation=&"Cifra"
		valor.clip_text=false
		valor.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		valor.size_flags_stretch_ratio=1.4

static func construir(ui: Variant,g: M.Gladiador,dia: int) -> void:
	var c: Dictionary = g.carrera
	var p: VBoxContainer = ui.caja(ui.centro,"Papiro")
	var falta: String = "Sin registro"
	var cab: HBoxContainer = ui.fila(p)
	var titulo: Label = ui.texto(cab,"%s   ·   %s   /   %s"%[g.nombre,g.tipo,g.uid],TINTA,25)
	titulo.size_flags_stretch_ratio=2
	ui.boton(cab,"Apodos   ·   %d"%c.get("apodos",{}).size(),ui.mostrar.bind(0,-15))
	renglon(ui,p,[["Prestigio","%d / 100"%A.P.valor(c)],["Rango",A.P.rango(c)],["Apodo",A.REGLAS[c.favorito][1] if A.REGLAS.has(c.get("favorito","")) else "Sin apodo"]])
	ui.boton(cab,"Marcas de carrera",ui.mostrar.bind(0,-14))
	renglon(ui,p,[["Ingreso","Día %d"%c.ingreso if c.has("ingreso") else falta],["Antigüedad","%d d"%(dia-int(c.ingreso)) if c.has("ingreso") else falta],["Adquisición","%d oro"%c.coste if c.has("coste") else falta]])
	renglon(ui,p,[["Combates",g.combates_totales],["Victorias",g.combates_ganados],["Derrotas",g.combates_perdidos]])
	renglon(ui,p,[["Oro generado",g.dinero_generado],["Último rival",c.get("ultimo",falta)],["Nivel",g.nivel]])
	if c.has("libertad"):
		ui.linea_curso(p,"Gladiador libre desde el día %d   ·   Retiro al día %d   ·   %d oro cobrado"%[c.libertad,c.vence,c.get("pagado",0)],TINTA)
	var total: Dictionary = g.salud.expediente.resumen(g.salud.historial)
	var graves: int = 0
	for h: Dictionary in g.salud.historial: graves+=int(h.gravedad>=3)
	var legado: bool = not c.has("ingreso")
	renglon(ui,p,[["Lesiones graves+",falta if legado and not g.salud.historial else graves],["Cirugías",falta if legado and not g.salud.expediente.ingresos else total.cirugias],["Días de baja",falta if legado and total.baja==0 else total.baja]])
	ui.texto(p,"ACTAS DE ARENA    ·    "+("Desde el día %d"%c.desde if c.has("desde") else falta),TINTA,20)
	for t: Dictionary in c.get("maestros",{}).values():
		ui.linea_curso(p,"Discípulo de "+t.nombre,TINTA)
	var historia: VBoxContainer=VBoxContainer.new()
	historia.visible=false
	ui.boton(p,"Crónica personal",func()->void: historia.visible=not historia.visible)
	p.add_child(historia)
	preload("res://scenes/ui/memorial.gd").relato(ui,historia,g.serializar())
	if not c.has("desde"): return
	renglon(ui,p,[["Racha / récord","%d / %d"%[c.racha,c.mejor]],["Victorias técnicas",c.tecnicas],["Entró herido y ganó",c.herido]])
	renglon(ui,p,[["Críticos",c.criticos],["Bloqueos",c.bloqueos],["Esquivas",c.esquivas]])
	renglon(ui,p,[["Daño causado","%.1f"%c.causado],["Daño recibido","%.1f"%c.recibido],["Remates zurdos",c.zurdo]])
	renglon(ui,p,[["Tras transferencia",c.transferencia],["Reliquias",", ".join(c.reliquias) if c.reliquias else "Ninguna"]])
	var lista: PackedStringArray = []
	for arma: String in c.armas: lista.append("%s × %d"%[arma,c.armas[arma]])
	var armas: Label = ui.texto(p,"Armas por duelo    ·    "+"    /    ".join(lista),TINTA)
	armas.clip_text=false
	armas.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
