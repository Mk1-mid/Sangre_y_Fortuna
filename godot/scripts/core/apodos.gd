extends RefCounted

const P = preload("res://scripts/core/prestigio.gd")
const D = preload("res://scripts/core/dominio.gd")
# Clave estable, requisito, título y texto de ceremonia.
const REGLAS: Dictionary = {
	"operado":[3,"El Inquebrantable","Volvió a combatir tras tres cirugías."],
	"transferencia":[1,"El Zurdo","Venció tras completar el cambio de mano."],
	"retorno":[1,"El Renacido","Ganó su primer combate tras una incapacitación."],
	"marcas":[5,"El Marcado","Lleva cinco cicatrices."],
	"critico":[5,"El Inmortal","Sobrevivió a cinco finales en estado crítico."],
	"aliento":[1,"El Último Aliento","Venció con un 5 % de vida o menos."],
	"hachas":[10,"El Berserker","Ganó diez duelos con dos hachas."],
	"bloqueos":[100,"El Muro","Bloqueó cien golpes."],
	"limpias":[3,"El Intocable","Ganó tres duelos sin recibir daño."],
	"cortes":[15,"El Segador","Decidió quince duelos con golpes cortantes."],
	"esquivas":[100,"El Fantasma","Esquivó cien ataques."],
	"rupturas":[25,"El Rompescudos","Provocó veinticinco rupturas de guardia."],
	"veneno":[5,"La Serpiente","Ganó cinco veces con veneno."],
	"sangrado":[5,"El Desangrador","Ganó cinco veces por sangrado."],
	"aturdidos":[10,"El Martillo","Aturdió diez veces con armas contundentes."],
	"ambidiestro":[10,"El Ambidiestro","Dominó la ambidestreza y ganó diez duelos duales."],
	"mejor":[10,"El Invicto","Encadenó diez victorias."],
	"combates":[50,"El Veterano","Disputó cincuenta combates oficiales."],
	"centurion":[100,"El Centurión","Disputó cien combates oficiales."],
	"legendarias":[5,"El Matagigantes","Venció cinco veces en Legendaria."],
	"victorias":[30,"El Campeón","Logró treinta victorias oficiales."],
	"imparable":[20,"El Imparable","Encadenó veinte victorias."],
	"prestigio":[90,"El Favorito de Roma","Alcanzó 90 de prestigio."],
	"fortuna":[3,"El Hijo de la Fortuna","Ganó tres veces seguidas con menos del 15 % de vida."],
	"heredero":[1,"El Heredero","Venció con la reliquia de un compañero caído."],
	"coleccion":[3,"El Coleccionista","Venció con tres reliquias diferentes."],
	"elegido":[20,"El Elegido","Ganó veinte duelos con la misma reliquia."],
	"fundador":[100,"El Fundador","Cumplió cien días como fundador del Ludus."],
	"maestro":[3,"El Maestro","Dominó tres familias de armas."],
	"leyenda":[50,"La Leyenda","Logró cincuenta victorias y 100 de prestigio."]
}

static func nombre(g: Variant) -> String:
	var clave: String=g.carrera.get("favorito","")
	return g.nombre+" «"+REGLAS[clave][1]+"»" if REGLAS.has(clave) else g.nombre

# Una baja ya cerrada en una partida antigua no demuestra que el próximo
# combate sea el primero desde el alta. Una baja abierta sí lo demuestra.
static func migrar(g: Variant,dia: int) -> void:
	var c: Dictionary=g.carrera
	if not c.has("lesiones_vistas"):
		c.lesiones_vistas=g.salud.historial.size()
		if g.salud.baja():
			c.regreso_pendiente=true
			c.incapacidad_pendiente=4 in g.salud.bajas.values()
	evaluar(g,dia)

