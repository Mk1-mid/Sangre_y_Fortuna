extends RefCounted

const M = preload("res://scripts/core/models.gd")
const Equipo = preload("res://scripts/core/equipamiento.gd")
const Esp = preload("res://scripts/core/especialidades_medicas.gd")
const PUESTOS: Array[String] = ["doctore","medico","herrero"]
const TITULOS: Array[String] = ["Doctore","Médico","Herrero"]
const NOMBRES: Array[String] = ["Marco","Aulo","Cayo","Quinto","Lucio","Tito","Sexto","Publio","Décimo"]
const CASAS: Array[String] = ["Flavio","Cornelio","Aurelio"]
const CALIDAD: Array[String] = ["Aprendiz","Veterano","Maestro"]
const COSTES: Array[int] = [150,300,500]
const CLASES: Array[String] = ["Murmillo","Retiarius","Secutor","Thraex","Hoplomachus"]
const RAMAS: Array[String] = ["Ofensiva","Defensiva","Situacional"]
const MEDICINA: Array[String] = ["Ungüento de guerra","Vendas reforzadas","Bálsamo calmante"]
const FORJA: Array[String] = ["Espadas y dagas","Cascos y escudos","Lanzas y tridentes"]
var e: M.Equipo
var d: Dictionary
var activos: Dictionary

func _init(equipo: M.Equipo, datos: Dictionary) -> void:
	e = equipo
	d = datos
	if not d.has("personal"): d.personal = {}
	activos = d.personal
	Esp.migrar(activos.get("medico",{}))

func ciclo() -> int:
	return (int(d.get("dia",1))-1)/3

func candidatos(p: String) -> Array[Dictionary]:
	var ofertas: Array[Dictionary] = []
	var puesto: int = PUESTOS.find(p)
	if puesto<0: return ofertas
	var ronda: int = ciclo()
	for i: int in 3:
		var indice: int = (ronda*3+i)%NOMBRES.size()
		var nombre: String = NOMBRES[indice]+" "+CASAS[puesto]
		if nombre==activos.get(p,{}).get("nombre",""): continue
		var nivel: int = (i+ronda)%3
		var tipo: int = (i+2*ronda)%3
		var especialidad: String
		if p=="doctore":
			especialidad = CLASES[ronda%5] if tipo==0 else RAMAS[(ronda+tipo-1)%3]
		else:
			especialidad = MEDICINA[tipo] if p=="medico" else FORJA[tipo]
		ofertas.append({"nombre":nombre,"nivel":nivel,"especialidad":especialidad,"afinidad":0})
		if p=="medico":
			ofertas.back().rama_medica=(ronda*3+i+ronda/2)%6
	return ofertas

func contratar(p: String, nombre: String) -> bool:
	if d.get("fin_arena",false) or d.get("evento_pendiente",-1)>=0: return false
	if p=="doctore" and e.literas<3: return false
	for c: Dictionary in candidatos(p):
		if c.nombre!=nombre: continue
		var precio: int = COSTES[c.nivel]
		if e.dinero<precio: return false
		e.dinero -= precio
		if p=="medico": c.id_medico="%s/%d"%[nombre,d.get("dia",1)]
		activos[p] = c
		if p=="doctore": d.doctore.contratado = true
		return true
	return false

func afinidad(p: String, cambio: int) -> bool:
	if not activos.has(p): return false
	var c: Dictionary = activos[p]
	var antes: int = c.afinidad
	c.afinidad = clampi(antes+cambio,0,100)
	return antes<70 and c.afinidad>=70

static func potencia(c: Dictionary) -> int:
	if c.is_empty(): return 0
	return int(c.nivel)+int(c.afinidad>=70)

static func valor(c: Dictionary) -> int:
	if c.is_empty(): return 0
	var k: String = c.especialidad
	var n: int = potencia(c)
	if k in CLASES: return 1+n
	if k in RAMAS: return 10+5*n
	if k in FORJA: return 5+5*n
	if k==MEDICINA[2]: return 15+5*n
	return 5+n

static func efecto(c: Dictionary) -> String:
	var tecnica: String=detalle(c)
	if c.has("rama_medica"): return Esp.descripcion(c)+"\n"+tecnica
	return tecnica

static func detalle(c: Dictionary) -> String:
	var k: String = c.especialidad
	var n: int = valor(c)
	if k in CLASES: return "%s · −%d d por curso (mín. 1)" % [k,n]
	if k in RAMAS: return "%s · −%d%% en cursos" % [k,n]
	if k in FORJA: return "%s · −%d%% al comprar" % [k,n]
	if k==MEDICINA[2]: return "%s · hasta −%d fatiga en el siguiente esfuerzo" % [k,n]
	return "%s · +%d%% %s en el próximo duelo" % [k,n,"ATQ" if k==MEDICINA[0] else "DEF"]

func descuento(id: String) -> int:
	var c: Dictionary = activos.get("herrero",{})
	if c.is_empty(): return 0
	var pieza: Dictionary = Equipo.DATOS.get(id,{})
	var tipo: String = pieza.get("arquetipo","")
	match FORJA.find(c.especialidad):
		0: if tipo in ["daga","espada_corta","espada_larga"]: return valor(c)
		1: if pieza.get("slot","") in ["casco","escudo"]: return valor(c)
		2: if tipo in ["lanza","tridente"]: return valor(c)
	return 0

func alta(g: M.Gladiador) -> String:
	g.zona_medica=""
	if g.razon_ocupacion=="integral":
		g.reserva_integral=maxi(0,30-g.fatiga)
		g.ajustar_condicion(0,-30)
	var c: Dictionary = activos.get("medico",{})
	if c.is_empty(): return g.nombre+" recibió el alta"
	g.proteccion_medica=Esp.valor(c,2,true)-Esp.valor(c,3,true)
	g.ajustar_condicion(0,-Esp.valor(c,4))
	g.bono_medico = 0
	g.balsamo = 0
	if c.especialidad==MEDICINA[2]:
		g.balsamo = valor(c)
	else:
		g.bono_medico = valor(c) if c.especialidad==MEDICINA[0] else -valor(c)
	return g.nombre+" · "+g.beneficio_medico()
