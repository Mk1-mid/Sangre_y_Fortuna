extends CharacterBody2D

const Energia = preload("res://scripts/combat/stamina.gd")
const Rasgo = preload("res://scripts/core/propiedades_arma.gd")
var modelo: String = ""
var modelo_izq: String = ""
const Estados = preload("res://scripts/core/estados.gd")
var estados: Estados
const Lesiones = preload("res://scripts/core/lesiones.gd")
const Manos = preload("res://scripts/combat/manos_combate.gd")
var lesiones: Lesiones = Lesiones.new()
var manos: Manos = Manos.new()
const Habilidades = preload("res://scripts/combat/habilidades.gd")
var costo_ataque: float = Energia.ATAQUE
var stamina: Energia = Energia.new()
var habilidades: Habilidades
var esquivo_intento: int = -1
signal polvo(pos: Vector2)

const IA = preload("res://scripts/combat/fighter_ai.gd")
const Estado = preload("res://scripts/combat/state_machine.gd")
const Movimiento = preload("res://scripts/combat/movement.gd")
const Golpe = preload("res://scripts/combat/hitbox.gd")
const Blanco = preload("res://scripts/combat/hurtbox.gd")
static var ALCANCES: Dictionary = preload("res://scripts/core/armamento.gd").alcances()
var maquina: Estado = Estado.new()
var ia: IA
var equipo: int
var alcance: float
var secundaria: Golpe
var coste_izquierda: float
var recarga_izq: float = 0
var ventana_izq: float = 0
const Dominio = preload("res://scripts/core/dominio.gd")
var dominio: Dominio
var familia_izq: String = ""
var gesto_izq: float = 0
var tipo_arma: String
var rapidez: float
var movilidad: float = 1.0
var frente: Vector2
var escape: Vector2
var intentos: int = 0
var contraataque: bool = false
var engano: bool = false
var persigue: bool = false
var margen_punta: float = 0.0
var invadio: bool = false
var vida_baja: bool = false
var reaccionado: int = -1
var sentido: float
var reloj: float = 0
var paso: Vector2
@onready var arma: Golpe = $Hitbox
@onready var blanco: Blanco = $Hurtbox

static func arma_para(tipo: String, equipada: String) -> String:
	if equipada in ALCANCES: return equipada
	return preload("res://scripts/core/dano_fisico.gd").BASICAS.get(tipo,"espada_corta")

func iniciar(i: int, duelo: Variant) -> void:
	equipo = i
	estados = duelo.estados[i]
	lesiones = duelo.lesiones[i]
	manos = duelo.manos[i]
	var perfil: Variant = duelo.ficha(i)
	dominio = perfil.dominio if perfil else Dominio.new({})
	stamina.maximo = perfil.resistencia_maxima if perfil else 100.0
	stamina.valor = stamina.maximo
	if perfil:
		movilidad = [1.08,1.0,0.92,0.85,0.85][perfil.carga]
		stamina.regeneracion = movilidad if perfil.carga<3 else 1.0
		stamina.gasto = 1.15 if perfil.carga>=3 else 1.0
	blanco.equipo = i
	add_to_group("equipo_%d" % i)
	var tipo: String = duelo.tipos[i]
	costo_ataque = Energia.ATAQUE + (perfil.peso_arma * 2.0 if perfil else 0.0)
	ia = IA.new(tipo,perfil.talentos if perfil else {})
	ia.bono_bloqueo = perfil.bloqueo if perfil else 0.0
	tipo_arma = arma_para(tipo,perfil.arma if perfil else "")
	alcance = ALCANCES[tipo_arma]
	if perfil:
		modelo = perfil.atuendo.weapon
		modelo_izq = perfil.atuendo.id_izquierda
		if Rasgo.LANZAS.has(modelo): alcance = Rasgo.LANZAS[modelo][0]
		if modelo=="40": costo_ataque *= 0.9
		if modelo=="43": stamina.regeneracion *= 1.08
		costo_ataque *= dominio.coste(tipo_arma)
	if perfil and perfil.atuendo.get("versatil",false): alcance *= 1.05
	if perfil and perfil.atuendo.get("izquierda","")!="":
		secundaria = arma.duplicate() as Golpe
		add_child(secundaria)
		secundaria.configurar(ALCANCES[perfil.atuendo.izquierda])
		coste_izquierda = (Energia.ATAQUE+perfil.peso_izquierda*2)*0.65
		if modelo_izq=="40": coste_izquierda *= 0.9
		familia_izq = perfil.atuendo.izquierda
		coste_izquierda *= dominio.coste(familia_izq)
	arma.configurar(alcance)
	habilidades = Habilidades.new(tipo,duelo.actores[i])
	if i==1 and not perfil and duelo.etapa<10:
		habilidades.lista=habilidades.lista.slice(0,duelo.etapa)
	habilidades.arma = tipo_arma
	if perfil:
		habilidades.lista = perfil.equipadas
		habilidades.escudo = perfil.atuendo.escudo
		habilidades.ligera = perfil.peso_protecciones<=6
		habilidades.pesada = perfil.peso_arma>=3 and not habilidades.escudo
	duelo.superviviente[i] = habilidades.tiene("Superviviente")
	estados.paso_firme = habilidades.tiene("Paso firme")
	if habilidades.tiene("Piel de hierro"): estados.plazos.sangrado = 0.6
	if habilidades.tiene("Casco de perseguidor"): estados.plazos.aturdimiento = 0.6
	if habilidades.tiene("Tolerancia al dolor"):
		estados.plazos.vulnerabilidad = 0.65
		estados.plazos.ralentizacion = 0.65
	if habilidades.tiene("Lectura del adversario"): ia.bono_bloqueo += 0.1
	habilidades.aplicar(duelo.actores[i])
	duelo.vida[i] *= duelo.actores[i][1]/float(habilidades.base[1])
	rapidez = (165+duelo.actores[i][4]*4)*movilidad
	frente = Vector2.RIGHT if i == 0 else Vector2.LEFT
	arma.rotation = frente.angle()
	sentido = [-1,1].pick_random()

