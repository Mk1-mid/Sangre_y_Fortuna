extends HBoxContainer

const Arte = preload("res://scenes/arena/legionario.gd")
const E = preload("res://scripts/core/equipamiento.gd")
const F = preload("res://scripts/combat/fighter.gd")
const Fisico = preload("res://scripts/core/dano_fisico.gd")
const M = preload("res://scripts/core/models.gd")
const TITULOS: Dictionary = {
	"casco":"Casco","armor":"Peto","weapon":"Mano der.","escudo":"Mano izq.",
	"brazo_der":"Brazal der.","brazo_izq":"Brazal izq.",
	"pierna_der":"Greba der.","pierna_izq":"Greba izq."
}
var actor: Arte = Arte.new()
var arma: String
var fase: int = 0

static func carga(g: M.Gladiador) -> float:
	return 100.0*g.peso_total()/maxf(1,g.fuerza)

static func estilo(g: M.Gladiador) -> String:
	var familia: String = g.weapon.arquetipo if g.weapon else ""
	if g.izquierda: return "Berserker" if familia=="hacha" else "Duelista"
	if familia in ["tridente","lanza"]: return "Controlador"
	if g.escudo: return "Legionario"
	if E.ocupa_ambas(g): return "Demoledor"
	return "Duelista" if g.weapon else "Estilo base"

func columna() -> VBoxContainer:
	var v: VBoxContainer = VBoxContainer.new()
	v.size_flags_horizontal = SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation",16 if get_viewport_rect().size.y>=840 else 8)
	add_child(v)
	return v

func ranura(ui: Control, p: Control, g: M.Gladiador, k: String) -> void:
	var obj: Variant = g.izquierda if k=="escudo" and g.izquierda else g.get(k)
	var valor: String = obj.nombre if obj else "Vacío"
	if k=="escudo" and not obj:
		if E.ocupa_ambas(g): valor = "Bloqueada · Dos manos"
		elif E.versatil(g): valor = "Libre · Versátil +5 %"
		elif not g.weapon: valor = "Sin arma principal"
		elif g.tipo=="Retiarius": valor = "Solo arma"
	var b: Button = ui.boton(p,TITULOS[k]+"\n"+valor,ui.elegir_ranura.bind(k))
	b.name = k
	b.size_flags_vertical = SIZE_EXPAND_FILL
	if ui.piloto: b.theme_type_variation=&"Ranura" if obj else &"Vacia"
	b.add_theme_font_size_override("font_size",20 if ui.piloto else 16)
	b.clip_text = true
	var id: String = E.id_de(obj.nombre) if obj else ""
	if id:
		b.icon = Arte.pieza(id)
		b.expand_icon = true
		b.add_theme_constant_override("icon_max_width",38)
		b.texture_filter = TEXTURE_FILTER_NEAREST
		b.add_theme_color_override("font_color",Color("ffcf74" if E.R.EFECTOS.has(id) else "fff3cf"))

func posar() -> void:
	actor.posar("idle",fase,arma,F.ALCANCES[arma],Vector2.RIGHT)
	actor.scale = Vector2(4,4)
	# Mantener la punta dentro del hueco entre casco y peto.
	if actor.arma.texture.get_width()*actor.arma.scale.x>30: actor.arma.rotation = -0.43
	fase = (fase+1)%4

func construir(ui: Control, g: M.Gladiador) -> void:
	add_theme_constant_override("separation",20 if ui.amplio() else 10)
	var izq: VBoxContainer = columna()
	for k: String in ["brazo_izq","escudo","pierna_izq"]: ranura(ui,izq,g,k)
	var medio: VBoxContainer = columna()
	medio.custom_minimum_size.x = 300
	ranura(ui,medio,g,"casco")
	var marco: Control = Control.new()
	marco.custom_minimum_size.y = 196
	marco.draw.connect(func() -> void:
		var pie: Vector2 = Vector2(roundf(marco.size.x*0.35),185)
		marco.draw_set_transform(pie,0,Vector2(1,0.14))
		marco.draw_circle(Vector2.ZERO,65,Color("160f0b"))
		marco.draw_arc(Vector2.ZERO,66,0,TAU,48,Color("926736"),2))
	medio.add_child(marco)
	marco.add_child(actor)
	actor.preparar(g.tipo,false)
	actor.atuendo = E.apariencia(g)
	arma = F.arma_para(g.tipo,g.weapon.arquetipo if g.weapon else "")
	marco.resized.connect(func() -> void: actor.position = Vector2(roundf(marco.size.x*0.35),188))
	posar()
	var reloj: Timer = Timer.new()
	add_child(reloj)
	reloj.timeout.connect(posar)
	reloj.start(0.29)
	ranura(ui,medio,g,"armor")
	var der: VBoxContainer = columna()
	for k: String in ["brazo_der","weapon","pierna_der"]: ranura(ui,der,g,k)
	var panel: VBoxContainer = ui.caja(self,"Pizarra")
	panel.custom_minimum_size.x = 310
	var tono: String = ["87ddae","e8d8b5","ffcb79","ff9977","ff766d"][g.grado_carga()]
	ui.texto(panel,estilo(g),ui.GOLD,23)
	ui.texto(panel,"Carga %.1f %% · %.2f / %.1f" % [carga(g),g.peso_total(),g.fuerza],tono,17).theme_type_variation = &"Cifra"
	var barra: ProgressBar = ProgressBar.new()
	barra.show_percentage = false
	barra.custom_minimum_size.y = 10
	var relleno: StyleBoxFlat = StyleBoxFlat.new()
	relleno.bg_color = Color(tono)
	barra.add_theme_stylebox_override("fill",relleno)
	barra.value = carga(g)
	panel.add_child(barra)
	ui.linea_curso(panel,g.resumen_carga().get_slice("   ·   ",1),tono)
	var r: Vector3 = Fisico.resistencia(actor.atuendo)
	ui.texto(panel,"Protección física",ui.GOLD,17)
	ui.texto(panel,"Corte %+.1f%% · Punta %+.1f%% · Golpe %+.1f%%" % [r.x,r.y,r.z],"E0DDD5",15)
	ui.linea_curso(panel,"Toca una ranura para cambiar la pieza.","d2bb98")
	var nav: HBoxContainer = ui.fila(panel)
	ui.boton(nav,"Inventario",ui.abrir_categoria.bind("Armas"))
	ui.boton(nav,"Comparar",ui.elegir_ranura.bind("",true))
