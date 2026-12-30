extends Node

const Campana=preload("res://scripts/core/campana.gd")
const Retiro = preload("res://scripts/core/retiro.gd")
const Apodos = preload("res://scripts/core/apodos.gd")
const EquipoArmas = preload("res://scripts/core/equipamiento.gd")
const Forja = preload("res://scripts/core/forja.gd")

const Duelo = preload("res://scripts/core/duelo.gd")
const Jornada = preload("res://scripts/core/jornada.gd")
const Progreso = preload("res://scripts/core/progreso.gd")
const Reclutas = preload("res://scripts/core/reclutamiento.gd")
var duelo: Duelo
var jornada: Jornada
var progreso: Progreso

const M = preload("res://scripts/core/models.gd")
var equipo: M.Equipo
var perfil: String = ""
var datos: Dictionary = {}
var resumen: String = ""

func iniciar() -> void:
	if equipo == null and not cargar("Ludus"):
		nueva("Ludus")

const Tutorial = preload("res://scripts/core/tutorial.gd")
const Fundador = preload("res://scripts/core/fundador.gd")

func renombrar(g: M.Gladiador, nombre: String) -> bool:
	nombre = nombre.strip_edges()
	if not Fundador.valido(nombre) or duelo or not equipo.gladiadores.has(g) or g.estado=="muerto": return false
	var anterior: String = g.nombre
	g.nombre = nombre
	if guardar(): return true
	g.nombre = anterior
	return false

func nueva(nombre: String, fundadores: Array = []) -> bool:
	var ruta: String = SaveManager.ruta(nombre)
	if ruta.is_empty() or FileAccess.file_exists(ruta):
		return false
	var mundo: Dictionary = {}
	Jornada.Patricios.completar(mundo,1)
	# Capital inicial, excluido del progreso de ingresos.
	var nuevo: M.Equipo = M.Equipo.new({"dificultad_campana":fundadores[0].get("modo",1) if fundadores.size()==1 else (1 if fundadores.is_empty() else -1),"dinero":600,"patricios":mundo,"tutorial":Tutorial.nuevo() if fundadores.size()<=1 else {}})
	if fundadores.is_empty(): fundadores = [Fundador.sortear()]
	for ficha: Dictionary in fundadores:
		var nombre_inicial: String = ficha.nombre.strip_edges()
		if not Fundador.valido(nombre_inicial) or ficha.tipo not in Fundador.CLASES: return false
		var fundador: M.Gladiador = M.Gladiador.new({"nombre":nombre_inicial,"tipo":ficha.tipo})
		if fundadores.size()==1:
			var arma: String={"Hoplomachus":"2","Retiarius":"39","Thraex":"47","Murmillo":"61","Secutor":"62"}[ficha.tipo]
			var bolsa: Dictionary={"inventario":{arma:1,"33":1,"36":1}}
			EquipoArmas.aplicar(bolsa,fundador,arma)
			EquipoArmas.aplicar(bolsa,fundador,"33")
			if ficha.tipo!="Retiarius": EquipoArmas.aplicar(bolsa,fundador,"36")
		nuevo.gladiadores.append(fundador)
		M.Equipo.Identidad.ingreso(nuevo,fundador,1,0)
		fundador.carrera.fundador_inicial=true
		if ficha.has("aspecto"): fundador.carrera.aspecto = Fundador.normalizar(ficha.aspecto)
	if SaveManager.guardar_equipo_partida(nombre,nuevo) != OK:
		return false
	return cargar(nombre)

func cargar(nombre: String) -> bool:
	var partida: M.Equipo = SaveManager.cargar_equipo_partida(nombre)
	if partida == null:
		return false
	var previo: Dictionary = datos
	var anterior: M.Equipo = equipo
	asignar(partida,partida.serializar())
	for g: M.Gladiador in equipo.gladiadores: Apodos.migrar(g,datos.get("dia",1))
	# La libertad de una despedida aceptada no se revoca al cerrar el juego.
	for g: M.Gladiador in equipo.gladiadores.duplicate():
		if g.carrera.has("despedida"):
			g.carrera.erase("despedida")
			if not Retiro.resolver(equipo,datos,g,"despedida"):
				return false
			datos.fin_arena=true
	# Reanudar un regreso interrumpido antes de dejar jugar con este perfil.
	if datos.get("fin_arena",false) and not cerrar_dia(true,nombre):
		if anterior: asignar(anterior,previo)
		else: equipo = null
		return false
	perfil = nombre
	Reclutas.renovar(equipo,datos,perfil)
	duelo = null
	return true

