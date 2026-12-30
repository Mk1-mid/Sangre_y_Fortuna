extends RefCounted

# El duelo conserva los parciales hasta la liquidación única en GameState.
var cortante: bool = false
var aturdidos: int = 0
var criticos: int = 0
var bloqueos: int = 0
var esquivas: int = 0
var causado: float = 0
var recibido: float = 0
var remate_izquierdo: bool = false
var herido: bool = false

static func cerrar(g: Variant,d: Variant,dia: int) -> void:
	var c: Dictionary = g.carrera
	var parte: Variant = d.parte
	var gano: bool = d.victoria_jugador()
	if not c.has("desde"): c.desde = dia
	c.ultimo = d.actores[1][0]
	c.racha = int(c.get("racha",0))+1 if gano else 0
	c.mejor = maxi(c.get("mejor",0),c.racha)
	for k: String in ["criticos","bloqueos","esquivas","causado","recibido"]:
		c[k] = c.get(k,0)+parte.get(k)
	c.tecnicas = int(c.get("tecnicas",0))+int(gano and d.causa_final=="incapacidad")
	c.herido = int(c.get("herido",0))+int(gano and parte.herido)
	c.zurdo = int(c.get("zurdo",0))+int(gano and parte.remate_izquierdo)
	c.transferencia = int(c.get("transferencia",0))+int(gano and d.manos[0].izquierda and d.manos[0].espera<=0)
	if not c.has("armas"): c.armas = {}
	if not c.has("reliquias"): c.reliquias = []
	var usadas: Array[String] = []
	for w: Variant in [g.weapon,g.izquierda]:
		if not w or w.nombre in usadas: continue
		usadas.append(w.nombre)
		if w.es_historica and w.nombre not in c.reliquias: c.reliquias.append(w.nombre)
	if usadas.is_empty(): usadas.append(preload("res://scripts/core/dano_fisico.gd").BASICAS.get(g.tipo,"espada_corta").capitalize())
	for nombre: String in usadas: c.armas[nombre] = int(c.armas.get(nombre,0))+1
