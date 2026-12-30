extends RefCounted

const M = preload("res://scripts/core/models.gd")
const D = preload("res://scripts/core/duelo.gd")
const Liga = preload("res://scripts/core/reclutamiento.gd")
const PLAZO: int = 3
const PENALIZACION: int = 3
const OBJETIVOS: Dictionary = {
	"victoria":"Gana un combate oficial",
	"margen":"Gana con al menos 50 % de vida",
	"impacto":"Gana con un crítico o bloqueo propio",
	"racha":"Gana dos combates oficiales seguidos",
	"inspirado":"Gana entrando Inspirado (moral ≥ 80)",
	"limpio":"Gana sin pociones de combate"
}

var equipo: M.Equipo
var nobles: Array
var estado: Dictionary

func _init(e: M.Equipo, datos: Dictionary, patricios: Array) -> void:
	equipo = e
	nobles = patricios
	if not datos.has("contratos"):
		datos.contratos = {"activo":{},"ofertas":[],"dia":0,"aviso":""}
	estado = datos.contratos
	renovar(datos.get("dia",1),datos.get("puntos_liga",0))

static func objetivo(c: Dictionary) -> String:
	if c.tipo == "clase": return "Gana con un "+c.clase
	return OBJETIVOS[c.tipo]+(" (%d/2)" % c.progreso if c.tipo=="racha" else "")

static func premio(c: Dictionary) -> String:
	var texto: String = "+%d oro" % c.oro
	if c.honra: texto += " · +%d honra" % c.honra
	if c.raciones: texto += " · +%d raciones" % c.raciones
	return texto

func renovar(dia: int, puntos: int) -> void:
	if estado.dia == dia: return
	estado.dia = dia
	estado.ofertas = []
	if nobles.is_empty(): return
	var clases: Array[String] = []
	for g: M.Gladiador in equipo.gladiadores:
		if g.estado != "muerto" and g.tipo not in clases: clases.append(g.tipo)
	var nivel: int = Liga.liga(puntos)
	var base: int = 50 + 30*nivel + int(equipo.honra/5.0)*5
	var tipos: Array[String] = [
		"victoria" if clases.is_empty() or dia%2 == 1 else "clase",
		"margen" if dia%2 == 1 else "impacto",
		["racha","inspirado","limpio"][(dia-1)%3]
	]
	for i: int in 3:
		var noble: Dictionary = nobles[(dia-1+i)%nobles.size()]
		var tipo: String = tipos[i]
		var clase: String = clases[((dia-1)/2)%clases.size()] if tipo=="clase" else ""
		estado.ofertas.append({
			"id":"%d/%d" % [dia,i],"patricio":noble.nombre,"tipo":tipo,"clase":clase,
			"vence":dia+PLAZO-1,"progreso":0,"oro":base+[0,25,40][i]+(40 if tipo=="racha" else 0)+(25 if noble.afinidad>=50 else 0),
			"honra":1 if i==1 else 0,"raciones":3+nivel if i==2 else 0
		})

func aceptar(id: String) -> bool:
	if not estado.activo.is_empty() or estado.aviso != "": return false
	for oferta: Dictionary in estado.ofertas:
		if oferta.id == id:
			estado.activo = oferta.duplicate(true)
			return true
	return false

func registrar(duelo: D) -> void:
	var c: Dictionary = estado.activo
	if c.is_empty() or not duelo.terminado() or estado.dia > c.vence: return
	if not duelo.victoria_jugador():
		c.progreso = 0
		return
	match c.tipo:
		"victoria": pass
		"clase":
			if duelo.tipos[0] != c.clase: return
		"margen":
			if duelo.vida[0]*2 < duelo.actores[0][1]: return
		"impacto":
			if not duelo.critico_o_bloqueo: return
		"racha":
			c.progreso += 1
			if c.progreso < 2: return
		"inspirado":
			if not duelo.inspirado: return
		"limpio":
			if duelo.con_pociones: return
		_: return
	equipo.ingresar(c.oro)
	equipo.modificar_honra(c.honra)
	equipo.raciones += int(c.raciones)
	estado.aviso = "Contrato cumplido · "+c.patricio+" · "+premio(c)
	estado.activo = {}

func cerrar(dia: int, puntos: int) -> String:
	var aviso: String = estado.aviso
	estado.aviso = ""
	var c: Dictionary = estado.activo
	if not c.is_empty() and dia > c.vence:
		aviso = "Contrato vencido · "+c.patricio
		for noble: Dictionary in nobles:
			if noble.nombre == c.patricio:
				noble.afinidad = maxi(-100,int(noble.afinidad)-PENALIZACION)
				aviso += " · −%d afinidad" % PENALIZACION
				break
		estado.activo = {}
	renovar(dia,puntos)
	return aviso