func cambiar_mano() -> void:
	maquina.cambiar(Estado.BUSCAR)
	arma.consumido = true
	paso = Vector2.ZERO
	ventana_izq = 0
	gesto_izq = 0
	if habilidades.escudo: ia.bono_bloqueo = 0
	habilidades.escudo = false
	if manos.secundaria:
		modelo = modelo_izq
		tipo_arma = familia_izq
		costo_ataque = coste_izquierda/0.65
	if secundaria:
		secundaria.queue_free()
		secundaria = null
	modelo_izq = ""
	familia_izq = ""
	if manos.puno:
		modelo = ""
		tipo_arma = "desarmado"
		costo_ataque = Energia.ATAQUE*dominio.coste(tipo_arma)
		alcance = Manos.A.DESARMADO.alcance
	else:
		alcance = Rasgo.LANZAS[modelo][0] if Rasgo.LANZAS.has(modelo) else ALCANCES[tipo_arma]
	habilidades.arma = tipo_arma
	if manos.secundaria or manos.puno: habilidades.pesada = false
	arma.configurar(alcance)

func apertura() -> float:
	return 0 if manos.sin_apoyo else dominio.ventana()-lesiones.apertura

func ataque_impedido() -> bool:
	return manos.espera>0 or estados.tiene("aturdimiento") or estados.tiene("desarme")

