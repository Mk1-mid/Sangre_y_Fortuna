extends RefCounted

const Esp=preload("res://scripts/core/especialidades_medicas.gd")
var ingresos: Array=[]
var dias_baja: int=0
var narrativa: Dictionary={}

func _init(datos: Dictionary={}) -> void:
	ingresos=datos.get("ingresos",[]).duplicate(true)
	dias_baja=datos.get("dias_baja",0)
	narrativa=datos.get("narrativa",{}).duplicate(true)

func serializar() -> Dictionary:
	return {"version":1,"ingresos":ingresos.duplicate(true),"dias_baja":dias_baja,"narrativa":narrativa.duplicate(true)}

func activo() -> bool:
	return not ingresos.is_empty() and ingresos.back().estado=="curso"

func abrir(dia: int,tipo: String,zona: String,oro: int,medico: Dictionary,puntos: Dictionary,lesiones: Array,legado: bool=false) -> void:
	if activo(): return
	var origen: Dictionary={}
	for i: int in lesiones.size():
		var parte: String=lesiones[i].zona
		if puntos.get(parte,0)>0: origen[parte]=i
	if ingresos and ingresos.back().seguimiento:
		ingresos.back().seguimiento=false
		ingresos.back().continuacion=ingresos.size()+1
	ingresos.append({"id":ingresos.size()+1,"inicio":dia,"tipo":tipo,"zona":zona,"oro":oro,
		"legado":legado,"estado":"curso","alta":0,"estancia":0,"baja":0,"seguimiento":false,
		"fin_baja":0,"equipo":[],"lesiones":origen,"entrada":puntos.duplicate()})
	profesional(dia,medico)

func profesional(dia: int,medico: Dictionary) -> void:
	if not activo(): return
	var registro: Dictionary=ingresos.back()
	var equipo: Array=registro.equipo
	var rama: int=medico.get("rama_medica",-1)
	var nombre: String=medico.get("nombre","Servicio base")
	if registro.tipo=="triaje":
		nombre="Triaje gratuito"
		rama=-1
	var uid: String=medico.get("id_medico",nombre)
	if equipo and equipo.back().get("id_medico",equipo.back().nombre)==uid and equipo.back().rama==rama: return
	equipo.append({"id_medico":uid,"desde":dia,"nombre":nombre,"rama":rama,
		"especialidad":Esp.NOMBRES[rama] if rama>=0 else "—"})

# Una sola jornada por gladiador aunque haya varias zonas de baja.
func jornada(dia: int,baja_inicial: bool,baja_final: bool,combatio: bool) -> void:
	var contar: bool=baja_inicial and not combatio
	if contar: dias_baja+=1
	if ingresos.is_empty(): return
	var r: Dictionary=ingresos.back()
	if activo(): r.estancia+=1
	elif not r.seguimiento: return
	if contar: r.baja+=1
	if baja_inicial and not baja_final:
		r.fin_baja=dia
		r.seguimiento=false

func cerrar(dia: int,estado: String,puntos: Dictionary,baja: bool) -> void:
	if not activo(): return
	var r: Dictionary=ingresos.back()
	r.alta=dia
	r.estado=estado
	r.salida=puntos.duplicate()
	r.seguimiento=baja and estado!="fallecido"

func resumen(lesiones: Array) -> Dictionary:
	var total: Dictionary={"cirugias":0,"oro":0,"estancia":0,"baja":dias_baja,"reincidencias":{}}
	for r: Dictionary in ingresos:
		total.cirugias+=int(r.tipo=="cirugia")
		total.oro+=int(r.oro)
		total.estancia+=int(r.estancia)
	for h: Dictionary in lesiones:
		total.reincidencias[h.zona]=int(total.reincidencias.get(h.zona,-1))+1
	return total
