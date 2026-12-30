extends RefCounted

const T = preload("res://scripts/core/trauma.gd")
const Estados = preload("res://scripts/core/estados.gd")
const NOMBRES: Array[String] = ["Sano","Leve","Moderado","Grave","Incapacitado"]
const MEDICO: Array[int] = [0,20,23,26,30,35]

# Estado del Ludus. Los modificadores de combate se recalculan al entrar.
class Salud:
	static func grado(valor: float) -> int:
		return 4 if valor>=85 else 3 if valor>=60 else 2 if valor>=40 else 1 if valor>=20 else 0

	var puntos: Dictionary = {}
	var bajas: Dictionary = {}
	const Expediente=preload("res://scripts/core/expediente.gd")
	var expediente: Expediente
	var titular: String = ""
	var historial: Array = []

	func _init(datos: Dictionary = {}) -> void:
		for zona: String in T.A.ZONAS:
			var n: float = clampf(datos.get("puntos",{}).get(zona,0),0,100)
			puntos[zona]=n
			if n>=40: bajas[zona]=clampi(datos.get("bajas",{}).get(zona,3),3,4)
		expediente=Expediente.new(datos.get("expediente",{}))
		historial=datos.get("historial",[]).duplicate(true)
		# Solo la última lesión documentada de una baja todavía abierta es elegible.
		for zona: String in bajas:
			for i: int in range(historial.size()-1,-1,-1):
				var h: Dictionary=historial[i]
				if h.get("zona","")!=zona: continue
				if not h.has("pendiente") and h.get("gravedad",0)>=3 and h.has("dia") and h.has("rival"):
					h.pendiente=true
					h.reliquia=h.get("reliquia",false)
				break

	func serializar() -> Dictionary:
		return {"expediente":expediente.serializar(),"puntos":puntos.duplicate(),"bajas":bajas.duplicate(),"historial":historial.duplicate(true)}

	func baja() -> bool:
		return not bajas.is_empty()

	func maximo() -> float:
		return puntos.values().max()

	func cerrar(t: T,dia: int,rival: String,resultado: String) -> void:
		for zona: String in T.A.ZONAS:
			var pico: float = t.puntos[zona]
			var nivel: int = grado(pico)
			# No volver a descontar una lesión anterior por entrar en otro duelo.
			if pico<=puntos[zona] or nivel<2: continue
			puntos[zona]=maxf(puntos[zona],roundi(pico*[0,0,0.5,0.75,0.85][nivel]))
			if nivel>=3: bajas[zona]=nivel
			var origen: Dictionary = t.causas.get(zona,{})
			historial.append({"pendiente":nivel>=3,"reliquia":origen.get("reliquia",false),"dia":dia,"rival":rival,"zona":zona,"arma":origen.get("arma","Sin identificar"),
				"tipo":origen.get("tipo","Sin identificar"),"gravedad":nivel,"maximo":pico,"resultado":resultado})

	func recuperar(combate: bool,ocupacion: String,razon: Variant,hambre: bool,medico: int) -> void:
		if combate: return
		var cantidad: float = 10
		if ocupacion=="medico":
			cantidad=12 if razon=="triaje" else MEDICO[clampi(medico,1,5)]
		else:
			if razon=="entrenamiento": cantidad=3
			elif ocupacion!="disponible": cantidad=2
			if hambre: cantidad*=0.5
		for zona: String in puntos:
			sanar(zona,cantidad)

	func sanar(zona: String,cantidad: float) -> void:
		puntos[zona]=maxf(0,puntos[zona]-cantidad)
		if puntos[zona]<40 and bajas.has(zona):
			bajas.erase(zona)
			preload("res://scripts/core/cicatrices.gd").resolver(self,zona)

	func dias(ritmo: float) -> int:
		if not baja(): return ceili(maximo()/ritmo)
		return floori((maximo()-40)/ritmo)+1
var grados: Dictionary = {}
var critico: float = 1
var esquiva: float = 1
var movilidad: float = 1
var regeneracion: float = 1
var bloqueo: float = 1
var apertura: float = 0

func _init() -> void:
	for zona: String in T.A.ZONAS: grados[zona]=0

static func grado(valor: float) -> int:
	return Salud.grado(valor)

func actualizar(t: T) -> void:
	for zona: String in grados: grados[zona]=grado(t.puntos[zona])
	critico = maxf(0.70,1.0-[0,0.03,0.08,0.15,0.25][grados.cabeza])
	regeneracion = maxf(0.70,1.0-[0,0.05,0.10,0.18,0.25][grados.torso])
	bloqueo = [1,0.95,0.88,0.75,0][grados.brazo_izq]
	apertura = [0,0,0.03,0.08,0][grados.brazo_izq]
	movilidad = 1
	esquiva = [1,1,0.95,0.90,0.85][grados.cabeza]
	for pierna: int in [grados.pierna_der,grados.pierna_izq]:
		movilidad = maxf(0.65,movilidad-[0,0.03,0.07,0.13,0.22][pierna])
		esquiva = maxf(0.60,esquiva-[0,0.03,0.06,0.12,0.20][pierna])

func dano(izq: bool) -> float:
	if izq: return [1,0.95,0.90,0.80,0][grados.brazo_izq]
	return [1,0.97,0.93,0.88,0][grados.brazo_der]

func coste(izq: bool, extra: float = 0) -> float:
	var torso: float = [0,0,0.03,0.06,0.1][grados.torso]
	var brazo: float = 0 if izq else [0,0,0.05,0.10,0][grados.brazo_der]
	return minf(1.25,1+torso+brazo+extra)

# Se evalúa después de los efectos del arma y las habilidades del mismo contacto.
func resolver(t: T,e: Estados,previos: Dictionary,azar: RandomNumberGenerator) -> void:
	var zona: String = t.ultima
	if zona=="": return
	var anterior: int = grados[zona]
	actualizar(t)
	var nuevo: int = grados[zona]
	if nuevo<3 or nuevo<=anterior: return
	if zona=="cabeza" and not e.tiene("aturdimiento"):
		e.aplicar("aturdimiento","Conmoción",(0.55 if nuevo==4 else 0.35)*(1-e.conmocion/100.0))
	if anterior>=3: return
	var tipo: int = t.mezcla.max_axis_index()
	var estado: String = ["sangrado","vulnerabilidad","aturdimiento"][tipo]
	if e.aplicaciones.get(estado,0)!=previos.get(estado,0): return
	if azar.randf()<[0.25,0.15,0.15][tipo]: e.aplicar(estado,"Lesión grave")
