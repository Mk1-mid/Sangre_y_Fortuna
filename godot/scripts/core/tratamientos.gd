extends RefCounted

const H = preload("res://scripts/core/enfermeria.gd")
const M = H.M
const L = preload("res://scripts/core/lesiones.gd")
const Esp = preload("res://scripts/core/especialidades_medicas.gd")
const NOMBRES: Dictionary={"camilla":"Reposo en cama","curacion":"Estándar","campana":"Cura de campaña","rehab":"Rehabilitación","cirugia":"Cirugía","integral":"Integral"}
const PRECIOS: Dictionary={"camilla":0,"curacion":35,"campana":25,"rehab":50,"cirugia":90,"integral":120}
const NIVEL: Dictionary={"camilla":1,"curacion":1,"campana":1,"rehab":2,"cirugia":3,"integral":4}
const HP: Array[int]=[0,35,36,37,38,40]
var h: H

func _init(hospital: H) -> void:
	h=hospital

func medico() -> Dictionary:
	return h.datos.get("personal",{}).get("medico",{})

func duracion(tipo: String) -> int:
	if tipo=="camilla": return 1
	if tipo=="integral": return 3
	if tipo=="campana" or (tipo=="curacion" and h.nivel()>=4): return 1
	return 2

func permite(g: M.Gladiador,tipo: String,zona: String="") -> bool:
	return indicado(g,tipo,zona) and h.admite(g) and h.equipo.dinero>=PRECIOS[tipo]

func indicado(g: M.Gladiador,tipo: String,zona: String) -> bool:
	if not NOMBRES.has(tipo) or h.nivel()<NIVEL[tipo]: return false
	if tipo=="cirugia": return g.salud.bajas.has(zona)
	if tipo=="rehab": return g.salud.puntos.get(zona,0)>0
	if zona!="" or (tipo=="campana" and g.salud.baja()): return false
	return g.hp_actual<g.hp or g.salud.maximo()>0 or (tipo=="integral" and g.fatiga>0)

func ingresar(g: M.Gladiador,tipo: String,zona: String="") -> bool:
	if not permite(g,tipo,zona): return false
	h.equipo.dinero-=PRECIOS[tipo]
	g.salud.expediente.abrir(h.datos.get("dia",1),tipo,zona,PRECIOS[tipo],medico(),g.salud.puntos,g.salud.historial)
	aplicar_ingreso(g,tipo,zona)
	return true

func migrar(g: M.Gladiador) -> void:
	if g.ocupacion!="medico" or g.salud.expediente.activo(): return
	var tipo: String=str(g.razon_ocupacion) if g.razon_ocupacion else "desconocido"
	g.salud.expediente.abrir(h.datos.get("dia",1),tipo,g.zona_medica,PRECIOS.get(tipo,0),medico(),g.salud.puntos,g.salud.historial,true)

func aplicar_ingreso(g: M.Gladiador,tipo: String,zona: String) -> void:
	var porcentaje: int=HP[h.nivel()]
	if tipo=="campana": porcentaje=25+Esp.valor(medico(),5)
	if tipo=="integral": porcentaje=100
	porcentaje+=Esp.valor(medico(),3)
	if tipo=="camilla": porcentaje=0
	g.hp_actual=mini(g.hp,g.hp_actual+floori(g.hp*porcentaje/100.0))
	g.estado="sano" if g.hp_actual>=g.hp*0.75 else "herido"
	g.ocupacion="medico"
	g.razon_ocupacion=tipo
	g.zona_medica=zona
	g.dias_ocupado=duracion(tipo)

func recuperar(salud: L.Salud,tipo: String,zona: String) -> void:
	if tipo=="camilla":
		salud.recuperar(false,"disponible",null,false,h.nivel())
		return
	var c: Dictionary=medico()
	var base: float=5 if tipo=="campana" else L.MEDICO[h.nivel()]
	for parte: String in salud.puntos:
		var cantidad: float=base
		if parte=="cabeza": cantidad+=Esp.valor(c,2)
		elif parte!="torso": cantidad+=Esp.valor(c,0)
		if salud.bajas.has(parte): cantidad*=1+Esp.valor(c,1)/100.0
		elif L.Salud.grado(salud.puntos[parte]) in [1,2]: cantidad+=Esp.valor(c,4,true)
		if parte==zona: cantidad+=25 if tipo=="cirugia" else 15 if tipo=="rehab" else 0
		salud.sanar(parte,cantidad)

# Tras el alta se presupone reposo alimentado, sin contratar otro ingreso.
func dias_baja(g: M.Gladiador) -> int:
	var copia: L.Salud=L.Salud.new(g.salud.serializar())
	var dias: int=0
	while copia.baja():
		if g.ocupacion=="medico" and g.razon_ocupacion=="triaje":
			copia.recuperar(false,"medico","triaje",false,h.nivel())
		elif g.ocupacion=="medico" and dias<g.dias_ocupado:
			recuperar(copia,str(g.razon_ocupacion),g.zona_medica)
		else:
			copia.recuperar(false,"disponible",null,false,h.nivel())
		dias+=1
	return dias
