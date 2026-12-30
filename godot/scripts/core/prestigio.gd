extends RefCounted

const RANGOS: Array[String] = ["Desconocido","Promesa","Reconocido","Veterano ilustre","Campeón de Roma","Ídolo del pueblo","Leyenda"]
const CORTES: Array[int] = [0,15,30,50,70,90,100]

static func valor(c: Dictionary) -> int:
	return clampi(c.get("prestigio",0),0,100)

static func rango(c: Dictionary) -> String:
	for i: int in range(6,0,-1):
		if valor(c)>=CORTES[i]: return RANGOS[i]
	return RANGOS[0]

static func victoria(c: Dictionary,dificultad: int,recuperado: bool,reliquia: bool,transferencia: bool) -> void:
	var puntos: int = valor(c)
	var limite: int = [30,60,100,100][dificultad]
	if puntos<limite: puntos=mini(limite,puntos+[1,2,3,5][dificultad])
	if not c.has("hitos"): c.hitos={}
	var logros: Dictionary = {"regreso":recuperado,"reliquia":reliquia,"zurdo":transferencia,"cinco":c.racha==5,"diez":c.racha==10}
	var premios: Dictionary = {"regreso":2,"reliquia":2,"zurdo":5,"cinco":3,"diez":5}
	for clave: String in logros:
		if logros[clave] and not c.hitos.has(clave):
			puntos+=int(premios[clave])
			c.hitos[clave]=true
	c.prestigio=mini(100,puntos)
