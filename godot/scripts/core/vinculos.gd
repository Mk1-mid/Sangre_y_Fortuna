extends RefCounted

static func rango(n: int) -> String:
	return "Vínculo extraordinario" if n>=75 else "Médico de confianza" if n>=50 else "Médico habitual" if n>=20 else "Conocido"

static func puntos(r: Dictionary,historial: Array) -> int:
	if r.estado not in ["alta","favor"] or r.tipo in ["triaje","camilla"]: return 0
	var valor: int=12 if r.tipo=="cirugia" else 6 if r.tipo=="integral" else 5
	for zona: String in r.get("lesiones",{}):
		var i: int=r.lesiones[zona]
		if i<0 or i>=historial.size() or r.entrada.get(zona,0)<40: continue
		if r.get("salida",{}).get(zona,100)>=40 and not r.get("fin_baja",0): continue
		var grado: int=historial[i].get("gravedad",0)
		valor=maxi(valor,15 if grado==4 else 8 if grado==3 else 0)
	return valor

# Derivar del expediente evita acreditar dos veces una misma alta o su seguimiento.
static func resumen(g: Variant) -> Dictionary:
	var lazos: Dictionary={}
	for r: Dictionary in g.salud.expediente.ingresos:
		if r.get("equipo",[]).is_empty(): continue
		for i: int in r.equipo.size():
			var medico: Dictionary=r.equipo[i]
			var nombre: String=medico.nombre
			if nombre in ["Servicio base","Triaje gratuito",""]: continue
			var id: String=medico.get("id_medico",nombre)
			if not lazos.has(id): lazos[id]={"nombre":nombre,"valor":0}
			if i==r.equipo.size()-1:
				lazos[id].valor=mini(100,lazos[id].valor+puntos(r,g.salud.historial))
	return lazos

static func mencion(g: Variant) -> String:
	var mejor: int=-1
	var texto: String=""
	for v: Dictionary in resumen(g).values():
		if v.valor>mejor:
			mejor=v.valor
			texto="%s · %s · %d/100"%[v.nombre,rango(mejor),mejor]
	return texto
