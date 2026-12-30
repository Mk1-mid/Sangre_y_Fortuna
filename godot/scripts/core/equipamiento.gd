extends RefCounted

const R = preload("res://scripts/core/reliquias.gd")

const M = preload("res://scripts/core/models.gd")
const Arsenal = preload("res://scripts/core/armamento.gd")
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
	"14":{"defense":2,"hp":10,"peso":0.5,"tier":1,"slot":"armor"},
	"15":{"defense":5,"hp":15,"peso":1.5,"tier":1,"slot":"armor"},
	"16":{"defense":10,"hp":20,"peso":4,"tier":1,"slot":"armor"},
	"17":{"defense":12,"hp":25,"peso":5,"tier":2,"slot":"armor"},
	"18":{"defense":14,"hp":20,"peso":4.5,"tier":2,"slot":"armor"},
	"19":{"defense":10,"hp":0,"peso":2,"tier":2,"slot":"escudo"},
	"20":{"defense":18,"hp":30,"peso":6.5,"tier":3,"slot":"armor"},
	"21":{"defense":20,"hp":35,"peso":7,"tier":3,"slot":"armor"},
	"22":{"defense":20,"hp":0,"peso":5.5,"tier":3,"slot":"casco"},
	"23":{"defense":25,"hp":0,"peso":8,"tier":3,"slot":"armor"},
	"24":{"defense":28,"hp":40,"peso":8.5,"tier":4,"slot":"armor"},
	"25":{"defense":30,"hp":50,"peso":9,"tier":4,"slot":"armor"},
	"26":{"defense":32,"hp":60,"peso":9.5,"tier":4,"slot":"armor"},
	"27":{"tipo":"heal","valor":50},
	"28":{"tipo":"heal","valor":100},
	"29":{"tipo":"attack","valor":10},
	"30":{"tipo":"defense","valor":5},
	"31":{"tipo":"speed","valor":5},
	"32":{"attack":16,"agilidad":1,"peso":1.8,"critico_bonus":5,"tier":3,"str_requirement":20,"arquetipo":"tridente"},
	"33":{"defense":3,"hp":0,"peso":0.7,"tier":1,"slot":"casco"},
	"34":{"defense":9,"hp":0,"peso":2.0,"tier":2,"slot":"casco"},
	"35":{"defense":24,"hp":0,"peso":5.0,"tier":4,"slot":"casco"},
	"36":{"defense":4,"hp":0,"peso":1.0,"tier":1,"slot":"escudo"},
	"37":{"defense":15,"hp":0,"peso":3.2,"tier":3,"slot":"escudo"},
	"38":{"defense":21,"hp":0,"peso":4.5,"tier":4,"slot":"escudo"},
	"39":{"attack":5,"agilidad":1,"peso":0.9,"critico_bonus":1,"tier":1,"str_requirement":10,"arquetipo":"tridente"},
	"40":{"attack":7,"agilidad":3,"peso":0.7,"critico_bonus":4,"tier":2,"str_requirement":15,"arquetipo":"tridente"},
	"41":{"attack":7,"agilidad":2,"peso":0.4,"critico_bonus":5,"tier":2,"str_requirement":15,"arquetipo":"daga","clases":["Retiarius"]},
	"42":{"attack":18,"agilidad":0,"peso":2.3,"critico_bonus":5,"tier":3,"str_requirement":20,"arquetipo":"tridente"},
	"43":{"attack":14,"agilidad":4,"peso":1.1,"critico_bonus":8,"tier":3,"str_requirement":20,"arquetipo":"tridente"},
	"44":{"attack":20,"agilidad":5,"peso":1.5,"critico_bonus":10,"tier":4,"str_requirement":25,"arquetipo":"tridente"},
	"45":{"attack":26,"agilidad":-2,"peso":3.6,"critico_bonus":7,"tier":4,"str_requirement":25,"arquetipo":"tridente"},
	"46":{"attack":17,"agilidad":3,"peso":0.6,"critico_bonus":12,"tier":4,"str_requirement":25,"arquetipo":"daga","clases":["Retiarius"]},
	"47":{"attack":5,"agilidad":1,"peso":0.7,"critico_bonus":2,"tier":1,"str_requirement":10,"arquetipo":"sica"},
	"48":{"attack":8,"agilidad":-1,"peso":2.2,"critico_bonus":2,"tier":1,"str_requirement":10,"arquetipo":"falx"},
	"49":{"attack":10,"agilidad":2,"peso":1,"critico_bonus":4,"tier":2,"str_requirement":15,"arquetipo":"sica"},
	"50":{"attack":14,"agilidad":-1,"peso":2.8,"critico_bonus":3,"tier":2,"str_requirement":15,"arquetipo":"falx"},
	"51":{"attack":16,"agilidad":2,"peso":1.3,"critico_bonus":7,"tier":3,"str_requirement":20,"arquetipo":"sica"},
	"52":{"attack":21,"agilidad":-2,"peso":3.6,"critico_bonus":6,"tier":3,"str_requirement":20,"arquetipo":"falx"},
	"53":{"attack":22,"agilidad":4,"peso":1.4,"critico_bonus":11,"tier":4,"str_requirement":25,"arquetipo":"sica"},
	"54":{"attack":29,"agilidad":-3,"peso":4.5,"critico_bonus":8,"tier":4,"str_requirement":25,"arquetipo":"falx"},
	"55":{"attack":9,"agilidad":2,"peso":1.2,"critico_bonus":3,"tier":2,"str_requirement":15,"arquetipo":"lanza"},
	"56":{"attack":12,"agilidad":-1,"peso":2.6,"critico_bonus":2,"tier":2,"str_requirement":15,"arquetipo":"lanza"},
	"57":{"attack":15,"agilidad":3,"peso":1.5,"critico_bonus":7,"tier":3,"str_requirement":20,"arquetipo":"lanza"},
	"58":{"attack":20,"agilidad":-2,"peso":3.8,"critico_bonus":4,"tier":3,"str_requirement":20,"arquetipo":"lanza"},
	"59":{"attack":21,"agilidad":4,"peso":1.8,"critico_bonus":10,"tier":4,"str_requirement":25,"arquetipo":"lanza"},
	"60":{"attack":28,"agilidad":-3,"peso":4.8,"critico_bonus":6,"tier":4,"str_requirement":25,"arquetipo":"lanza"},
	"61":{"attack":6,"agilidad":0,"peso":1.3,"critico_bonus":0,"tier":1,"str_requirement":10,"arquetipo":"maza"},
	"62":{"attack":6,"agilidad":0,"peso":1.4,"critico_bonus":2,"tier":1,"str_requirement":10,"arquetipo":"hacha"},
	"63":{"attack":11,"agilidad":-1,"peso":2.3,"critico_bonus":2,"tier":2,"str_requirement":15,"arquetipo":"maza"},
	"64":{"attack":11,"agilidad":1,"peso":1.7,"critico_bonus":5,"tier":2,"str_requirement":15,"arquetipo":"hacha"},
	"65":{"attack":22,"agilidad":-3,"peso":4.6,"critico_bonus":2,"tier":3,"str_requirement":20,"arquetipo":"martillo"},
	"66":{"attack":16,"agilidad":3,"peso":1.4,"critico_bonus":8,"tier":3,"str_requirement":20,"arquetipo":"espada_corta"},
	"67":{"attack":23,"agilidad":-1,"peso":3,"critico_bonus":5,"tier":4,"str_requirement":25,"arquetipo":"maza"},
	"68":{"attack":31,"agilidad":-4,"peso":6,"critico_bonus":3,"tier":4,"str_requirement":25,"arquetipo":"martillo"},
	"69":{"defense":1,"hp":2,"peso":0.15,"tier":1,"slot":"brazo"},
	"70":{"defense":2,"hp":2,"peso":0.35,"tier":1,"slot":"brazo"},
	"71":{"defense":3,"hp":3,"peso":0.75,"tier":1,"slot":"brazo"},
	"72":{"defense":2,"hp":4,"peso":0.3,"tier":2,"slot":"brazo"},
	"73":{"defense":3,"hp":5,"peso":0.65,"tier":2,"slot":"brazo"},
	"74":{"defense":5,"hp":5,"peso":1.2,"tier":2,"slot":"brazo"},
	"75":{"defense":3,"hp":7,"peso":0.4,"tier":3,"slot":"brazo"},
	"76":{"defense":5,"hp":8,"peso":1,"tier":3,"slot":"brazo"},
	"77":{"defense":7,"hp":9,"peso":1.7,"tier":3,"slot":"brazo"},
	"78":{"defense":4,"hp":10,"peso":0.45,"tier":4,"slot":"brazo"},
	"79":{"defense":7,"hp":12,"peso":1.3,"tier":4,"slot":"brazo"},
	"80":{"defense":9,"hp":14,"peso":2.2,"tier":4,"slot":"brazo"},
	"81":{"defense":1,"hp":2,"peso":0.15,"tier":1,"slot":"pierna"},
	"82":{"defense":2,"hp":3,"peso":0.4,"tier":1,"slot":"pierna"},
	"83":{"defense":3,"hp":4,"peso":0.9,"tier":1,"slot":"pierna"},
	"84":{"defense":2,"hp":5,"peso":0.35,"tier":2,"slot":"pierna"},
	"85":{"defense":3,"hp":6,"peso":0.8,"tier":2,"slot":"pierna"},
	"86":{"defense":5,"hp":7,"peso":1.4,"tier":2,"slot":"pierna"},
	"87":{"defense":3,"hp":8,"peso":0.45,"tier":3,"slot":"pierna"},
	"88":{"defense":5,"hp":10,"peso":1.1,"tier":3,"slot":"pierna"},
	"89":{"defense":7,"hp":11,"peso":1.9,"tier":3,"slot":"pierna"},
	"90":{"defense":4,"hp":12,"peso":0.5,"tier":4,"slot":"pierna"},
	"91":{"defense":7,"hp":14,"peso":1.45,"tier":4,"slot":"pierna"},
	"92":{"defense":9,"hp":16,"peso":2.5,"tier":4,"slot":"pierna"},
	"93":{"defense":2,"hp":0,"peso":0.5,"tier":1,"slot":"escudo","bloqueo":2},
	"94":{"defense":6,"hp":3,"peso":1.8,"tier":1,"slot":"escudo","bloqueo":5},
	"95":{"defense":6,"hp":0,"peso":0.9,"tier":2,"slot":"escudo","bloqueo":4},
	"96":{"defense":13,"hp":5,"peso":3.2,"tier":2,"slot":"escudo","bloqueo":8},
	"97":{"defense":10,"hp":0,"peso":1.4,"tier":3,"slot":"escudo","bloqueo":6},
	"98":{"defense":19,"hp":8,"peso":4.8,"tier":3,"slot":"escudo","bloqueo":12},
	"99":{"defense":15,"hp":0,"peso":1.8,"tier":4,"slot":"escudo","bloqueo":8},
	"100":{"defense":26,"hp":12,"peso":6.2,"tier":4,"slot":"escudo","bloqueo":16},
	"101":{"attack":25,"agilidad":-2,"peso":4,"critico_bonus":6,"tier":4,"str_requirement":25,"arquetipo":"falx"},
	"102":{"attack":26,"agilidad":-2,"peso":4.2,"critico_bonus":6,"tier":4,"str_requirement":25,"arquetipo":"falx"},
	"103":{"attack":19,"agilidad":2,"peso":1.8,"critico_bonus":7,"tier":4,"str_requirement":25,"arquetipo":"espada_corta"},
	"104":{"attack":21,"agilidad":1,"peso":2.4,"critico_bonus":8,"tier":4,"str_requirement":25,"arquetipo":"espada_larga"},
	"105":{"attack":26,"agilidad":-3,"peso":5,"critico_bonus":6,"tier":4,"str_requirement":25,"arquetipo":"hacha_grande"},
}
const ATR: Dictionary = {"attack":"ATQ","defense":"DEF","speed":"AGI","heal":"HP"}