func asignar(partida: M.Equipo, contenido: Dictionary) -> void:
	equipo = partida
	datos = contenido
	if not datos.has("dia"): datos.dia=1
	for g: M.Gladiador in equipo.gladiadores:
		preload("res://scripts/core/equipamiento.gd").migrar(datos,g)
	resumen = ""
	jornada = Jornada.new(equipo,datos)
	progreso = Progreso.new(equipo,datos)

func guardar(destino: String = perfil) -> bool:
	var salida: Dictionary = equipo.serializar()
	for clave: String in ["inventario","reservas","fin_arena","dia","puntos_liga","facilities","evento_pendiente","progreso_ludus","patricios","contratos","politica","doctore","personal","auxilio","corona","tutorial","dificultad_campana"]:
		if datos.has(clave):
			salida[clave] = datos[clave]
	return SaveManager.guardar_equipo_partida(destino,M.Equipo.new(salida)) == OK

func guia(accion: String) -> bool:
	var previo: Dictionary = datos.get("tutorial",{}).duplicate(true)
	if accion=="repetir": datos.tutorial = Tutorial.nuevo()
	elif accion in ["omitir","fin"]: datos.tutorial = {"activo":false,"cierre":accion}
	else: return false
	if guardar(): return true
	datos.tutorial = previo
	return false

func aceptar_contrato(id: String) -> bool:
	if duelo != null or datos.get("fin_arena",false) or not jornada.contratos.aceptar(id): return false
	if guardar(): return true
	jornada.contratos.estado.activo = {}
	return false

func reclutar(id: String) -> int:
	if datos.get("fin_arena",false): return -1
	var antes: int = equipo.dinero
	var ofertas: Array = equipo.reclutamiento.get("ofertas",[]).duplicate()
	var g: M.Gladiador = Reclutas.contratar(equipo,id)
	if not g: return -1
	if not guardar():
		equipo.gladiadores.pop_back()
		equipo.dinero = antes
		equipo.reclutamiento.ofertas = ofertas
		return -1
	progreso.observar(g)
	AudioManager.efecto("compra")
	return equipo.gladiadores.size()-1

func ampliar_barracas() -> bool:
	var costo: int = Reclutas.costo_litera(equipo)
	if costo <= 0 or equipo.dinero < costo or datos.get("fin_arena",false): return false
	equipo.dinero -= costo
	equipo.espacios_totales += 2
	equipo.literas += 1
	if guardar(): return true
	equipo.dinero += costo
	equipo.espacios_totales -= 2
	equipo.literas -= 1
	return false

func comprar_raciones() -> bool:
	var reserva: int = equipo.raciones
	var pendientes: Array[M.Gladiador] = jornada.comensales(true)
	if not jornada.comprar_raciones(): return false
	var previa: Dictionary = datos.get("tutorial",{}).duplicate(true)
	if Tutorial.activo(datos): datos.tutorial.compra = true
	if guardar():
		AudioManager.efecto("compra")
		return true
	datos.tutorial = previa
	equipo.raciones = reserva
	equipo.dinero += Jornada.PRECIO_PACK
	for g: M.Gladiador in pendientes: g.hambriento = true
	return false

func precio(item: Array, venta: bool) -> int:
	if venta: return int(item[2]*0.5)
	var base: int = int(item[2]*equipo.modificador_mercado())
	return base*(100-jornada.formacion.personal.descuento(item[0]))/100

func forjar(id: String,indice: int,accion: String) -> bool:
	if duelo or not Forja.aplicar(equipo,datos,id,indice,accion): return false
	if guardar(): return true
	cargar(perfil)
	return false

