extends RefCounted

# src/habilidades.py: nombre, modificadores, condición, umbral y acciones propias.
const CATALOGO: Dictionary = {
	"Murmillo": [
		["Entrenamiento de Fuerza",{"FUERZA":0.14},"",0,0],
		["Golpe Certero",{"CRITICO":0.1},"",0,0],
		["Defensa Entrenada",{"DEFENSA":0.08,"ESQUIVA":0.05,"AGILIDAD":0.03},"",0,0],
		["Furia Desatada",{"FUERZA":0.25,"AGILIDAD":0.15},"SALUD_BAJO",0.25,4],
		["Último Aliento",{"DEFENSA":0.18,"CRITICO":0.1},"CRITICOS_RECIBIDOS",2,5]
	],
	"Retiarius": [
		["Agilidad Natural",{"AGILIDAD":0.15},"",0,0],
		["Reflejos Felinos",{"ESQUIVA":0.12},"",0,0],
		["Ataque Ligero",{"CRITICO":0.12,"FUERZA":0.05},"",0,0],
		["Confianza de Campeón",{"ESQUIVA":0.25,"CRITICO":0.2},"ESQUIVAS_CONSECUTIVAS",3,5],
		["Ráfaga de Velocidad",{"AGILIDAD":0.3,"CRITICO":0.15},"CRITICOS_PROPIOS",2,4]
	],
	"Hoplomachus": [
		["Armadura Mejorada",{"DEFENSA":0.15},"",0,0],
		["Constitución",{"HP_MAX":0.18},"",0,0],
		["Escudo Mental",{"DEFENSA":0.08,"ESQUIVA":0.03},"",0,0],
		["Barrera Inquebrantable",{"DEFENSA":0.35},"CRITICOS_RECIBIDOS",3,6],
		["Último Bastión",{"DEFENSA":0.4,"CRITICO":-0.3},"SALUD_BAJO",0.2,5]
	],
	"Thraex": [
		["Golpe Letal",{"CRITICO":0.12},"",0,0],
		["Sombra Silenciosa",{"ESQUIVA":0.12,"CRITICO":0.08},"",0,0],
		["Filo Envenenado",{"CRITICO":0.06,"FUERZA":0.05},"",0,0],
		["Momento Mortal",{"CRITICO":0.4,"FUERZA":0.2},"CRITICOS_PROPIOS",2,3],
		["Desaparición",{"ESQUIVA":0.5,"AGILIDAD":0.2},"SALUD_BAJO",0.3,3]
	],
	"Secutor": [
		["Protección Divina",{"DEFENSA":0.1,"ESQUIVA":0.05},"",0,0],
		["Bendición",{"HP_MAX":0.1,"DEFENSA":0.05,"AGILIDAD":0.03},"",0,0],
		["Justicia Divina",{"CRITICO":0.08,"FUERZA":0.05},"",0,0],
		["Salvación Sagrada",{"DEFENSA":0.2,"CRITICO":0.15},"SALUD_BAJO",0.4,5],
		["Escudo Sagrado",{"DEFENSA":0.25,"ESQUIVA":0.12},"ESQUIVAS_CONSECUTIVAS",2,4]
	]
}
# Técnicas del Doctore. Los rivales conservan su catálogo de cinco habilidades.
const ESCUELA: Dictionary = {
	"punta":["Punta precisa",{"CRITICO":0.06},"",0,0],
	"carga":["Carga feroz",{"FUERZA":0.16},"CRITICOS_PROPIOS",1,2],
	"remate":["Estocada final",{"CRITICO":0.25,"FUERZA":0.1},"SALUD_BAJO",0.35,3],
	"guardia":["Guardia firme",{"DEFENSA":0.08},"",0,0],
	"muro":["Muro de escudos",{"DEFENSA":0.2},"CRITICOS_RECIBIDOS",1,3],
	"temple":["Temple de hierro",{"DEFENSA":0.28},"SALUD_BAJO",0.35,4],
	"paso":["Paso lateral",{"ESQUIVA":0.06},"",0,0],
	"giro":["Giro evasivo",{"AGILIDAD":0.18},"ESQUIVAS_CONSECUTIVAS",1,3],
	"salida":["Salida veloz",{"AGILIDAD":0.22,"ESQUIVA":0.15},"SALUD_BAJO",0.4,3]
}
# Insignia, ofensiva I–III, defensiva I–III y situacional I–III.
# Los índices conservan el efecto original del arquetipo.
const LEGADO: Dictionary = {
	"Murmillo":[3,0,"carga",1,2,"muro",4,"paso","giro","salida"],
	"Retiarius":[4,2,"carga","remate","guardia","muro","temple",0,1,3],
	"Hoplomachus":[4,"punta","carga","remate",0,1,3,2,"giro","salida"],
	"Thraex":[3,0,"carga",2,"guardia","muro","temple",1,"giro",4],
	"Secutor":[3,2,"carga","remate",0,"muro",4,1,"giro","salida"]
}

