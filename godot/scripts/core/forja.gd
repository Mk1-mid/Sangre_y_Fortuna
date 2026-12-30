extends RefCounted

const E = preload("res://scripts/core/equipamiento.gd")
const M = preload("res://scripts/core/models.gd")
const MATERIALES: Dictionary = preload("res://scripts/core/jornada.gd").MATERIALES
const MODS: Dictionary = {
	"Aligerar":"−15 % de peso · −1 ATQ o DEF",
	"Reforzar":"+2 DEF · +0,6 peso",
	"Afilar":"+2 ATQ · +0,5 peso",
	"Equilibrar":"+1 AGI · −1 ATQ",
	"Empuñadura mejorada":"+2 puntos de crítico · −1 ATQ"
}

static func valida(id: String) -> bool:
	return E.DATOS.has(id) and E.ranura(id)!="pocion" and not E.R.EFECTOS.has(id)

static func vendible(datos: Dictionary,id: String) -> bool:
	var n: int = datos.get("inventario",{}).get(id,0)
	var reservas: Array = datos.get("reservas",{}).get(id,[])
	return n>0 and (n>reservas.size() or reservas.any(func(d: Dictionary) -> bool: return d.get("modificacion","")==""))

static func origen(id: String) -> String:
	match E.Arsenal.modelo(id).material:
		"madera","mimbre": return "aserradero"
		"cuero","lino": return "granja"
	return "cantera"

static func coste(id: String) -> int:
	return 30*int(E.DATOS[id].tier)

static func material(id: String,mod: String) -> String:
	var fuente: String = {"Aligerar":"granja","Equilibrar":"aserradero","Empuñadura mejorada":"granja"}.get(mod,"cantera")
	return MATERIALES[fuente][maxi(0,int(E.DATOS[id].tier)-2)]

static func retorno(id: String) -> String:
	return MATERIALES[origen(id)][1 if E.DATOS[id].tier==4 else 0]

# Las unidades sin serializar comparten catálogo. El resto conserva sus datos individuales.
static func ejemplares(datos: Dictionary,id: String) -> Array[Dictionary]:
	var piezas: Array[Dictionary] = []
	var n: int = datos.get("inventario",{}).get(id,0)
	if not valida(id) or n<=0: return piezas
	var guardadas: Array = datos.get("reservas",{}).get(id,[])
	if guardadas.size()>n: return piezas
	for i: int in range(guardadas.size()-1,-1,-1):
		var d: Dictionary = guardadas[i]
		if not d.get("es_historica",false) and d.get("rareza","")!="historica":
			piezas.append({"indice":i,"cantidad":1,"datos":d})
	if n>guardadas.size():
		piezas.append({"indice":-1,"cantidad":n-guardadas.size(),"datos":E.DATOS[id]})
	return piezas

static func opciones(id: String, pieza: Dictionary) -> Array[String]:
	var lista: Array[String] = []
	if not valida(id) or pieza.get("modificacion","")!="": return lista
	var arma: bool = E.ranura(id)=="weapon"
	var valor: float = pieza.get("attack" if arma else "defense",0)
	if valor>1 and pieza.get("peso",0)>0: lista.append("Aligerar")
	if not arma:
		lista.append("Reforzar")
		return lista
	if E.DATOS[id].arquetipo not in ["maza","martillo"]: lista.append("Afilar")
	if valor>1: lista.append_array(["Equilibrar","Empuñadura mejorada"])
	return lista

static func aplicar(e: M.Equipo, datos: Dictionary,id: String,indice: int,accion: String) -> bool:
	if datos.get("evento_pendiente",-1)>=0 or datos.get("fin_arena",false): return false
	var pieza: Dictionary = {}
	for copia: Dictionary in ejemplares(datos,id):
		if copia.indice==indice: pieza = copia.datos.duplicate(true)
	if pieza.is_empty(): return false
	var reservas: Dictionary = datos.get("reservas",{})
	var lista: Array = reservas.get(id,[])
	match accion:
		"Desmontar":
			var recuperado: String = retorno(id)
			e.materiales[recuperado] = int(e.materiales.get(recuperado,0))+1
			datos.inventario[id] -= 1
		"Priorizar": pass
		_:
			if accion not in opciones(id,pieza): return false
			if datos.get("facilities",{}).get("herrero_nivel",1)<E.DATOS[id].tier: return false
			var recurso: String = material(id,accion)
			if e.dinero<coste(id) or e.materiales.get(recurso,0)<1: return false
			var stat: String = "attack" if E.ranura(id)=="weapon" else "defense"
			match accion:
				"Aligerar":
					pieza.peso = snappedf(pieza.peso*0.85,0.001)
					pieza[stat] -= 1
				"Reforzar":
					pieza.defense += 2
					pieza.peso += 0.6
				"Afilar":
					pieza.attack += 2
					pieza.peso += 0.5
				"Equilibrar":
					pieza.agilidad += 1
					pieza.attack -= 1
				"Empuñadura mejorada":
					pieza.critico_bonus += 2
					pieza.attack -= 1
			pieza.modificacion = accion
			e.dinero -= coste(id)
			e.materiales[recurso] -= 1
	if indice>=0: lista.remove_at(indice)
	if accion!="Desmontar":
		pieza.nombre = E.C.ITEMS[int(id)-1][1]
		lista.append(pieza)
	reservas[id] = lista
	datos.reservas = reservas
	return true
