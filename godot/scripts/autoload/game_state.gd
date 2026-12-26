extends Node

const Duelo = preload("res://scripts/core/duelo.gd")
const Jornada = preload("res://scripts/core/jornada.gd")
const Progreso = preload("res://scripts/core/progreso.gd")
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

func nueva(nombre: String) -> bool:
	var ruta: String = SaveManager.ruta(nombre)
	if ruta.is_empty() or FileAccess.file_exists(ruta):
		return false
	var mundo: Dictionary = {}
	Jornada.Patricios.completar(mundo,1)
	# Plantilla inicial de data/saves/save_admin.json.
	var nuevo: M.Equipo = M.Equipo.new({"dinero":5000,"patricios":mundo})
	nuevo.gladiadores.append(M.Gladiador.new({"nombre":"Ferox","tipo":"Murmillo"}))
	nuevo.gladiadores.append(M.Gladiador.new({"nombre":"Velox","tipo":"Retiarius"}))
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
	# Reanudar un regreso interrumpido antes de dejar jugar con este perfil.
	if datos.get("fin_arena",false) and not cerrar_dia(true,nombre):
		if anterior: asignar(anterior,previo)
		else: equipo = null
		return false
	perfil = nombre
	duelo = null
	return true

func asignar(partida: M.Equipo, contenido: Dictionary) -> void:
	equipo = partida
	datos = contenido
	resumen = ""
	jornada = Jornada.new(equipo,datos)
	progreso = Progreso.new(equipo,datos)

func guardar(destino: String = perfil) -> bool:
	var salida: Dictionary = equipo.serializar()
	for clave: String in ["inventario","reservas","fin_arena","dia","puntos_liga","facilities","evento_pendiente","progreso_ludus","patricios"]:
		if datos.has(clave):
			salida[clave] = datos[clave]
	return SaveManager.guardar_equipo_partida(destino,M.Equipo.new(salida)) == OK

func precio(item: Array, venta: bool) -> int:
	return int(item[2] * equipo.modificador_mercado() * (0.5 if venta else 1.0))

func comerciar(item: Array, venta: bool) -> bool:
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
		copias.pop_front()
	datos.inventario = inventario
	equipo.dinero += oro if venta else -oro
	if not venta:
		progreso.compra(item[0])
	if guardar():
		return true
	cargar(perfil)
	return false

func confirmar(mensaje: String) -> String:
	if guardar():
		return mensaje
	cargar(perfil)
	return "No se pudo guardar el cambio"

# Guardar día y marca de regreso en la misma escritura atómica.
func cerrar_dia(desde_arena: bool, destino: String = perfil) -> bool:
	if datos.get("fin_arena",false) != desde_arena or datos.get("evento_pendiente",-1) >= 0:
		return false
	var anterior: M.Equipo = equipo
	var previos: Dictionary = datos
	asignar(M.Equipo.new(equipo.serializar()),datos.duplicate(true))
	jornada.avanzar()
	datos.fin_arena = false
	if not guardar(destino):
		asignar(anterior,previos)
		return false
	resumen = jornada.resumen
	return true

func finalizar() -> String:
	if not duelo or not duelo.terminado() or duelo.liquidado:
		return ""
	duelo.liquidado = true
	datos.fin_arena = true
	var g: M.Gladiador = equipo.gladiadores[duelo.indice]
	var victoria: bool = duelo.vida[0] > 0
	var puntos: int = [10,20,40,80][duelo.dificultad]
	var xp: int = 50 if victoria else 25
	xp = int(xp*(1.0+duelo.bono.get("XP_BONUS",0.0)))
	g.combates_totales += 1
	g.pociones.clear()
	if victoria:
		g.combates_ganados += 1
		g.dinero_generado += 100
		equipo.dinero += 100
		equipo.racha_victorias_limpias += 1
		equipo.modificar_honra(2 if equipo.racha_victorias_limpias >= 5 else 1)
	else:
		g.combates_perdidos += 1
		puntos = maxi(5,puntos/2)
	datos.puntos_liga = int(datos.get("puntos_liga",0))+puntos
	var previo: int = g.nivel
	g.ganar_xp(xp)
	progreso.sumar("auto_nivel_up",g.nivel-previo)
	progreso.registrar(g,victoria,duelo.dificultad,duelo.actores[1][0])
	# combate.py usa salud simulada y curar_en_base al regresar.
	g.hp_actual = g.hp
	g.estado = "sano"
	# Si falla el primer guardado, conservar el resultado en memoria para reintentar al volver.
	if not guardar():
		return "Resultado sin guardar. Reintenta al regresar al Ludus."
	return "%s    ·    +%d XP    ·    +%d pts" % ["Victoria    ·    +100 oro" if victoria else "Derrota",xp,puntos]
