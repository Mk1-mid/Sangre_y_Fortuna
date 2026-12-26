extends RefCounted

# Traslado de BONUS_POR_NIVEL y obtener_bonus_talentos de talents.py.
const RAMAS: Dictionary = {
	"fuerza":[["ATK",0.08],["ATK",0.08],["ATK",0.08],["CRITICO",0.10],["ATK",0.25]],
	"resistencia":[["DEFENSA",0.08],["DEFENSA",0.08],["DEFENSA",0.08],["HP_MAX",0.10],["DEFENSA",0.30]],
	"agilidad":[["SPD",0.10],["SPD",0.10],["SPD",0.10],["ESQUIVA",0.08],["ESQUIVA",0.40]],
	"tecnica":[["CRITICO",0.05],["CRITICO",0.05],["CRITICO",0.05],["ATK",0.05],["XP_BONUS",0.20]]
}

static func bonus(arbol: Dictionary, limite: int = 5) -> Dictionary:
	var suma: Dictionary = {}
	for rama: String in RAMAS:
		for i: int in clampi(arbol.get(rama,0),0,limite):
			var par: Array = RAMAS[rama][i]
			suma[par[0]] = suma.get(par[0],0.0)+par[1]
	return suma

# Único cálculo de daño, extraído de Duelo.atacar (combat.py:110).
static func resolver(a: Array, b: Array) -> Dictionary:
	if randf()*100 < b[6]:
		return {"dano":0.0,"texto":"Esquiva"}
	var dano: float = maxf(1,int(a[2]*randf_range(0.8,1.2))-b[3]*0.5)
	var critico: bool = randf()*100 < a[5]
	if critico:
		dano = int(dano*1.8)
	return {"dano":dano,"texto":("¡Crítico! " if critico else "")+"−"+str(dano)}