func comerciar(item: Array, venta: bool) -> bool:
	if EquipoArmas.R.EFECTOS.has(item[0]): return false
	var inventario: Dictionary = datos.get("inventario",{}).duplicate()
	var cantidad: int = inventario.get(item[0],0)
	var oro: int = precio(item,venta)
	if venta and cantidad <= 0:
		return false
	if not venta and (equipo.dinero < oro or item[3] > datos.get("facilities",{}).get("herrero_nivel",1)):
		return false
	inventario[item[0]] = cantidad + (-1 if venta else 1)
	var copias: Array = datos.get("reservas",{}).get(item[0],[])
	if venta and copias.size() > inventario[item[0]]:
		var indice: int = copias.find_custom(func(pieza: Dictionary) -> bool: return pieza.get("modificacion","")=="")
		if indice<0: return false
		copias.remove_at(indice)
	datos.inventario = inventario
	equipo.ingresar(oro if venta else -oro)
	if not venta:
		progreso.compra(item[0])
		if Tutorial.activo(datos) and EquipoArmas.ranura(item[0])!="pocion": datos.tutorial.compra = true
	if guardar():
		AudioManager.efecto("compra")
		return true
	cargar(perfil)
	return false

func decidir_rudis(uid: String,op: String) -> bool:
	if duelo!=null or datos.get("fin_arena",false) or datos.get("evento_pendiente",-1)>=0: return false
	var anterior: M.Equipo=equipo
	var previos: Dictionary=datos
	var copia: M.Equipo=M.Equipo.new(equipo.serializar())
	var d: Dictionary=datos.duplicate(true)
	var elegido: int=-1
	if op=="promover":
		if not Retiro.promover(copia,d,uid): return false
	else:
		if op not in ["libertad","contrato","doctore","ceremonia","rechazar"]: return false
		for i: int in copia.gladiadores.size():
			if copia.gladiadores[i].uid==uid: elegido=i
		if elegido<0: return false
		var g: M.Gladiador=copia.gladiadores[elegido]
		if op=="ceremonia":
			if not g.apto() or g.grado_carga()==4 or not g.carrera.has("solicitud") or g.carrera.has("libertad"): return false
			g.carrera.despedida=true
		elif not Retiro.resolver(copia,d,g,op): return false
	asignar(copia,d)
	Reclutas.renovar(equipo,datos,perfil)
	if not guardar():
		asignar(anterior,previos)
		return false
	if op=="ceremonia":
		duelo=Duelo.new(equipo.gladiadores[elegido],elegido,1)
		duelo.ceremonial=true
	return true

func elegir_apodo(uid: String,clave: String,adoptar: bool) -> bool:
	for g: M.Gladiador in equipo.gladiadores:
		if g.uid!=uid: continue
		var c: Dictionary=g.carrera
		if clave!="" and not c.get("apodos",{}).has(clave): return false
		var previo: Dictionary=c.duplicate(true)
		if adoptar: c.favorito=clave
		if c.has("pendientes"): c.pendientes.erase(clave)
		if guardar(): return true
		g.carrera=previo
	return false

func confirmar(mensaje: String) -> String:
	if guardar():
		return mensaje
	cargar(perfil)
	return "No se pudo guardar el cambio"

# Guardar día y marca de regreso en la misma escritura atómica.
func cerrar_dia(desde_arena: bool, destino: String = perfil) -> bool:
	if Campana.pendiente(datos): return false
	if datos.get("fin_arena",false) != desde_arena or datos.get("evento_pendiente",-1) >= 0:
		return false
	var anterior: M.Equipo = equipo
	var previos: Dictionary = datos
	asignar(M.Equipo.new(equipo.serializar()),datos.duplicate(true))
	jornada.avanzar()
	for g: M.Gladiador in equipo.gladiadores: Apodos.evaluar(g,datos.get("dia",1))
	Reclutas.renovar(equipo,datos,destino)
	datos.fin_arena = false
	if desde_arena: Campana.cerrar(equipo,datos,destino)
	if not guardar(destino):
		asignar(anterior,previos)
		return false
	resumen = jornada.resumen
	AudioManager.efecto("dia")
	return true

