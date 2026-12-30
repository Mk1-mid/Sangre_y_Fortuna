extends RefCounted

static func probabilidad(grado: int,veces: int) -> int:
	if grado<3: return 0
	if veces>=3: return 100
	return 75 if grado==4 else 35

static func resolver(s: Variant,zona: String) -> void:
	var veces: int = 0
	var indice: int = -1
	for i: int in s.historial.size():
		var h: Dictionary = s.historial[i]
		if h.zona==zona and h.gravedad>=3:
			veces+=1
			indice=i
	if indice<0: return
	var herida: Dictionary = s.historial[indice]
	if not herida.get("pendiente",false): return
	herida.pendiente=false
	# Independiente del RNG de combate y de la fecha o vía de recuperación.
	var clave: String = "%s/%s/%d/%d/%s"%[s.titular,zona,indice,herida.dia,herida.rival]
	if clave.hash()%100>=probabilidad(herida.gravedad,veces): return
	var marca: Dictionary = herida.duplicate()
	marca.merge({"tipo":"Sin registro","arma":"Sin registro","resultado":"Sin registro","reliquia":false})
	marca.indice=indice
	marca.reincidente=veces>=3
	marca.cirugia=false
	marca.medicos=[]
	for r: Dictionary in s.expediente.ingresos:
		if r.lesiones.get(zona,-1)!=indice: continue
		if r.tipo=="cirugia" and r.zona==zona: marca.cirugia=true
		for medico: Dictionary in r.equipo:
			if medico.nombre not in marca.medicos: marca.medicos.append(medico.nombre)
	var n: Dictionary = s.expediente.narrativa
	if not n.has("marcas"): n.marcas=[]
	n.marcas.append(marca)