func decidir(dt: float, otro: Variant, limites: Rect2) -> void:
	reloj += dt
	if secundaria:
		recarga_izq = maxf(0,recarga_izq-dt)
		ventana_izq = maxf(0,ventana_izq-dt)
		gesto_izq = maxf(0,gesto_izq-dt)
		secundaria.rotation = position.direction_to(otro.position).angle()
	margen_punta = maxf(0,margen_punta-dt)
	if margen_punta>0:
		var control: String = "inmovilizacion" if tipo_arma=="tridente" else "ralentizacion"
		if not otro.estados.tiene(control): margen_punta = 0
	ia.avanzar(dt)
	paso = Vector2.ZERO
	if manos.espera>0 or estados.tiene("aturdimiento"):
		manos.avanzar(dt)
		maquina.cambiar(Estado.BUSCAR)
		return
	if (estados.tiene("desarme") and maquina.estado in [Estado.PREPARAR,Estado.GOLPEAR]) or \
			(estados.tiene("ruptura") and maquina.estado==Estado.GUARDIA) or \
			(estados.tiene("inmovilizacion") and maquina.estado==Estado.ESQUIVAR):
		maquina.cambiar(Estado.BUSCAR)
	maquina.avanzar(dt)
	var delta_pos: Vector2 = otro.position-position
	var distancia: float = delta_pos.length()
	habilidades.distancia = distancia/alcance
	var recarga: float = dt*estados.recuperacion()*lesiones.regeneracion
	if vida_baja and habilidades.tiene("Respiración del coloso"): recarga *= 1.3
	if distancia<=120 and otro.habilidades.tiene("Presión asfixiante"): recarga *= 0.8
	var coste: float = costo_ataque-(6 if habilidades.activa("Estocada encadenada") else 0)
	coste *= lesiones.coste(manos.izquierda,manos.recargo)
	if maquina.estado == Estado.BUSCAR:
		frente = delta_pos.normalized()
		arma.rotation = frente.angle()
		if stamina.agotado or stamina.valor < coste*stamina.gasto:
			stamina.recuperar(recarga)
			if distancia < otro.alcance+70:
				paso = -frente*rapidez*0.45*dt
			return
		var amenaza: bool = otro.maquina.estado == Estado.PREPARAR and distancia < otro.alcance+32
		if amenaza and reaccionado != otro.intentos:
			reaccionado = otro.intentos
			var respuesta: int = ia.reaccion(otro.ia.presion>0,habilidades.activa("Posición de falange"))
			if respuesta==2 and ia.disputar_punta(tipo_arma,alcance,otro.alcance,distancia):
				respuesta = 1 if distancia>alcance else 0
			if not estados.tiene("ruptura") and sinergia_guardia(): respuesta = 1
			match respuesta:
				1:
					if permite_guardia() and stamina.gastar(Energia.BLOQUEO):
						maquina.cambiar(Estado.GUARDIA,otro.maquina.falta+0.15)
				2:
					if not estados.tiene("inmovilizacion") and (lesiones.esquiva>=1 or randf()<lesiones.esquiva) and stamina.gastar(Energia.ESQUIVA):
						esquivo_intento = otro.intentos
						escape = Movimiento.esquivar(position,frente,limites)
						maquina.cambiar(Estado.ESQUIVAR,0.24)
						polvo.emit(position)
		if maquina.estado == Estado.BUSCAR:
			if estados.tiene("desarme"):
				paso = -frente*rapidez*0.35*dt
			elif margen_punta>0 and habilidades.distancia<0.78 and estados.movilidad()>0 and not amenaza:
				paso = -frente*rapidez*dt
			elif distancia <= alcance+18 and stamina.gastar(coste):
				intentos += 1
				dominio.registrar(tipo_arma,false)
				engano = false
				persigue = otro.paso.dot(frente)>0 or habilidades.activa("Sin escapatoria")
				margen_punta = 0
				arma.consumido = false
				contraataque = ia.apertura>0 and tipo_arma=="lanza" and distancia>=alcance*0.5
				var tiempo: float = ia.preparacion(randf_range(0.20,0.32),tipo_arma,distancia/alcance)
				tiempo *= Rasgo.preparacion(modelo)
				if ia.disputar_punta(tipo_arma,alcance,otro.alcance,distancia):
					tiempo *= 0.8
				if habilidades.activa("Guardia perfecta") or habilidades.activa("Sin escapatoria") or habilidades.activa("Maestro del engaño"):
					tiempo *= 0.7
				maquina.cambiar(Estado.PREPARAR,tiempo)
			else:
				paso = ia.aproximacion(frente,sentido,reloj)*rapidez*dt
	if maquina.estado==Estado.PREPARAR and ia.clase=="Thraex":
		frente = delta_pos.normalized()
		arma.rotation = frente.angle()
		var giro: float = 1.05 if otro.maquina.estado==Estado.GUARDIA else 0.5
		var entrada: float = clampf((distancia/alcance-0.65)*1.6,0,0.75)
		paso = (frente.orthogonal()*sentido*giro+frente*entrada)*rapidez*dt
	if maquina.estado == Estado.ESQUIVAR:
		paso = escape*rapidez*2.3*dt
	elif maquina.estado == Estado.RECUPERAR:
		stamina.recuperar(recarga)
		paso = ia.recuperar(frente,sentido,distancia/alcance)*rapidez*dt
		if margen_punta>0 and habilidades.distancia<0.78:
			paso = -frente*rapidez*dt

func sinergia_guardia() -> bool:
	if ia.clase=="Murmillo" and habilidades.escudo:
		return habilidades.tiene("Represalia") and habilidades.disponible("Represalia")
	if ia.clase=="Hoplomachus" and tipo_arma=="lanza":
		return habilidades.tiene("Guardia perfecta") and habilidades.disponible("Guardia perfecta")
	return false

func permite_guardia() -> bool:
	if manos.espera>0 or estados.tiene("ruptura") or estados.tiene("aturdimiento"): return false
	return lesiones.bloqueo>=1 or randf()<lesiones.bloqueo

func bloquea(origen: Vector2) -> bool:
	if manos.espera>0 or lesiones.bloqueo==0 or estados.tiene("ruptura") or estados.tiene("aturdimiento"): return false
	return maquina.estado == Estado.GUARDIA and frente.dot(position.direction_to(origen)) > 0

func mover(limites: Rect2) -> void:
	paso *= minf(estados.movilidad(),lesiones.movilidad)
	var antes: Vector2 = position
	Movimiento.mover(self,paso,limites)
	ia.perseguir((position-antes).dot(frente))