static func descripcion(id: String) -> String:
	var d: Dictionary = DATOS[id]
	if d.has("tipo"):
		return "+%d %s%s" % [d.valor,ATR[d.tipo]," · próximo duelo" if d.tipo != "heal" else ""]
	if d.has("attack"):
		return "+%d ATQ · %s" % [d.attack,d.arquetipo.capitalize()]
	if lateral(id): return "+%.2f DEF local · +%d HP" % [d.defense,d.hp]
	if d.slot=="escudo": return "+%d DEF · +%d HP · +%d%% bloqueo" % [d.defense,d.hp,d.get("bloqueo",3*d.tier)]
	return "+%d DEF · +%d HP" % [d.defense,d.hp]

static func id_de(nombre: String) -> String:
	if nombre=="Armadura Espartana": return "22"
	for item: Array in C.ITEMS:
		if item[1] == nombre: return item[0]
	return ""

const CLASES: Array[String] = ["Murmillo","Retiarius","Secutor","Thraex","Hoplomachus"]
const RANURAS: Dictionary = {
	"weapon":"Mano principal","escudo":"Mano secundaria",
	"casco":"Casco","armor":"Peto",
	"brazo_der":"Brazo derecho","brazo_izq":"Brazo izquierdo",
	"pierna_der":"Pierna derecha","pierna_izq":"Pierna izquierda"
}
const PERMISOS: Dictionary = {
	"sica":["Thraex"],"falx":["Thraex"],"maza":["Murmillo","Secutor"],
	"espada_corta":["Murmillo","Secutor","Thraex","Hoplomachus"],
	"tridente":["Retiarius"], "lanza":["Hoplomachus"],
	"hacha":["Murmillo","Secutor","Thraex"],
	"hacha_grande":["Murmillo","Secutor"], "martillo":["Murmillo","Secutor"],
	"espada_larga":["Murmillo","Secutor"],
	"escudo":["Murmillo","Secutor","Thraex","Hoplomachus"]
}