const Escuela = preload("res://scripts/combat/escuela.gd")
const PLANES: Dictionary = Escuela.PLANES
static var cache: Dictionary = {}

static func arbol(tipo: String) -> Array:
	if cache.has(tipo): return cache[tipo]
	var nodos: Array = []
	for clave: Variant in PLANES.get(tipo,[]):
		if clave is int:
			nodos.append(CATALOGO[tipo][clave])
		else:
			var d: Array = Escuela.DATOS[clave]
			nodos.append([clave,d[0],d[1],d[2],d[3],d[4]])
	cache[tipo] = nodos
	return nodos

static func heredadas(tipo: String) -> Array:
	var extras: Array = []
	for clave: Variant in LEGADO.get(tipo,[]):
		if clave is int:
			if clave not in PLANES[tipo]: extras.append(CATALOGO[tipo][clave])
			continue
		var h: Array = ESCUELA[clave]
		if h[0] not in PLANES[tipo]: extras.append(h)
	return extras

static func repertorio(tipo: String) -> Array:
	return arbol(tipo)+heredadas(tipo)

static func originales(tipo: String) -> Array:
	var nombres: Array = []
	for h: Array in CATALOGO.get(tipo,[]): nombres.append(h[0])
	return nombres

const Energia = preload("res://scripts/combat/stamina.gd")
const COSTES: Dictionary = {"Carga feroz":10,"Estocada final":14}
const RECARGAS: Dictionary = {"Carga feroz":4.0,"Estocada final":6.0}
const RECARGA_REACTIVA: float = 5.0
const CUPOS: Dictionary = {"Insignia":1,"Técnica":3,"Pasiva":3}

static func coste(nombre: String) -> int:
	var d: Array = Escuela.DATOS.get(nombre,[])
	return int(d[5]) if d.size()>5 else COSTES.get(nombre,0)

static func recarga(nombre: String) -> float:
	var d: Array = Escuela.DATOS.get(nombre,[])
	return float(d[6]) if d.size()>6 else RECARGAS.get(nombre,RECARGA_REACTIVA)

static func categoria(tipo: String,h: Array) -> String:
	if h[2]=="": return "Pasiva"
	if h[0]==CATALOGO[tipo][PLANES[tipo][0]][0]: return "Insignia"
	return "Activa" if coste(h[0])>0 else "Reactiva"

static func grupo(tipo: String,h: Array) -> String:
	var clase: String = categoria(tipo,h)
	return "Técnica" if clase in ["Activa","Reactiva"] else clase

static func seleccion(tipo: String, aprendidas: Array, desactivadas: Array, prioridad: Array) -> Array:
	var por_nombre: Dictionary = {}
	for h: Array in repertorio(tipo): por_nombre[h[0]] = h
	var libres: Dictionary = CUPOS.duplicate()
	var lista_elegida: Array = []
	for nombre: String in prioridad+aprendidas:
		if nombre not in aprendidas or nombre in desactivadas or not por_nombre.has(nombre): continue
		var h: Array = por_nombre[nombre]
		por_nombre.erase(nombre)
		var ranura: String = grupo(tipo,h)
		if libres[ranura]>0:
			libres[ranura] -= 1
			lista_elegida.append(h)
	return lista_elegida

const CAMPOS: Array = ["","HP_MAX","FUERZA","DEFENSA","AGILIDAD","CRITICO","ESQUIVA"]
var arquetipo: String
var enfriamientos: Dictionary = {}
var consumidos: Dictionary = {}
var bajo_umbral: Dictionary = {}
var lista: Array
var base: Array
var usadas: Dictionary = {}
var duraciones: Dictionary = {}
var contadores: Dictionary = {"ESQUIVAS_CONSECUTIVAS":0,"CRITICOS_PROPIOS":0,"CRITICOS_RECIBIDOS":0,"BLOQUEOS":0}
var arma: String = ""
var pesada: bool = false
var ligera: bool = false
var escudo: bool = false
var distancia: float = 1.0

