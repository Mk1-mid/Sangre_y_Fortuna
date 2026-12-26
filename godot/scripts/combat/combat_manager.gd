extends Node2D

const F = preload("res://scripts/combat/fighter.gd")
const Maestrias = preload("res://scripts/combat/maestrias.gd")
var maestras: Maestrias
const ESCENA = preload("res://scenes/arena/gladiador.tscn")
signal impacto(objetivo: int, texto: String)
signal habilidad(indice: int, nombre: String)
var equipos: Array = [[],[]]
var luchadores: Array[F] = []
var duelo: Variant
var limites: Rect2

func iniciar(partida: Variant, espacio: Rect2) -> void:
	duelo = partida
	maestras = Maestrias.new(duelo.talentos)
	limites = espacio
	for i: int in 2:
		var f: F = ESCENA.instantiate()
		add_child(f)
		equipos[i].append(f)
		luchadores.append(f)
		f.position = espacio.get_center()+Vector2((2*i-1)*310,0)
		f.iniciar(i,duelo)
		actualizar(f)

func avanzar(dt: float) -> void:
	if duelo.terminado(): return
	for f: F in luchadores:
		var otro: F = equipos[1-f.equipo][0]
		var termina: bool = f.maquina.estado == F.Estado.GOLPEAR and f.maquina.falta <= dt
		if termina:
			if not f.arma.consumido and otro.esquivo_intento == f.intentos:
				registrar(f,otro,"Esquiva")
				impacto.emit(otro.equipo,"Esquiva")
			if not f.arma.consumido:
				fin_ataque(f)
				actualizar(f)
		f.decidir(dt,otro,limites)
	for f: F in luchadores:
		f.mover(limites)
	# La iniciativa sólo desempata contactos en el mismo paso físico.
	for i: int in [duelo.turno,1-duelo.turno]:
		resolver(luchadores[i],luchadores[1-i])

func resolver(a: F, b: F) -> void:
	if duelo.terminado() or a.equipo == b.equipo or a.maquina.estado != F.Estado.GOLPEAR:
		return
	if not a.arma.contacto(b.blanco): return
	var texto: String = "Bloqueo" if b.bloquea(a.position) else duelo.impactar(a.equipo)
	fin_ataque(a)
	registrar(a,b,texto)
	impacto.emit(b.equipo,texto)

func fin_ataque(f: F) -> void:
	f.habilidades.fin_ataque()
	if f.equipo == 0:
		maestras.fin_ataque()

func registrar(a: F, b: F, texto: String) -> void:
	if texto == "Esquiva":
		if b.equipo == 0:
			maestras.esquivar()
		b.habilidades.contadores.ESQUIVAS_CONSECUTIVAS += 1
	else:
		b.habilidades.contadores.ESQUIVAS_CONSECUTIVAS = 0
	if texto.begins_with("¡Crítico!"):
		a.habilidades.contadores.CRITICOS_PROPIOS += 1
		b.habilidades.contadores.CRITICOS_RECIBIDOS += 1
	actualizar(a)
	actualizar(b)

func actualizar(f: F) -> void:
	var i: int = f.equipo
	if i == 0:
		for nombre: String in maestras.actualizar(duelo,f.habilidades.base):
			habilidad.emit(i,nombre)
	for nombre: String in f.habilidades.evaluar(duelo.vida[i]/duelo.actores[i][1]):
		habilidad.emit(i,nombre)
	f.habilidades.aplicar(duelo.actores[i])
	f.rapidez = 165+duelo.actores[i][4]*4