func continuar_era(op: String,nombre: String="",fundadores: Array=[]) -> bool:
	if duelo or datos.get("fin_arena",false) or not Campana.pendiente(datos): return false
	nombre=nombre.strip_edges()
	if op=="nueva":
		var ruta: String=SaveManager.ruta(nombre)
		if ruta=="" or FileAccess.file_exists(ruta): return false
	var anterior: Dictionary=datos.corona.duplicate(true)
	if not Campana.resolver(datos,op,nombre): return false
	if not guardar():
		datos.corona=anterior
		return false
	if op=="nueva" and not nueva(nombre,fundadores):
		datos.corona=anterior
		guardar()
		return false
	return true

func finalizar() -> String:
	if not duelo or not duelo.terminado() or duelo.liquidado:
		return ""
	duelo.liquidado = true
	datos.fin_arena = true
	var g: M.Gladiador = equipo.gladiadores[duelo.indice]
	if duelo.ceremonial:
		datos.fin_arena=false
		var gano: bool=duelo.victoria_jugador()
		g.carrera.erase("despedida")
		if not Retiro.resolver(equipo,datos,g,"victoria" if gano else "despedida"): return "No se pudo concluir la despedida"
		datos.fin_arena=true
		if not guardar(): return "Rudis concedida · Reintenta el guardado al regresar"
		return g.nombre+" · Libre · "+("Victoria ceremonial · +15 Honra" if gano else "Despedida · +10 Honra")
	preload("res://scripts/core/carrera.gd").cerrar(g,duelo,datos.get("dia",1))
	duelo.dominio.liquidar(g.dominio)
	g.bono_medico = 0
	g.proteccion_medica = 0
	var victoria: bool = duelo.victoria_jugador()
	var puntos: int = [10,20,40,80][duelo.dificultad]
	var xp: int = Duelo.recompensa(g.nivel,randf_range(0.9,1.1))
	if not victoria: xp = int(xp * 0.5)
	else: xp=roundi(xp*duelo.oro_base()/100.0)
	xp = int(xp*(1.0+duelo.bono.get("XP_BONUS",0.0)))
	g.combates_totales += 1
	g.pociones.clear()
	var premio: int=roundi(duelo.oro_base()*0.8) if g.carrera.has("libertad") else duelo.oro_base()
	var tributo: String = ""
	if victoria:
		EquipoArmas.R.victoria(g,duelo.actores[1][0],datos.get("dia",1))
		if duelo.dificultad==3: tributo = EquipoArmas.tributo(datos,equipo)
		g.combates_ganados += 1
		g.dinero_generado += premio
		equipo.ingresar(premio)
		if g.carrera.has("libertad"): g.carrera.pagado=int(g.carrera.get("pagado",0))+duelo.oro_base()-premio
		equipo.racha_victorias_limpias += 1
		equipo.modificar_honra(2 if equipo.racha_victorias_limpias >= 5 else 1)
	else:
		g.combates_perdidos += 1
		puntos = maxi(5,puntos/2)
	Campana.registrar(datos,g,duelo)
	datos.puntos_liga = int(datos.get("puntos_liga",0))+puntos
	g.registrar_pelea(victoria,true)
	duelo.aplicar_salud(g,1.0 if duelo.causa_final=="incapacidad" else randf())
	Apodos.combate(g,duelo,datos.get("dia",1))
	var desenlace: String = "Victoria" if victoria else "Derrota"
	if duelo.causa_final=="incapacidad": desenlace+=" técnica"
	g.salud.cerrar(duelo.traumas[0],datos.get("dia",1),duelo.actores[1][0],desenlace)
	preload("res://scripts/core/cronica.gd").combate(g,duelo,datos.get("dia",1))
	if g.estado == "muerto":
		EquipoArmas.recuperar_reliquias(datos,g)
		equipo.lamentar_baja()
	g.ganar_xp(xp)
	progreso.registrar(g,victoria,duelo.dificultad,duelo.actores[1][0])
	jornada.contratos.registrar(duelo)
	Tutorial.combate(datos,g)
	# Si falla el primer guardado, conservar el resultado en memoria para reintentar al volver.
	if not guardar():
		return "Resultado sin guardar. Reintenta al regresar al Ludus."
	return "%s    ·    +%d XP    ·    +%d pts" % ["Victoria    ·    +%d oro"%premio if victoria else "Derrota",xp,puntos]+"   ·   "+g.estado+(" · Tributo · "+tributo if tributo else "")
