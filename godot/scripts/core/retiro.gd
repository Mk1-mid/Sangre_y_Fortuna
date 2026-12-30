extends RefCounted

const M = preload("res://scripts/core/models.gd")
const E = preload("res://scripts/core/equipamiento.gd")
const V = preload("res://scripts/core/vinculos.gd")
const P = preload("res://scripts/core/prestigio.gd")
const R = preload("res://scripts/core/reclutamiento.gd")

static func motivos(g: M.Gladiador,dia: int) -> Array[String]:
	var lista: Array[String]=[]
	if g.carrera.has("ingreso") and dia-int(g.carrera.ingreso)>=100 and g.combates_totales>=30: lista.append("Servicio")
	if P.valor(g.carrera)>=75 and g.combates_ganados>=20: lista.append("Gloria")
	if g.combates_totales>=15:
		var graves: int=0
		for h: Dictionary in g.salud.historial: graves+=int(h.gravedad==4)
		if graves>=3: lista.append("Desgaste")
	return lista

static func probabilidad(moral: int,nueva: bool) -> int:
	return mini(12,5+3*int(moral<40)+3*int(nueva))

static func solicitar(g: M.Gladiador,dia: int,tirada: int) -> bool:
	var c: Dictionary=g.carrera
	if g.estado=="muerto" or c.has("libertad") or c.has("solicitud") or c.get("evaluado",0)>=dia: return false
	var causas: Array[String]=motivos(g,dia)
	if causas.is_empty(): return false
	c.evaluado=dia
	c.elegibles=int(c.get("elegibles",0))+1
	var nueva: bool=false
	for h: Dictionary in g.salud.historial:
		if h.gravedad==4 and h.get("dia",-1)==dia-1: nueva=true
	if c.elegibles<30 and tirada>=probabilidad(g.moral,nueva): return false
	c.solicitud={"dia":dia,"motivos":causas}
	return true

static func anotar(g: M.Gladiador,dia: int,decision: String) -> void:
	var c: Dictionary=g.carrera
	if not c.has("rudis"): c.rudis=[]
	c.rudis.append({"dia":dia,"decision":decision,"solicitud":c.get("solicitud",{}).duplicate(true),"medico":V.mencion(g)})
	c.erase("solicitud")
	c.elegibles=0

static func profesor(g: M.Gladiador) -> Dictionary:
	var p: int=P.valor(g.carrera)
	var nivel: int=2 if p>=80 and g.combates_totales>=40 else 1 if p>=50 else 0
	var habilidad: String=g.tipo
	if g.carrera.get("bloqueos",0)>=100: habilidad="Defensiva"
	elif g.carrera.get("duales",0)>=10: habilidad="Ofensiva"
	return {"uid":g.uid,"nombre":g.nombre,"nivel":nivel,"especialidad":habilidad,"afinidad":40+floori(p/5.0)}

static func activar(d: Dictionary,doc: Dictionary) -> void:
	d.personal.doctore=doc
	d.doctore.contratado=true
	d.doctore.deuda=""
	d.doctore.veterano=false

static func promover(e: M.Equipo,d: Dictionary,uid: String) -> bool:
	if e.literas<3 or d.get("evento_pendiente",-1)>=0 or d.get("fin_arena",false): return false
	for ficha: Dictionary in e.retirados:
		if ficha.id_gladiador==uid and ficha.has("reserva_doc"):
			activar(d,ficha.reserva_doc)
			ficha.carrera.nombramiento=d.dia
			ficha.erase("reserva_doc")
			return true
	return false

static func archivar(e: M.Equipo,d: Dictionary,g: M.Gladiador,decision: String) -> void:
	var pos: int=e.gladiadores.find(g)
	var ficha: Dictionary=g.serializar()
	ficha.retiro_dia=d.dia
	ficha.motivo_retiro=decision
	ficha.medico_destacado=V.mencion(g)
	if decision=="doctore":
		var doc: Dictionary=profesor(g)
		if e.literas<3 or d.doctore.contratado or d.personal.has("doctore"): ficha.reserva_doc=doc
		else:
			activar(d,doc)
			ficha.carrera.nombramiento=d.dia
	if not d.has("inventario"): d.inventario={}
	if not d.has("reservas"): d.reservas={}
	for ranura: String in ["weapon","izquierda","escudo","casco","armor","brazo_der","brazo_izq","pierna_der","pierna_izq"]:
		var pieza: Variant=g.get(ranura)
		if pieza==null: continue
		var id: String=E.id_de(pieza.nombre)
		if id!="": E.devolver(d.inventario,d.reservas,id,pieza)
	e.retirados.append(ficha)
	e.gladiadores.remove_at(pos)
	for trabajo: Dictionary in e.trabajadores_activos:
		if trabajo.gladiador>pos: trabajo.gladiador-=1
	if d.has("politica"):
		var nuevos: Dictionary={}
		for k: String in d.politica.delegados:
			if int(k)!=pos: nuevos[str(int(k)-int(int(k)>pos))]=d.politica.delegados[k]
		d.politica.delegados=nuevos
	var prog: Dictionary=d.get("progreso_ludus",{})
	if prog.has("ultimo") and prog.ultimo>=pos: prog.ultimo=maxi(0,int(prog.ultimo)-1)
	if R.emergencia(e) and not e.reclutamiento.get("ofertas",[]).any(func(o: Dictionary)->bool: return o.auxilio):
		e.reclutamiento.dia=-1

static func resolver(e: M.Equipo,d: Dictionary,g: M.Gladiador,op: String) -> bool:
	if not g in e.gladiadores or not g.libre() or not g.carrera.has("solicitud") or g.carrera.has("libertad"): return false
	if d.get("evento_pendiente",-1)>=0 or d.get("fin_arena",false): return false
	if op not in ["libertad","doctore","contrato","victoria","despedida","rechazar"]: return false
	anotar(g,d.dia,op)
	if op=="rechazar":
		e.modificar_honra(-8)
		for otro: M.Gladiador in e.gladiadores:
			if otro.estado!="muerto": otro.ajustar_condicion(-20 if otro==g else -5,0)
		return true
	g.carrera.libertad=d.dia
	if op=="contrato":
		g.carrera.vence=d.dia+30
		return true
	e.modificar_honra(15 if op=="victoria" else 10)
	for otro: M.Gladiador in e.gladiadores:
		if otro!=g and otro.estado!="muerto": otro.ajustar_condicion(5,0)
	archivar(e,d,g,op)
	return true

static func avanzar(e: M.Equipo,d: Dictionary,notas: PackedStringArray) -> void:
	for g: M.Gladiador in e.gladiadores.duplicate():
		if g.estado=="muerto": continue
		if g.carrera.has("libertad"):
			if g.carrera.get("vence",0)<=d.dia and g.libre():
				anotar(g,d.dia,"fin_contrato")
				archivar(e,d,g,"fin_contrato")
				notas.append(g.nombre+" se retiró al terminar su contrato libre")
			continue
		var rng: RandomNumberGenerator=RandomNumberGenerator.new()
		rng.seed=("%s/%d/%s"%[g.uid,d.dia,g.nombre]).hash()
		var azar: int=rng.randi_range(0,99)
		if solicitar(g,d.dia,azar): notas.append(g.nombre+" solicita la rudis")