static func ranura(id: String) -> String:
	if DATOS[id].has("tipo"): return "pocion"
	return Arsenal.modelo(id).ranura

static func ocupa_ambas(g: M.Gladiador) -> bool:
	if not g.weapon: return false
	var id: String = id_de(g.weapon.nombre)
	return Arsenal.dos_manos(id) if id!="" else g.weapon.arquetipo=="hacha_grande"

static func clases(id: String) -> Array:
	if DATOS[id].has("clases"): return DATOS[id].clases
	return PERMISOS.get(DATOS[id].get("arquetipo",ranura(id)),CLASES)

static func lateral(id: String) -> bool:
	return ranura(id) in ["brazo","pierna"]

static func destino_de(id: String,izquierda: bool) -> String:
	if lateral(id): return ranura(id)+("_izq" if izquierda else "_der")
	return "izquierda" if izquierda else ranura(id)

static func versatil(g: M.Gladiador) -> bool:
	if not g.weapon or g.izquierda or g.escudo: return false
	var pieza: Arsenal.Modelo = Arsenal.modelo(id_de(g.weapon.nombre))
	return pieza!=null and pieza.empunadura=="versatil"

static func bloqueo(g: M.Gladiador,id: String, izquierda: bool = false) -> String:
	if g.estado=="muerto": return "Fallecido"
	if lateral(id): return ""
	if izquierda and ranura(id)!="weapon": return "Requiere arma"
	if ranura(id) == "pocion": return ""
	if g.tipo not in clases(id): return "Incompatible con "+g.tipo
	if izquierda:
		if not g.weapon: return "Falta arma principal"
		if Arsenal.modelo(id).empunadura not in ["una_mano","secundaria","pareada"]: return "Solo principal"
	elif ranura(id)=="weapon" and Arsenal.modelo(id).empunadura=="secundaria": return "Solo secundaria"
	if (izquierda or ranura(id)=="escudo") and ocupa_ambas(g):
		return "Quita el arma de dos manos"
	return ""

