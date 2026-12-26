extends CharacterBody2D

const Energia = preload("res://scripts/combat/stamina.gd")
const Habilidades = preload("res://scripts/combat/habilidades.gd")
var stamina: Energia = Energia.new()
var habilidades: Habilidades
var esquivo_intento: int = -1
signal polvo(pos: Vector2)

const IA = preload("res://scripts/combat/fighter_ai.gd")
const Estado = preload("res://scripts/combat/state_machine.gd")
const Movimiento = preload("res://scripts/combat/movement.gd")
const Golpe = preload("res://scripts/combat/hitbox.gd")
const Blanco = preload("res://scripts/combat/hurtbox.gd")
const ALCANCES: Dictionary = {"daga":90,"espada_corta":126,"espada_larga":154,"lanza":194,"tridente":186,"martillo":118,"hacha":124,"hacha_grande":152}
var maquina: Estado = Estado.new()
var ia: IA
var equipo: int
var alcance: float
var tipo_arma: String
var rapidez: float
var frente: Vector2
var escape: Vector2
var intentos: int = 0
var reaccionado: int = -1
var sentido: float
var reloj: float = 0
var paso: Vector2
@onready var arma: Golpe = $Hitbox
@onready var blanco: Blanco = $Hurtbox

func iniciar(i: int, duelo: Variant) -> void:
	equipo = i
	blanco.equipo = i
	add_to_group("equipo_%d" % i)
	var tipo: String = duelo.tipos[i]
	ia = IA.new(tipo,duelo.talentos if i == 0 else {})
	var base: String = {"Hoplomachus":"lanza","Retiarius":"tridente","Thraex":"daga"}.get(tipo,"espada_corta")
	tipo_arma = duelo.arma if i == 0 and duelo.arma in ALCANCES else base
	alcance = ALCANCES[tipo_arma]
	arma.configurar(alcance)
	habilidades = Habilidades.new(tipo,duelo.actores[i])
	if i == 0:
		habilidades.lista = habilidades.lista.filter(func(h: Array) -> bool: return h[0] not in duelo.desactivadas)
	habilidades.aplicar(duelo.actores[i])
	duelo.vida[i] *= duelo.actores[i][1]/float(habilidades.base[1])
	rapidez = 165+duelo.actores[i][4]*4
	frente = Vector2.RIGHT if i == 0 else Vector2.LEFT
	arma.rotation = frente.angle()
	sentido = [-1,1].pick_random()

func decidir(dt: float, otro: Variant, limites: Rect2) -> void:
	reloj += dt
	maquina.avanzar(dt)
	paso = Vector2.ZERO
	var delta_pos: Vector2 = otro.position-position
	var distancia: float = delta_pos.length()
	if maquina.estado == Estado.BUSCAR:
		frente = delta_pos.normalized()
		arma.rotation = frente.angle()
		if stamina.agotado or stamina.valor < Energia.ATAQUE:
			stamina.recuperar(dt)
			if distancia < otro.alcance+70:
				paso = -frente*rapidez*0.45*dt
			return
		var amenaza: bool = otro.maquina.estado == Estado.PREPARAR and distancia < otro.alcance+32
		if amenaza and reaccionado != otro.intentos:
			reaccionado = otro.intentos
			match ia.reaccion():
				1:
					if stamina.gastar(Energia.BLOQUEO):
						maquina.cambiar(Estado.GUARDIA,otro.maquina.falta+0.15)
				2:
					if stamina.gastar(Energia.ESQUIVA):
						esquivo_intento = otro.intentos
						escape = Movimiento.esquivar(position,frente,limites)
						maquina.cambiar(Estado.ESQUIVAR,0.24)
						polvo.emit(position)
		if maquina.estado == Estado.BUSCAR:
			if distancia <= alcance+18 and stamina.gastar(Energia.ATAQUE):
				intentos += 1
				arma.consumido = false
				maquina.cambiar(Estado.PREPARAR,randf_range(0.20,0.32))
			else:
				var flanco: float = sin(reloj*3)*sentido*ia.evasion*0.16
				paso = frente.rotated(flanco)*rapidez*dt
	if maquina.estado == Estado.ESQUIVAR:
		paso = escape*rapidez*2.3*dt
	elif maquina.estado == Estado.RECUPERAR:
		stamina.recuperar(dt)
		paso = (frente.orthogonal()*sentido*0.34-frente*0.25)*rapidez*dt

func bloquea(origen: Vector2) -> bool:
	return maquina.estado == Estado.GUARDIA and frente.dot(position.direction_to(origen)) > 0

func mover(limites: Rect2) -> void:
	Movimiento.mover(self,paso,limites)

