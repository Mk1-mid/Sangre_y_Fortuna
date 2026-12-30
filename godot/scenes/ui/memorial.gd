extends VBoxContainer

const Registro=preload("res://scripts/core/memorial.gd")
const TITULOS: Dictionary={"combates_ganados":"Victorias","combates_totales":"Combates","mejor":"Racha","prestigio":"Prestigio"}
var archivo: Registro
var ui: Variant
var dia: int
var patio: Variant
var sala: int=0
var cuerpo: VBoxContainer
var botones: Array[Button]=[]

func abrir(hub: Variant,e: Registro.M.Equipo,hoy: int) -> void:
	ui=hub
	dia=hoy
	archivo=Registro.new(e)
	var cab: HBoxContainer=ui.fila(self)
	ui.boton(cab,"Villa",ui.mostrar.bind(0))
	if GameState.datos.has("corona"): ui.boton(cab,"Legado",ui.mostrar.bind(0,-18))
	ui.texto(cab,"Atrium de los Campeones",ui.GOLD,27).size_flags_stretch_ratio=2
	ui.texto(cab,"%s  ·  %d"%[Registro.ETAPAS[archivo.etapa],archivo.total],"E8D8B5",18).size_flags_stretch_ratio=1.9
	patio=preload("res://scenes/ui/atrio.gd").new()
	patio.etapa=archivo.etapa
	patio.placa.connect(func(pos: int)->void: ver(sala,pos))
	patio.custom_minimum_size.y=96
	add_child(patio)
	var fila: HBoxContainer=ui.fila(self)
	var inicial: int=-1
	for i: int in Registro.SALAS.size():
		var b: Button=ui.boton(fila,Registro.SALAS[i],ver.bind(i))
		b.toggle_mode=true
		b.add_theme_font_size_override("font_size",20 if ui.piloto else 17)
		botones.append(b)
		if inicial<0 and archivo.salas[i]: inicial=i
	cuerpo=VBoxContainer.new()
	add_child(cuerpo)
	ver(maxi(0,inicial))

func ver(i: int,pos: int=0) -> void:
	for n: Node in cuerpo.get_children():
		cuerpo.remove_child(n)
		n.queue_free()
	for k: int in botones.size(): botones[k].set_pressed_no_signal(k==i)
	var lista: Array=archivo.salas[i]
	sala=i
	patio.fichas=lista
	patio.cantidad=lista.size()
	patio.elegida=pos
	patio.queue_redraw()
	if not lista:
		ui.texto(cuerpo,"Aún no hay inscripciones en esta sala.","D9A441",21)
		return
	var fila: HBoxContainer=ui.fila(cuerpo)
	var nav: VBoxContainer=ui.caja(fila)
	var opciones: OptionButton=OptionButton.new()
	opciones.custom_minimum_size.y=70
	opciones.fit_to_longest_item=false
	for f: Dictionary in lista: opciones.add_item(f.nombre+" · "+f.id_gladiador)
	opciones.select(pos)
	opciones.item_selected.connect(func(j: int)->void: ver(i,j))
	nav.add_child(opciones)
	var pasos: HBoxContainer=ui.fila(nav)
	ui.boton(pasos,"Anterior",ver.bind(i,pos-1)).disabled=pos==0
	ui.boton(pasos,"Siguiente",ver.bind(i,pos+1)).disabled=pos+1==lista.size()
	ui.texto(nav,"Placa  %d / %d"%[pos+1,lista.size()],ui.GOLD)
	if i==5:
		for k: String in archivo.records:
			var r: Dictionary=archivo.records[k]
			ui.linea_curso(nav,"%s · %d · %s · %s"%[TITULOS[k],r.valor,r.f.nombre,r.f.id_gladiador],"E8D8B5")
	var p: VBoxContainer=ui.caja(fila,"Papiro")
	p.get_parent().size_flags_stretch_ratio=2.4
	var ficha: Dictionary=lista[pos]
	var cabecera: HBoxContainer=ui.fila(p)
	var huellas: Array=ficha.get("salud",{}).get("expediente",{}).get("narrativa",{}).get("marcas",[])
	cabecera.add_child(preload("res://scenes/arena/legionario.gd").efigie(preload("res://scenes/arena/fisonomia.gd").clave(ficha.id_gladiador,ficha.get("carrera",{}).get("aspecto",{})),huellas,3))
	ui.linea_curso(cabecera,Registro.nombre(ficha).to_upper(),"8A3422")
	for s: String in archivo.placa(ficha,dia): ui.linea_curso(p,s,ui.INK)
	relato(ui,p,ficha)

static func relato(hub: Variant,p: Control,f: Dictionary) -> void:
	hub.texto(p,"CRÓNICA   /   ACTAS DE LA ESCUELA","783722",18)
	if not f.get("carrera",{}).has("ingreso"): hub.linea_curso(p,"Antecedentes · Sin registro",hub.INK)
	for h: Array in Registro.C.leer(f):
		hub.linea_curso(p,("Día %d"%h[0] if h[0]>0 else "Sin registro")+"    ·    "+h[1],hub.INK)