static func migrar(datos: Dictionary,g: M.Gladiador) -> void:
	for w: M.Weapon in [g.weapon,g.izquierda]:
		if w: R.preparar(w,id_de(w.nombre),g.nombre,g.uid,true)
	if g.estado=="muerto":
		recuperar_reliquias(datos,g)
		return
	for slot: String in ["weapon","escudo"]:
		var pieza: Variant = g.get(slot)
		if not pieza: continue
		var id: String = id_de(pieza.nombre)
		if id.is_empty(): continue
		if slot=="weapon": pieza.arquetipo = DATOS[id].arquetipo
		if bloqueo(g,id)!="": aplicar(datos,g,id,true)

static func devolver(inv: Dictionary,reservas: Dictionary,id: String,pieza: Variant) -> void:
	inv[id] = int(inv.get(id,0))+1
	if not reservas.has(id): reservas[id] = []
	reservas[id].append(pieza.serializar())

static func recuperar_reliquias(datos: Dictionary,g: M.Gladiador) -> void:
	if g.estado!="muerto": return
	for lado: String in ["izquierda","weapon"]:
		var w: M.Weapon = g.get(lado)
		if not w: continue
		var id: String = id_de(w.nombre)
		if not R.EFECTOS.has(id): continue
		R.preparar(w,id)
		w.cronica.caidos.append(g.nombre)
		if not w.cronica.has("ids_caidos"): w.cronica.ids_caidos = []
		while w.cronica.ids_caidos.size()<w.cronica.caidos.size()-1: w.cronica.ids_caidos.append("")
		w.cronica.ids_caidos.append(g.uid)
		aplicar(datos,g,id,true,lado=="izquierda")

