extends RefCounted

const F = preload("res://scripts/combat/fighter.gd")
const H = preload("res://scripts/combat/habilidades.gd")
const E = preload("res://scripts/combat/state_machine.gd")
const Energia = preload("res://scripts/combat/stamina.gd")

# Una técnica puede reservarse para la segunda parte de una combinación.
# Dentro de cada lista se mantiene el orden elegido en Barracas.
static func elegir(a: F,b: F,vida: float) -> String:
	var h: H = a.habilidades
	var abiertas: Array[Array] = []
	var reserva: Array[Array] = []
	var libre: bool = b.estados.tiene("aturdimiento") or b.estados.tiene("ruptura") or b.estados.tiene("inmovilizacion")
	for tecnica: Array in h.lista:
		var n: String = tecnica[0]
		if H.categoria(h.arquetipo,tecnica)!="Activa" or not h.disponible(n): continue
		var coste: float = H.coste(n)*a.stamina.gasto
		if not h.condicion(tecnica,vida) or a.stamina.valor<coste or not util(n,a,b): continue
		# Evitar el agotamiento voluntario fuera de una apertura o emergencia.
		if a.stamina.valor-coste<Energia.BLOQUEO*a.stamina.gasto and vida>0.35 and not libre and not a.contraataque and not h.activa("Represalia"):
			continue
		if esperar(n,a,b): reserva.append(tecnica)
		else: abiertas.append(tecnica)
	return h.elegir_activa(vida,a.stamina,abiertas+reserva)

static func util(n: String,a: F,b: F) -> bool:
	var e: F.Estados = b.estados
	var puede_mover: bool = a.estados.movilidad()>0
	match n:
		"Golpe de escudo","Golpe de maza":
			return e.inmunidad<=0 and not e.tiene("aturdimiento")
		"Terremoto": return not e.tiene("ralentizacion") or (e.inmunidad<=0 and not e.tiene("aturdimiento"))
		"Ariete romano": return not e.fortaleza and not e.tiene("ruptura")
		"Quebrantahuesos": return not e.tiene("vulnerabilidad") or not e.tiene("ruptura")
		"Lanzamiento de red": return not e.tiene("inmovilizacion")
		"Red envenenada": return not e.tiene("ralentizacion") or e.activos.get("veneno",{}).get("nivel",0)<2
		"Marcado": return not e.tiene("marca")
		"Embestida": return puede_mover and a.position.distance_to(b.position)>80
		"Paso lateral": return puede_mover and b.frente.dot(b.position.direction_to(a.position))>=0.8
		"Amago":
			return b.maquina.estado==E.BUSCAR and not e.tiene("aturdimiento") and not e.tiene("ruptura") and not b.stamina.agotado and b.stamina.valor>=Energia.BLOQUEO*b.stamina.gasto
		"Corte profundo": return e.activos.get("sangrado",{}).get("nivel",0)<3
		"Toxina imperial": return not e.tiene("vulnerabilidad") or e.activos.get("veneno",{}).get("nivel",0)<2
		"Barrido de lanza": return not e.tiene("ralentizacion") or a.habilidades.distancia<0.75
	return true

static func esperar(n: String,a: F,b: F) -> bool:
	var h: H = a.habilidades
	var e: F.Estados = b.estados
	match a.ia.clase:
		"Murmillo":
			if b.bloquea(a.position): return n!="Ariete romano"
			if h.activa("Represalia"): return n!="Golpe de escudo"
		"Retiarius":
			if e.tiene("inmovilizacion") or h.activa("Estocada encadenada"):
				return n!="Danza del tridente"
			if h.distancia<0.75 and h.tiene("Lanzamiento de red"): return n!="Lanzamiento de red"
		"Secutor":
			if b.bloquea(a.position): return n!="Quebrantahuesos"
			if e.tiene("marca") or h.activa("Sin escapatoria"): return n!="Embestida"
			if b.ia.evasion>b.ia.turtle and not e.tiene("marca"): return n!="Marcado"
		"Thraex":
			if b.bloquea(a.position): return n!="Paso lateral"
			if h.activa("Maestro del engaño"): return n in ["Paso lateral","Amago"]
			if h.tiene("Carnicería") and not e.tiene("sangrado"): return n!="Corte profundo"
		"Hoplomachus":
			if h.distancia<0.75: return n!="Barrido de lanza"
			if a.contraataque or e.tiene("ralentizacion"): return n!="Lanza de Marte"
	return false
