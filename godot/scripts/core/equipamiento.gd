extends RefCounted

const M = preload("res://scripts/core/models.gd")
const C = preload("res://scripts/core/catalogo.gd")
# Valores de store.py. El arquetipo traduce el nombre al alcance físico.
const DATOS: Dictionary = {
	"1":{"attack":3,"agilidad":1,"peso":0.5,"critico_bonus":2,"tier":1,"str_requirement":10,"arquetipo":"daga"},
	"2":{"attack":6,"agilidad":0,"peso":1.5,"critico_bonus":0,"tier":1,"str_requirement":10,"arquetipo":"lanza"},
	"3":{"attack":10,"agilidad":1,"peso":1.2,"critico_bonus":3,"tier":2,"str_requirement":15,"arquetipo":"espada_corta"},
	"4":{"attack":8,"agilidad":2,"peso":1,"critico_bonus":2,"tier":2,"str_requirement":15,"arquetipo":"tridente"},
	"5":{"attack":12,"agilidad":-1,"peso":3,"critico_bonus":1,"tier":2,"str_requirement":15,"arquetipo":"martillo"},
	"6":{"attack":15,"agilidad":0,"peso":2,"critico_bonus":5,"tier":3,"str_requirement":20,"arquetipo":"espada_corta"},
	"7":{"attack":18,"agilidad":1,"peso":2.2,"critico_bonus":6,"tier":3,"str_requirement":20,"arquetipo":"espada_corta"},
	"8":{"attack":16,"agilidad":-1,"peso":3.5,"critico_bonus":3,"tier":3,"str_requirement":20,"arquetipo":"hacha_grande"},
	"9":{"attack":20,"agilidad":0,"peso":2.5,"critico_bonus":7,"tier":4,"str_requirement":25,"arquetipo":"espada_larga"},
	"10":{"attack":25,"agilidad":2,"peso":2.8,"critico_bonus":10,"tier":4,"str_requirement":25,"arquetipo":"espada_larga"},
	"11":{"attack":22,"agilidad":1,"peso":2.2,"critico_bonus":8,"tier":4,"str_requirement":25,"arquetipo":"tridente"},
	"12":{"attack":24,"agilidad":0,"peso":2,"critico_bonus":6,"tier":4,"str_requirement":25,"arquetipo":"lanza"},
	"13":{"attack":20,"agilidad":3,"peso":2,"critico_bonus":9,"tier":4,"str_requirement":25,"arquetipo":"hacha"},
	"14":{"defense":2,"hp":10,"peso":0.5},
	"15":{"defense":5,"hp":15,"peso":1.5},
	"16":{"defense":10,"hp":20,"peso":4},
	"17":{"defense":12,"hp":25,"peso":5},
	"18":{"defense":14,"hp":20,"peso":4.5},
	"19":{"defense":10,"hp":0,"peso":2},
	"20":{"defense":18,"hp":30,"peso":6.5},
	"21":{"defense":20,"hp":35,"peso":7},
	"22":{"defense":20,"hp":0,"peso":5.5},
	"23":{"defense":25,"hp":0,"peso":8},
	"24":{"defense":28,"hp":40,"peso":8.5},
	"25":{"defense":30,"hp":50,"peso":9},
	"26":{"defense":32,"hp":60,"peso":9.5},
	"27":{"tipo":"heal","valor":50},
	"28":{"tipo":"heal","valor":100},
	"29":{"tipo":"attack","valor":10},
	"30":{"tipo":"defense","valor":5},
	"31":{"tipo":"speed","valor":5}
}
const ATR: Dictionary = {"attack":"ATQ","defense":"DEF","speed":"AGI","heal":"HP"}

static func descripcion(id: String) -> String:
	var d: Dictionary = DATOS[id]
	if d.has("tipo"):
		return "+%d %s%s" % [d.valor,ATR[d.tipo]," · próximo duelo" if d.tipo != "heal" else ""]
	if d.has("attack"):
		return "+%d ATQ · %s" % [d.attack,d.arquetipo.capitalize()]
	return "+%d DEF · +%d HP" % [d.defense,d.hp]

static func id_de(nombre: String) -> String:
	for item: Array in C.ITEMS:
		if item[1] == nombre: return item[0]
	return ""

static func aplicar(datos: Dictionary, g: M.Gladiador, id: String, quitar: bool = false) -> String:
	if not DATOS.has(id): return "Objeto desconocido"
	var inv: Dictionary = datos.get("inventario",{})
	if not quitar and inv.get(id,0) < 1: return "Sin existencias"
	var detalle: Dictionary = DATOS[id].duplicate()
	var nombre: String = C.ITEMS[int(id)-1][1]
	if detalle.has("tipo"):
		if quitar or g.estado == "muerto": return "No se puede usar"
		if detalle.tipo == "heal":
			if g.hp_actual >= g.hp: return "Salud completa"
			g.hp_actual = mini(g.hp,g.hp_actual+detalle.valor)
			g.estado = "sano" if g.hp_actual > g.hp*0.75 else "herido" if g.hp_actual > g.hp*0.25 else "critico"
		else:
			if g.pociones.has(detalle.tipo): return "Ya preparada para el próximo duelo"
			g.pociones[detalle.tipo] = detalle.valor
	else:
		var arma: bool = detalle.has("attack")
		var previo: Variant = g.weapon if arma else g.armor
		var anterior: String = id_de(previo.nombre) if previo else ""
		if previo and anterior.is_empty(): return "Objeto externo protegido"
		if quitar and anterior != id: return "Objeto no equipado"
		if not quitar and anterior == id: return "Ya equipado"
		var reservas: Dictionary = datos.get("reservas",{})
		if previo:
			inv[anterior] = int(inv.get(anterior,0))+1
			if not reservas.has(anterior): reservas[anterior] = []
			reservas[anterior].append(previo.serializar())
		if not quitar and not reservas.get(id,[]).is_empty():
			detalle = reservas[id].pop_back()
		detalle.nombre = nombre
		if arma:
			if detalle.get("arquetipo","desconocido") == "desconocido":
				detalle.arquetipo = DATOS[id].arquetipo
			g.weapon = null if quitar else M.Weapon.new(detalle)
		else:
			g.armor = null if quitar else M.Armor.new(detalle)
		datos.reservas = reservas
		g.calcular_stats_finales()
	if not quitar: inv[id] -= 1
	datos.inventario = inv
	return g.nombre+"   ·   "+nombre+(" al inventario" if quitar else "")