static func tributo(datos: Dictionary, equipo: M.Equipo) -> String:
	var inv: Dictionary = datos.get("inventario",{})
	var reservas: Dictionary = datos.get("reservas",{})
	var presentes: Dictionary = {}
	for g: M.Gladiador in equipo.gladiadores:
		for w: M.Weapon in [g.weapon,g.izquierda]:
			if w: presentes[id_de(w.nombre)] = true
	for id: String in R.EFECTOS:
		if presentes.has(id) or inv.get(id,0)>0: continue
		var arma: M.Weapon = M.Weapon.new(DATOS[id])
		arma.nombre = Arsenal.modelo(id).modelo
		R.preparar(arma,id)
		devolver(inv,reservas,id,arma)
		datos.inventario = inv
		datos.reservas = reservas
		return arma.nombre
	return ""

static func aplicar(datos: Dictionary, g: M.Gladiador, id: String, quitar: bool = false, izquierda: bool = false) -> String:
	if not DATOS.has(id): return "Objeto desconocido"
	if izquierda and not lateral(id) and ranura(id)!="weapon": return "Requiere arma"
	var inv: Dictionary = datos.get("inventario",{})
	if not quitar and inv.get(id,0) < 1: return "Sin existencias"
	if not quitar:
		var error: String = bloqueo(g,id,izquierda)
		if error!="": return error
	var detalle: Dictionary = DATOS[id].duplicate()
	var nombre: String = C.ITEMS[int(id)-1][1]
	if detalle.has("tipo"):
		if quitar or g.estado == "muerto": return "No se puede usar"
		if detalle.tipo == "heal":
			if g.hp_actual >= g.hp: return "Salud completa"
			g.hp_actual = mini(g.hp,g.hp_actual+detalle.valor)
			g.estado = "sano" if g.hp_actual >= g.hp*0.75 else "herido" if g.hp_actual >= g.hp*0.25 or g.estado != "critico" else "critico"
		else:
			if g.pociones.has(detalle.tipo): return "Ya preparada para el próximo duelo"
			g.pociones[detalle.tipo] = detalle.valor
	else:
		var arma: bool = detalle.has("attack")
		var destino: String = destino_de(id,izquierda)
		var previo: Variant = g.get(destino)
		var anterior: String = id_de(previo.nombre) if previo else ""
		if previo and anterior.is_empty(): return "Objeto externo protegido"
		if quitar and anterior != id: return "Objeto no equipado"
		var reservas: Dictionary = datos.get("reservas",{})
		if not quitar and anterior == id:
			var copias: Array = reservas.get(id,[])
			var siguiente: String = copias.back().get("modificacion","") if copias else ""
			if siguiente==previo.modificacion: return "Ya equipado"
		var libera: bool = destino=="weapon" and (quitar or Arsenal.dos_manos(id))
		if g.izquierda and (libera or (destino=="escudo" and not quitar)):
			var otra: String = id_de(g.izquierda.nombre)
			if otra=="" or ranura(otra)!="weapon": return "Arma externa protegida"
			devolver(inv,reservas,otra,g.izquierda)
			g.izquierda = null
		if not quitar and (Arsenal.dos_manos(id) or destino=="izquierda") and g.escudo:
			var escudo_id: String = id_de(g.escudo.nombre)
			if escudo_id.is_empty() or ranura(escudo_id)!="escudo": return "Escudo externo protegido"
			devolver(inv,reservas,escudo_id,g.escudo)
			g.escudo = null
		if not quitar and not reservas.get(id,[]).is_empty():
			detalle = reservas[id].pop_back()
		if previo: devolver(inv,reservas,anterior,previo)
		detalle.nombre = nombre
		if arma:
			detalle.arquetipo = DATOS[id].arquetipo
			g.set(destino,null if quitar else M.Weapon.new(detalle))
			if not quitar:
				R.preparar(g.get(destino),id,g.nombre,g.uid)
				preload("res://scripts/core/legado.gd").heredar(g,g.get(destino),datos.get("dia",0))
		else:
			g.set(destino,null if quitar else M.Armor.new(detalle))
		datos.reservas = reservas
		g.calcular_stats_finales()
		if not quitar: g.equipado.emit(id)
	if not quitar: inv[id] -= 1
	datos.inventario = inv
	return g.nombre+"   ·   "+nombre+(" al inventario" if quitar else "")

static func apariencia(g: M.Gladiador) -> Dictionary:
	var vista: Dictionary = {}
	for lado: String in M.Gladiador.EXTREMIDADES:
		var pieza: M.Armor = g.get(lado)
		if pieza: vista[lado] = id_de(pieza.nombre)
	vista["uid"] = g.uid
	vista["aspecto"] = g.carrera.get("aspecto",{})
	vista["marcas"] = g.salud.expediente.narrativa.get("marcas",[])
	vista.merge({"casco":g.casco != null,"escudo":g.escudo != null,
		"izquierda":g.izquierda.arquetipo if g.izquierda else "",
		"id_izquierda":id_de(g.izquierda.nombre) if g.izquierda else "",
		"versatil":versatil(g),
		"id_casco":id_de(g.casco.nombre) if g.casco else "",
		"id_escudo":id_de(g.escudo.nombre) if g.escudo else "",
		"weapon":id_de(g.weapon.nombre) if g.weapon else "",
		"armor":id_de(g.armor.nombre) if g.armor else ""})
	return vista