static func evaluar(g: Variant,dia: int) -> void:
	if g.estado=="muerto": return
	var c: Dictionary=g.carrera
	var valores: Dictionary=c.duplicate()
	valores.combates=g.combates_totales
	valores.centurion=g.combates_totales
	valores.victorias=g.combates_ganados
	valores.leyenda=g.combates_ganados if P.valor(c)==100 else 0
	valores.imparable=c.get("mejor",0)
	valores.marcas=g.salud.expediente.narrativa.get("marcas",[]).size()
	valores.fundador=dia-int(c.ingreso) if c.get("fundador_inicial",false) else 0
	valores.ambidiestro=c.get("duales",0) if D.nivel(g.dominio,D.DUAL)==5 else 0
	valores.maestro=0
	for familia: String in g.dominio:
		if familia!=D.DUAL and D.nivel(g.dominio,familia)==5: valores.maestro+=1
	var trofeos: Dictionary=c.get("triunfos_reliquia",{})
	valores.coleccion=trofeos.size()
	valores.elegido=trofeos.values().max() if trofeos else 0
	for clave: String in REGLAS:
		if valores.get(clave,0)<REGLAS[clave][0] or c.get("apodos",{}).has(clave): continue
		if not c.has("apodos"): c.apodos={}
		if not c.has("pendientes"): c.pendientes=[]
		c.apodos[clave]=dia
		c.pendientes.append(clave)

static func sumar(c: Dictionary,clave: String,cantidad: int=1) -> void:
	c[clave]=int(c.get(clave,0))+cantidad

# Se ejecuta tras aplicar HP y antes de añadir el trauma del duelo actual.
static func combate(g: Variant,d: Variant,dia: int) -> void:
	if g.estado=="muerto": return
	var c: Dictionary=g.carrera
	var gano: bool=d.victoria_jugador()
	var cirugias: int=0
	for r: Dictionary in g.salud.expediente.ingresos:
		if r.tipo=="cirugia" and r.estado=="alta": cirugias+=1
	c.operado=cirugias
	var ultima: int=int(c.get("lesiones_vistas",0))
	var incapacitado: bool=c.get("incapacidad_pendiente",false)
	var grave: bool=c.get("regreso_pendiente",false)
	c.erase("incapacidad_pendiente")
	for i: int in range(ultima,g.salud.historial.size()):
		var gravedad: int=g.salud.historial[i].gravedad
		if gravedad>=3: grave=true
		if gravedad==4: incapacitado=true
	c.regreso_pendiente=grave and not gano
	c.lesiones_vistas=g.salud.historial.size()
	if g.estado=="critico": sumar(c,"critico")
	sumar(c,"rupturas",d.estados[1].aplicaciones.get("ruptura",0))
	sumar(c,"aturdidos",d.parte.aturdidos)
	var fraccion: float=d.vida[0]/maxf(1,d.actores[0][1])
	c.fortuna=int(c.get("fortuna",0))+1 if gano and fraccion<0.15 else 0
	if gano:
		if incapacitado: c.retorno=1
		if fraccion<=0.05: c.aliento=1
		if d.parte.recibido==0: sumar(c,"limpias")
		if d.parte.cortante: sumar(c,"cortes")
		if d.causa_final in ["veneno","sangrado"]: sumar(c,d.causa_final)
		if d.dificultad==3: sumar(c,"legendarias")
		if g.weapon and g.izquierda:
			sumar(c,"duales")
			if g.weapon.arquetipo=="hacha" and g.izquierda.arquetipo=="hacha": sumar(c,"hachas")
		var vistas: Array[String]=[]
		for w: Variant in [g.weapon,g.izquierda]:
			if not w or not w.es_historica or w.nombre in vistas: continue
			vistas.append(w.nombre)
			if not c.has("triunfos_reliquia"): c.triunfos_reliquia={}
			sumar(c.triunfos_reliquia,w.nombre)
			for uid: String in w.cronica.get("ids_caidos",[]):
				if uid!="" and uid!=g.uid: c.heredero=1
		P.victoria(c,d.dificultad,grave,not vistas.is_empty(),d.manos[0].izquierda and d.manos[0].espera<=0)
	evaluar(g,dia)
