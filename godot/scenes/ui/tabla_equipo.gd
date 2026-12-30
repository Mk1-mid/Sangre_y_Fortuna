extends GridContainer

const M = preload("res://scripts/core/models.gd")
const V = preload("res://scenes/ui/vestidor.gd")
const CABECERA: Array[String] = ["Gladiador","Ranura","Sustituye","ATQ","AGI","CRIT","DEF","HP","Peso","Carga"]
const ANCHOS: Array[int] = [132,137,166,82,82,93,82,82,82,110]
var piloto: bool=false
var filas: int = 0

func _ready() -> void:
	columns = CABECERA.size()
	add_theme_constant_override("h_separation",1)
	add_theme_constant_override("v_separation",1)
	for nombre: String in CABECERA:
		rotulo(celda(),nombre,"ffdf97",17,false)

func celda() -> VBoxContainer:
	var indice: int = get_child_count()%columns
	var papel: PanelContainer = PanelContainer.new()
	var fondo: StyleBoxFlat = StyleBoxFlat.new()
	fondo.bg_color = Color("533020" if filas==0 else "efdfbd" if filas%2 else "e4cfa8")
	fondo.border_color = Color("ad793e" if filas==0 else "b79562")
	fondo.border_width_bottom = 2 if filas==0 else 1
	fondo.set_content_margin_all(4)
	papel.add_theme_stylebox_override("panel",fondo)
	papel.custom_minimum_size.x = ANCHOS[indice]
	papel.size_flags_horizontal = SIZE_EXPAND_FILL
	papel.size_flags_stretch_ratio = ANCHOS[indice]
	add_child(papel)
	var contenido: VBoxContainer = VBoxContainer.new()
	contenido.alignment = BoxContainer.ALIGNMENT_CENTER
	contenido.add_theme_constant_override("separation",0)
	papel.add_child(contenido)
	return contenido

func rotulo(p: Control, valor: String, tono: String = "372519", tam: int = 17, pixel: bool = false) -> void:
	var l: Label = Label.new()
	if pixel: l.theme_type_variation = &"Cifra"
	l.text = valor
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size",maxi(tam,20) if piloto else tam)
	l.add_theme_color_override("font_color",Color(tono))
	p.add_child(l)

func numero(antes: float, despues: float, unidad: String = "", inverso: bool = false) -> VBoxContainer:
	var c: VBoxContainer = celda()
	var delta: float = snappedf(despues-antes,0.01)
	rotulo(c,String.num(despues,2).trim_suffix(".0")+unidad,"302018",19,true)
	if delta:
		var tono: String = "355b38" if (delta>0)!=inverso else "913323"
		if get_node("/root/Ajustes").valores.contraste: rotulo(c,"Mejora" if (delta>0)!=inverso else "Penaliza",tono,16)
		rotulo(c,("+" if delta>0 else "−")+String.num(absf(delta),2).trim_suffix(".0"),tono,16,true)
	else:
		rotulo(c,"—","866b49",16)
	return c

func fila(g: M.Gladiador, copia: M.Gladiador, zona: String, reemplazo: String, aviso: String = "") -> void:
	filas += 1
	var nombre: VBoxContainer = celda()
	rotulo(nombre,g.nombre,"72291e",19)
	rotulo(nombre,g.tipo,"654423",15)
	rotulo(celda(),zona)
	rotulo(celda(),aviso if aviso else reemplazo,"6c4225",16)
	numero(g.ataque_total(),copia.ataque_total())
	numero(g.velocidad_total(),copia.velocidad_total())
	numero(g.critico,copia.critico,"%")
	numero(g.defensa_total(),copia.defensa_total())
	numero(g.hp+g.extra_hp(),copia.hp+copia.extra_hp())
	numero(g.peso_total(),copia.peso_total(),"",true)
	var carga: VBoxContainer = numero(V.carga(g),V.carga(copia),"%",true)
	var grado: int = copia.grado_carga()
	rotulo(carga,["Ligera","Equilibrada","Pesada","Sobrecarga","Exceso"][grado],"962722" if grado>=3 else "604726",14)
