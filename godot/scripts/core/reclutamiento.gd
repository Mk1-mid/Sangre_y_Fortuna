extends RefCounted

const M = preload("res://scripts/core/models.gd")
const E = preload("res://scripts/core/equipamiento.gd")
const NOMBRES: Array[String] = ["Aulo","Cayo","Lucio","Décimo","Marco","Quinto","Tito","Publio","Flavio","Sexto","Vibio","Servio","Cneo","Tiberio","Druso","Máximo","Félix","Nerio","Casio","Crispo","Valerio","Julio","Fabio","Prisco"]
const POTENCIALES: Array[String] = ["Común","Prometedor","Prodigio"]
const LIGAS: Array[String] = ["Bronce","Plata","Oro","Leyenda"]

static func liga(puntos: int) -> int:
	return 3 if puntos >= 500 else 2 if puntos >= 250 else 1 if puntos >= 100 else 0

static func plazas(e: M.Equipo) -> int:
	var libres: int = e.espacios_totales
	for g: M.Gladiador in e.gladiadores:
		if g.estado != "muerto": libres -= 1
	return maxi(0,libres)

static func costo_litera(e: M.Equipo) -> int:
	return 500*e.literas if e.literas < 5 and e.espacios_totales <= 8 else 0

static func emergencia(e: M.Equipo) -> bool:
	for g: M.Gladiador in e.gladiadores:
		if g.estado == "muerto" or g.hp_actual <= 0: continue
		if g.salud.baja() or g.ocupacion == "medico" or g.razon_ocupacion in ["curacion","enfermedad"]: continue
		# Asignar a todos a trabajos no concede un refuerzo subvencionado.
		return false
	return true

static func precio(e: M.Equipo, oferta: Dictionary) -> int:
	if oferta.auxilio: return clampi(e.dinero,0,50)
	return int(150 * pow(1.15,oferta.ficha.nivel))

static func renovar(e: M.Equipo, datos: Dictionary, perfil: String) -> void:
	var dia: int = datos.get("dia",1)
	if e.reclutamiento.get("dia",-1) == dia and e.reclutamiento.get("ofertas") is Array: return
	# Generador local para no alterar los sorteos de combates y eventos.
	var azar: RandomNumberGenerator = RandomNumberGenerator.new()
	azar.seed = (perfil + "/" + str(dia)).hash()
	var nombres: Array[String] = NOMBRES.duplicate()
	for g: M.Gladiador in e.gladiadores:
		if g.estado != "muerto": nombres.erase(g.nombre)
	var clases: Array = E.CLASES.duplicate()
	var minimo: int = 1 + liga(datos.get("puntos_liga",0))
	var ofertas: Array = []
	for i: int in 5:
		var auxilio: bool = i == 0
		var tipo: String = clases.pop_at(azar.randi_range(0,clases.size()-1))
		var nombre: String = nombres.pop_at(azar.randi_range(0,nombres.size()-1))
		var nivel: int = 1 if auxilio else azar.randi_range(minimo,minimo+1)
		var g: M.Gladiador = M.Gladiador.new({"tipo":tipo,"nombre":nombre})
		g.edad = azar.randi_range(18,35)
		g.potencial = POTENCIALES[0 if auxilio else azar.randi_range(0,2)]
		while g.nivel < nivel:
			g.ganar_xp(g.xp_para_siguiente_nivel())
		g.hp_actual = g.hp
		# El refuerzo de emergencia lucha con el arma innata, sin botín revendible.
		if not auxilio:
			var arma: String = "2" if tipo == "Hoplomachus" else "1"
			var bolsa: Dictionary = {"inventario":{arma:1,"33":1,"36":1}}
			E.aplicar(bolsa,g,arma)
			E.aplicar(bolsa,g,"33")
			if tipo != "Retiarius": E.aplicar(bolsa,g,"36")
		ofertas.append({"id":"%d-%d" % [dia,i],"auxilio":auxilio,"ficha":g.serializar()})
	e.reclutamiento = {"dia":dia,"ofertas":ofertas}

static func disponibles(e: M.Equipo) -> Array:
	var lista: Array = []
	var urgente: bool = emergencia(e)
	for oferta: Dictionary in e.reclutamiento.get("ofertas",[]):
		if not oferta.auxilio or urgente: lista.append(oferta)
	return lista

static func contratar(e: M.Equipo, id: String) -> M.Gladiador:
	if plazas(e) == 0: return null
	for oferta: Dictionary in disponibles(e):
		if oferta.id != id: continue
		var costo: int = precio(e,oferta)
		if e.dinero < costo: return null
		var g: M.Gladiador = M.Gladiador.new(oferta.ficha)
		e.dinero -= costo
		e.gladiadores.append(g)
		M.Equipo.Identidad.ingreso(e,g,e.reclutamiento.dia,costo)
		g.carrera.procedencia="Reclutamiento de emergencia" if oferta.auxilio else "Mercado"
		e.reclutamiento.ofertas.erase(oferta)
		return g
	return null
