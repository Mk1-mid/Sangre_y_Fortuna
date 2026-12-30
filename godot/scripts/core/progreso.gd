extends RefCounted

const M = preload("res://scripts/core/models.gd")
const E = preload("res://scripts/core/equipamiento.gd")
var metas: Dictionary = {
	"combate_1": [1, 100, 50, []],
	"combate_2": [3, 250, 150, []],
	"combate_3": [10, 500, 300, []],
	"nivel_1": [3, 150, 100, []],
	"nivel_2": [5, 300, 200, []],
	"dinero_1": [500, 200, 100, []],
	"dinero_2": [1000, 500, 250, []],
	"items_1": [5, 200, 150, []],
	"items_2": [10, 400, 300, []],
	"cadena_gloria_1": [5, 750, 500, []],
	"cadena_gloria_2": [25, 1500, 1000, ["espada_legendaria"]],
	"cadena_poder_1": [10, 500, 400, []],
	"cadena_poder_2": [20, 1000, 800, ["pocion_especial"]],
	"cadena_dinero_1": [5000, 1000, 600, []],
	"cadena_dinero_2": [15000, 2000, 1000, ["descuento_tienda"]],
	"side_apuesta": [3, 600, 400, ["pocion_especial"]],
	"side_coleccionista": [7, 800, 500, ["caja_sorpresa"]],
	"side_venganza": [1, 500, 350, []],
	"side_ascetismo": [5, 400, 300, []],
	"auto_primer_victima": [1, 50, 25, []],
	"auto_racha_10": [10, 1000, 600, ["medal_oro"]],
	"auto_comeback": [1, 300, 200, []],
	"auto_nivel_up": [1, 100, 50, []]
}

const REQUISITOS: Dictionary = {
	"cadena_gloria_2":"cadena_gloria_1",
	"cadena_poder_2":"cadena_poder_1",
	"cadena_dinero_2":"cadena_dinero_1"
}

var equipo: M.Equipo
var p: Dictionary

func _init(e: M.Equipo, datos: Dictionary) -> void:
	equipo = e
	if not datos.has("progreso_ludus"):
		datos.progreso_ludus = {"cobradas":[],"comprados":[],"premios":[]}
	p = datos.progreso_ludus
	for g: M.Gladiador in e.gladiadores:
		observar(g)

func observar(g: M.Gladiador) -> void:
	g.equipado.connect(registrar_pieza)
	g.subio_niveles.connect(registrar_niveles)
	for slot: String in E.RANURAS.keys()+["izquierda"]:
		var pieza: Variant = g.get(slot)
		if pieza:
			registrar_pieza(E.id_de(pieza.nombre))

func registrar_niveles(cantidad: int) -> void:
	sumar("auto_nivel_up",cantidad)

func registrar_pieza(id: String) -> void:
	if E.DATOS.get(id,{}).get("tier",0) != 2: return
	if not p.has("equipados_t2"): p.equipados_t2 = []
	if id not in p.equipados_t2: p.equipados_t2.append(id)

func activa(id: String) -> bool:
	if id == "auto_racha_10": return p.get("mejor",0) >= 5
	return not REQUISITOS.has(id) or REQUISITOS[id] in p.cobradas

func sumar(k: String, n: int = 1) -> void:
	p[k] = int(p.get(k,0))+n

func compra(id: String) -> void:
	sumar("items_1")
	if not id in p.comprados:
		p.comprados.append(id)
	p.sin_compras = 0

func registrar(g: M.Gladiador, victoria: bool, rango: int, tipo: String) -> void:
	p.ultimo = equipo.gladiadores.find(g)
	var clave: String = "derrotas_"+tipo
	if victoria:
		sumar("racha")
		sumar("sin_compras")
		if rango == 3:
			sumar("cadena_gloria_1")
		if p.get("derrotas",0) >= 3:
			p.auto_comeback = 1
		if p.get(clave,0) >= 3:
			p.side_venganza = 1
		p.derrotas = 0
		p.mejor = maxi(p.get("mejor",0),p.racha)
		p.austero = maxi(p.get("austero",0),p.sin_compras)
	else:
		sumar(clave)
		sumar("derrotas")
		p.racha = 0


func valor(id: String) -> int:
	var n: int = 0
	match id:
		"combate_1","combate_3","auto_primer_victima","cadena_gloria_2":
			for g: M.Gladiador in equipo.gladiadores:
				n += g.combates_ganados
		"nivel_1","nivel_2","cadena_poder_1","cadena_poder_2":
			for g: M.Gladiador in equipo.gladiadores:
				n = maxi(n,g.nivel)
		"dinero_1","dinero_2","cadena_dinero_1","cadena_dinero_2": n = equipo.oro_ganado_acumulado
		"combate_2","side_apuesta","auto_racha_10": n = p.get("mejor",0)
		"side_ascetismo": n = p.get("austero",0)
		"items_2": n = p.comprados.size()
		"side_coleccionista": n = p.get("equipados_t2",[]).size()
		_: n = p.get(id,0)
	return n

func cobrar(id: String) -> bool:
	if not activa(id) or id in p.cobradas or equipo.gladiadores.is_empty() or not metas.has(id):
		return false
	var meta: Array = metas[id]
	if valor(id) < meta[0]:
		return false
	if id == "auto_nivel_up":
		sumar(id,-1)
	else:
		p.cobradas.append(id)
	equipo.ingresar(meta[1])
	var g: M.Gladiador = equipo.gladiadores[clampi(p.get("ultimo",0),0,equipo.gladiadores.size()-1)]
	g.ganar_xp(meta[2])
	p.premios.append_array(meta[3])
	return true