func tiene(nombre: String) -> bool:
	for h: Array in lista:
		if h[0]==nombre: return true
	return false

func activa(nombre: String) -> bool:
	return duraciones.get(nombre,0)>0

func reaccion(nombre: String) -> bool:
	if not disponible(nombre) or usadas.has(nombre): return false
	for h: Array in lista:
		if h[0]==nombre and categoria(arquetipo,h)=="Reactiva":
			activar(h)
			return true
	return false

func _init(tipo: String, stats: Array) -> void:
	arquetipo = tipo
	lista = CATALOGO[tipo]
	base = stats.duplicate()

func aplicar(stats: Array) -> void:
	var suma: Dictionary = {}
	for h: Array in lista:
		if h[2] != "" and duraciones.get(h[0],0) <= 0: continue
		for clave: String in h[1]:
			suma[clave] = suma.get(clave,0.0)+h[1][clave]
	for i: int in range(1,CAMPOS.size()):
		stats[i] = base[i]*(1.0+suma.get(CAMPOS[i],0.0))
	if pesada and tiene("Fuerza aplastante"): stats[2] *= 1.12
	if ligera and tiene("Guardia flexible"): stats[3] *= 1.12

func avanzar(dt: float) -> void:
	for nombre: String in enfriamientos:
		enfriamientos[nombre] = maxf(0.0,enfriamientos[nombre]-dt)

func disponible(nombre: String) -> bool:
	return duraciones.get(nombre,0)==0 and enfriamientos.get(nombre,0.0)<=0.000001

func activar(h: Array) -> void:
	var nombre: String = h[0]
	duraciones[nombre] = h[4]
	if categoria(arquetipo,h)=="Insignia" or nombre in ["Segundo viento","Superviviente"]:
		usadas[nombre] = true
	else:
		enfriamientos[nombre] = recarga(nombre)
		if contadores.has(h[2]): consumidos[nombre] = contadores[h[2]]

func condicion(h: Array,fraccion: float) -> bool:
	if h[2]=="ATAQUE":
		match h[0]:
			"Golpe de escudo": return escudo
			"Danza del tridente": return arma=="tridente"
			"Lanza de Marte": return arma=="lanza" and distancia>=0.75
			"Barrido de lanza": return arma=="lanza"
		return true
	if h[2]=="SALUD_BAJO": return fraccion<=h[3]
	if not contadores.has(h[2]): return false
	return contadores[h[2]]-consumidos.get(h[0],0)>=h[3]

# El ataque básico ya está pagado. Solo una técnica ofensiva por preparación.
func elegir_activa(fraccion: float,energia: Energia,opciones: Array = lista) -> String:
	if fraccion<=0: return ""
	for h: Array in opciones:
		if categoria(arquetipo,h)!="Activa" or not disponible(h[0]): continue
		if condicion(h,fraccion) and energia.gastar(coste(h[0])):
			activar(h)
			return h[0]
	return ""

func evaluar(fraccion: float) -> Array[String]:
	var nuevas: Array[String] = []
	if fraccion <= 0: return nuevas
	for h: Array in lista:
		var nombre: String = h[0]
		if categoria(arquetipo,h) not in ["Reactiva","Insignia"] or usadas.has(nombre): continue
		if h[2]=="ESQUIVAS_CONSECUTIVAS" and contadores[h[2]]==0: consumidos[nombre] = 0
		var cumple: bool = condicion(h,fraccion)
		if h[2]=="SALUD_BAJO":
			var anterior: bool = bajo_umbral.get(nombre,false)
			bajo_umbral[nombre] = cumple
			if anterior: continue
		if not disponible(nombre):
			if contadores.has(h[2]): consumidos[nombre] = contadores[h[2]]
			continue
		if cumple:
			activar(h)
			nuevas.append(nombre)
	return nuevas

func fin_ataque() -> void:
	for nombre: String in duraciones:
		duraciones[nombre] = maxi(0,duraciones[nombre]-1)

