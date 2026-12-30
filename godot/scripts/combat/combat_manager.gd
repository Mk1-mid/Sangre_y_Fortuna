extends Node2D

const F = preload("res://scripts/combat/fighter.gd")
const Reliquias = preload("res://scripts/core/reliquias.gd")
var activadas: Array[Dictionary] = [{},{}]
const Plan = preload("res://scripts/combat/sinergias.gd")
signal cadena(indice: int, descripcion: String)
const Maestrias = preload("res://scripts/combat/maestrias.gd")
var maestras: Maestrias
const ESCENA = preload("res://scenes/arena/gladiador.tscn")
signal impacto(objetivo: int, texto: String)
signal periodico(objetivo: int, tipo: String, cantidad: float, fuente: String)
signal habilidad(indice: int, nombre: String)
var equipos: Array = [[],[]]
var luchadores: Array[F] = []
var duelo: Variant
var limites: Rect2
var bonos_golpe: Array[String] = []
var pulsos: Array[Dictionary] = []

func iniciar(partida: Variant, espacio: Rect2) -> void:
	activadas = [{},{}]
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
	if duelo.terminado() or dt<=0: return
	duelo.reloj += dt
	for f: F in luchadores:
		var otro: F = equipos[1-f.equipo][0]
		f.habilidades.avanzar(dt)
		vigilar(f,otro)
		if duelo.terminado(): return
		var termina: bool = f.maquina.estado == F.Estado.GOLPEAR and f.maquina.falta <= dt
		if termina and not f.ataque_impedido():
			if not f.arma.consumido and otro.esquivo_intento == f.intentos:
				registrar(f,otro,"Esquiva")
				impacto.emit(otro.equipo,"Esquiva")
			if not f.arma.consumido:
				otro.ia.oportunidad()
				reaccion(otro,"Castigo de apertura")
				fin_ataque(f)
				actualizar(f)
		var previos: int = f.intentos
		f.decidir(dt,otro,limites)
		if f.intentos>previos:
			var i: int = f.equipo
			var tecnica: String = Plan.elegir(f,otro,duelo.vida[i]/duelo.actores[i][1])
			if tecnica!="":
				preparar(f,otro,tecnica)
				habilidad.emit(i,tecnica)
				actualizar(f)
	for f: F in luchadores:
		f.mover(limites)
		f.estados.avanzar(dt,f.equipo,pulsos)
	if not pulsos.is_empty():
		resolver_pulsos()
		if duelo.terminado(): return
	# La iniciativa sólo desempata contactos en el mismo paso físico.
	for i: int in [duelo.turno,1-duelo.turno]:
		resolver(luchadores[i],luchadores[1-i])
		probar_izquierda(luchadores[i],luchadores[1-i])

func probar_izquierda(a: F,b: F) -> void:
	if not a.secundaria or duelo.terminado() or a.ataque_impedido() or a.recarga_izq>0: return
	if a.maquina.estado not in [F.Estado.RECUPERAR,F.Estado.BUSCAR]: return
	if a.ventana_izq<=0 and not b.estados.tiene("ruptura") and not b.estados.tiene("aturdimiento"): return
	if not a.secundaria.overlaps_area(b.blanco) or not a.stamina.gastar(a.coste_izquierda*a.lesiones.coste(true)): return
	a.ventana_izq = 0
	a.dominio.registrar(a.familia_izq,true)
	a.recarga_izq = 1.2 if a.modelo_izq=="46" else 1.4
	a.gesto_izq = 0.2
	contacto(a,b,true)

func resolver_pulsos() -> void:
	# La iniciativa del atacante desempata dos pulsos simultáneos.
	pulsos.sort_custom(func(a: Dictionary,b: Dictionary) -> bool:
		if a.t!=b.t: return a.t<b.t
		if a.objetivo!=b.objetivo: return a.objetivo!=duelo.turno
		return a.tipo<b.tipo)
	for pulso: Dictionary in pulsos:
		bonos_golpe.clear()
		var dano: float = pulso.dano
		if luchadores[pulso.objetivo].habilidades.tiene("Resistencia al desgaste"): dano *= 0.75
		duelo.recibir(pulso.objetivo,dano,pulso.tipo)
		actualizar(luchadores[pulso.objetivo])
		if duelo.terminado(): actualizar(luchadores[duelo.vencedor])
		periodico.emit(pulso.objetivo,pulso.tipo,dano,pulso.fuente)
		if duelo.terminado(): break
	pulsos.clear()

func resolver(a: F, b: F) -> void:
	if duelo.terminado() or a.equipo == b.equipo or a.maquina.estado != F.Estado.GOLPEAR:
		return
	if a.ataque_impedido(): return
	if not a.arma.contacto(b.blanco): return
	a.ventana_izq = a.apertura()
	contacto(a,b,false)

func contacto(a: F,b: F,izquierda: bool) -> void:
	if duelo.terminado() or a.manos.espera>0: return
	var previos: Dictionary = b.estados.aplicaciones.duplicate()
	var bloqueo: bool = b.bloquea(a.position)
	var previa: float = duelo.vida[b.equipo]
	var proporcion: float = a.position.distance_to(b.position)/a.alcance
	var texto: String = "Bloqueo"
	var ajustes: Dictionary = {}
	var modelo: String = a.modelo_izq if izquierda else a.modelo
	var disponible: bool = Reliquias.EFECTOS.has(modelo) and not activadas[a.equipo].has(modelo)
	var activar: bool = false
	var frontal: bool = b.frente.dot(b.position.direction_to(a.position))>=0.8
	if bloqueo:
		b.ventana_izq = b.apertura()
		b.ia.oportunidad()
		if b.equipo==0: duelo.parte.bloqueos+=1
		b.habilidades.contadores.BLOQUEOS += 1
		if reaccion(b,"Desvío de hoja") or (b.tipo_arma=="tridente" and reaccion(b,"Traba de tridente")):
			a.estados.aplicar("desarme")
		reaccion(b,"Guardia perfecta")
		var bastion: bool = b.ia.clase=="Murmillo"
		if bastion and frontal:
			b.stamina.reponer(4.0)
		if (not izquierda or randf()<0.6) and a.ia.presionar_guardia(bastion,frontal):
			b.estados.aplicar("ruptura","Presión del Thraex")
		var efecto: String = F.Rasgo.activar(modelo,izquierda,true,frontal)
		if disponible and modelo=="101":
			ajustes = {"reacciones":[],"fraccion":0.4}
			texto = duelo.impactar(a.equipo,0.0,false,ajustes)
			activar = true
		elif efecto=="gancho":
			ajustes = {"izquierda":izquierda,"ataque":duelo.ficha(a.equipo).proporcion_izquierda if izquierda else 1.0,"reacciones":[],"fraccion":F.Rasgo.gancho(modelo)}
			texto = duelo.impactar(a.equipo,duelo.ficha(a.equipo).diferencia_critico if izquierda else 0.0,false,ajustes)
			if texto!="Esquiva": cadena.emit(a.equipo,"Sica · Gancho")
		elif efecto=="ruptura" and b.estados.aplicar("ruptura","Falx"):
			cadena.emit(a.equipo,"Falx · Ruptura")
	else:
		if izquierda:
			ajustes = {"izquierda":true,"ataque":duelo.ficha(a.equipo).proporcion_izquierda,"reacciones":[]}
		else:
			ajustes = modificadores(a,b,proporcion)
		var extra: float = duelo.ficha(a.equipo).diferencia_critico if izquierda else a.ia.critico_extra(a.tipo_arma,proporcion)
		if modelo=="44" and a.position.distance_to(b.position)>=F.ALCANCES.tridente*0.75: extra += 5
		if modelo=="41" and b.estados.tiene("inmovilizacion"): ajustes.fraccion = 1.1
		if modelo=="45" and b.estados.tiene("sangrado"): ajustes.fraccion = 1.15
		if disponible:
			if modelo=="102" and duelo.vida[a.equipo]<=duelo.actores[a.equipo][1]*0.5:
				ajustes.fraccion = ajustes.get("fraccion",1.0)*1.2
				activar = true
			if modelo=="105" and duelo.actores[b.equipo][3]>=20:
				ajustes.defensa = ajustes.get("defensa",1.0)*0.75
				activar = true
		texto = duelo.impactar(a.equipo,extra,a.ia.presion>0,ajustes)
		if texto=="Esquiva": b.ia.oportunidad()
	var hirio: bool = duelo.vida[b.equipo]<previa
	var familia: String = a.familia_izq if izquierda else a.tipo_arma
	if hirio and a.dominio.impulso(familia):
		a.stamina.reponer(4)
		cadena.emit(a.equipo,"Maestro · "+familia.capitalize())
	var critico: bool = texto.begins_with("¡Crítico!")
	if disponible and hirio:
		if modelo=="103" and a.stamina.valor<a.stamina.maximo*0.5:
			a.stamina.reponer(18)
			activar = true
		if modelo=="104" and critico and not duelo.terminado():
			activar = b.estados.aplicar("vulnerabilidad",Reliquias.EFECTOS[modelo])
		if activar:
			activadas[a.equipo][modelo] = true
			if modelo in ["101","105"] and not duelo.terminado():
				b.estados.aplicar("ruptura",Reliquias.EFECTOS[modelo])
			habilidad.emit(a.equipo,Reliquias.EFECTOS[modelo])
	if hirio:
		var estado_arma: String = F.Rasgo.activar(modelo,izquierda,false,frontal)
		if estado_arma!="" and not duelo.terminado() and b.estados.aplicar(estado_arma,F.Rasgo.E.Arsenal.modelo(modelo).modelo):
			cadena.emit(a.equipo,estado_arma.capitalize())
		if ajustes.has("carniceria") and critico: ajustes.reacciones.append("Carnicería")
		for nombre: String in ajustes.reacciones:
			if a.habilidades.reaccion(nombre): habilidad.emit(a.equipo,nombre)
		if not izquierda: confirmar_cadena(a,b,ajustes.reacciones)
	if not duelo.terminado() and (bloqueo or hirio):
		if not izquierda: conectar(a,b,hirio,critico)
		elif hirio: pasivas_contacto(a,b,0.6)
	if hirio and not duelo.terminado():
		resolver_lesion(b,previos)
		if a.equipo==0 and duelo.causa_final=="incapacidad":
			duelo.parte.remate_izquierdo=izquierda or a.manos.izquierda
	if a.equipo==0 and b.estados.aplicaciones.get("aturdimiento",0)>previos.get("aturdimiento",0):
		var mezcla: Vector3i=preload("res://scripts/core/dano_fisico.gd").perfil(modelo,a.ia.clase,familia)
		if mezcla.max_axis_index()==2 and not a.manos.puno: duelo.parte.aturdidos+=1
	if b.equipo == 0 and bloqueo: duelo.critico_o_bloqueo = true
	# La última acción puede gastar el bono o disparar otro distinto.
	if izquierda: bonos_golpe = ["Mano izquierda"]
	else: bonos_golpe = ofensivas(a,critico)
	if hirio:
		for nombre: String in ajustes.reacciones:
			if nombre not in bonos_golpe: bonos_golpe.append(nombre)
	if not izquierda: fin_ataque(a)
	if bloqueo and not duelo.terminado() and reaccion(b,"Castigo del guardián"):
		duelo.recibir(a.equipo,duelo.actores[a.equipo][2]*0.15,"represalia")
		if duelo.terminado():
			bonos_golpe = ["Castigo del guardián"]
			impacto.emit(a.equipo,"Represalia")
			return
	if not izquierda and hirio and (a.engano or b.maquina.estado==F.Estado.GUARDIA):
		if reaccion(a,"Maestro del engaño"): cadena.emit(a.equipo,"Engaño · ataque acelerado")
	registrar(a,b,texto)
	impacto.emit(b.equipo,texto)

func resolver_lesion(f: F,previos: Dictionary) -> void:
	var i: int = f.equipo
	f.lesiones.resolver(duelo.traumas[i],f.estados,previos,duelo.anatomia.azar)
	var cambio: bool = f.manos.actualizar(f.lesiones,f.modelo,f.secundaria!=null,F.Dominio.nivel(f.dominio.inicial,F.Dominio.DUAL))
	if f.manos.incapaz:
		duelo.causa_final = "incapacidad"
		duelo.vencedor = 1-i
	elif cambio:
		f.cambiar_mano()
		cadena.emit(i,"Desarmado" if f.manos.puno else "Cambio de mano" if f.manos.izquierda else "Sin apoyo")

func ofensivas(f: F, critico: bool) -> Array[String]:
	var nombres: Array[String] = []
	if f.equipo == 0 and maestras.activas.get("fuerza",false):
		nombres.append(Maestrias.NOMBRES.fuerza)
	for h: Array in f.habilidades.lista:
		if f.habilidades.duraciones.get(h[0],0) <= 0: continue
		if h[1].get("FUERZA",0)>0 or (critico and h[1].get("CRITICO",0)>0):
			nombres.append(h[0])
	return nombres

func fin_ataque(f: F) -> void:
	f.habilidades.fin_ataque()
	f.estados.fortaleza = f.habilidades.activa("Fortaleza viviente")
	if f.equipo == 0:
		maestras.fin_ataque()

func registrar(a: F, b: F, texto: String) -> void:
	if texto == "Esquiva":
		reaccion(b,"Castigo de apertura")
		if reaccion(a,"Sin escapatoria"): desplazar(a,a.frente*38)
		if b.equipo == 0:
			duelo.parte.esquivas+=1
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
	f.vida_baja = duelo.vida[i]<=duelo.actores[i][1]*0.4
	if duelo.salvado==i:
		duelo.salvado = -1
		reaccion(f,"Superviviente")
	if i == 0:
		for nombre: String in maestras.actualizar(duelo,f.habilidades.base):
			habilidad.emit(i,nombre)
	for nombre: String in f.habilidades.evaluar(duelo.vida[i]/duelo.actores[i][1]):
		if nombre=="Maestro de distancia":
			f.stamina.reponer(12)
			desplazar(f,-f.frente*42)
		habilidad.emit(i,nombre)
	f.habilidades.aplicar(duelo.actores[i])
	f.rapidez = (165+duelo.actores[i][4]*4)*f.movilidad

func reaccion(f: F,nombre: String) -> bool:
	if duelo.terminado() or f.manos.espera>0 or not f.habilidades.reaccion(nombre): return false
	f.habilidades.aplicar(duelo.actores[f.equipo])
	habilidad.emit(f.equipo,nombre)
	return true

func desplazar(f: F,delta: Vector2) -> void:
	if f.estados.movilidad()>0:
		F.Movimiento.mover(f,delta*minf(f.estados.movilidad(),f.lesiones.movilidad),limites)

func vigilar(f: F,otro: F) -> void:
	if f.manos.espera>0: return
	if f.stamina.agotado and reaccion(f,"Segundo viento"):
		f.stamina.reponer(35)
		f.stamina.agotado = false
	if f.estados.tiene("inmovilizacion") and reaccion(f,"Romper cadenas"):
		f.estados.activos.inmovilizacion.resta *= 0.3
	var cerca: bool = f.position.distance_to(otro.position)<f.alcance*0.5
	if cerca and not f.invadio:
		if f.habilidades.activa("Zona de exclusión"):
			duelo.recibir(otro.equipo,4,"zona")
			actualizar(otro)
			if duelo.terminado():
				bonos_golpe = ["Zona de exclusión"]
				impacto.emit(otro.equipo,"−4")
				return
			otro.estados.aplicar("ralentizacion")
		if f.estados.movilidad()>0 and reaccion(f,"Salto atrás"):
			desplazar(f,otro.position.direction_to(f.position)*60)
			f.stamina.reponer(12)
	f.invadio = cerca

func preparar(f: F,otro: F,nombre: String) -> void:
	match nombre:
		"Fortaleza viviente":
			f.estados.fortaleza = true
			f.estados.activos.erase("ruptura")
		"Marcado": otro.estados.aplicar("marca",nombre)
		"Embestida": desplazar(f,f.frente*48)
		"Paso lateral": desplazar(f,f.frente.orthogonal()*f.sentido*45)
		"Amago":
			if otro.maquina.estado==F.Estado.BUSCAR and otro.permite_guardia() and otro.stamina.gastar(F.Energia.BLOQUEO):
				otro.reaccionado = f.intentos
				f.engano = true
				otro.maquina.cambiar(F.Estado.GUARDIA,0.12)

func modificadores(a: F,b: F,proporcion: float) -> Dictionary:
	var h: F.Habilidades = a.habilidades
	var ajustes: Dictionary = {"reacciones":[]}
	if h.activa("Estocada perforante"):
		ajustes.defensa = 0.75
		ajustes.direccion = "estocada"
	if h.activa("Barrido de lanza"): ajustes.direccion = "barrido"
	if h.activa("Danza del tridente"): ajustes.danza = true
	if b.tipo_arma=="tridente" and b.habilidades.tiene("Guardia de tridente") and proporcion*a.alcance>=b.alcance*0.75:
		ajustes.defensa = ajustes.get("defensa",1.0)*1.15
	if b.estados.tiene("sangrado"):
		if h.tiene("Segador de Neptuno") and h.disponible("Segador de Neptuno"):
			ajustes.ataque = 1.0+0.08*b.estados.activos.sangrado.nivel
			ajustes.reacciones.append("Segador de Neptuno")
		if h.tiene("Carnicería") and h.disponible("Carnicería"): ajustes.carniceria = true
	if b.frente.dot(b.position.direction_to(a.position))<0.8 and h.tiene("Puñalada traicionera") and h.disponible("Puñalada traicionera"):
		ajustes.ataque = ajustes.get("ataque",1.0)*1.2
		ajustes.reacciones.append("Puñalada traicionera")
		ajustes.direccion = "espalda"
	for tecnica: Array in h.lista:
		if not h.disponible(tecnica[0]): continue
		var ejecutar: bool = tecnica[0]=="Verdugo" and (b.estados.tiene("vulnerabilidad") or b.estados.tiene("ruptura"))
		var cazar: bool = tecnica[0]=="Cacería implacable" and a.persigue
		if ejecutar or cazar:
			ajustes.ataque = ajustes.get("ataque",1.0)*(1.0+tecnica[1].FUERZA)
			ajustes.reacciones.append(tecnica[0])
	return ajustes

func confirmar_cadena(a: F,b: F,reacciones: Array) -> void:
	var h: F.Habilidades = a.habilidades
	var descripcion: String = ""
	if "Carnicería" in reacciones: descripcion = "Sangrado + Carnicería"
	elif "Segador de Neptuno" in reacciones: descripcion = "Sangrado + Segador"
	elif "Verdugo" in reacciones: descripcion = "Apertura + Verdugo"
	elif "Puñalada traicionera" in reacciones: descripcion = "Flanco + Puñalada"
	elif "Cacería implacable" in reacciones: descripcion = "Persecución + Cacería"
	elif h.activa("Represalia") and h.activa("Golpe de escudo"): descripcion = "Represalia + Escudo"
	elif h.activa("Danza del tridente") and b.estados.tiene("inmovilizacion"): descripcion = "Red + Danza del tridente"
	elif h.activa("Estocada encadenada") and b.estados.tiene("inmovilizacion"): descripcion = "Red + Estocada encadenada"
	elif h.activa("Embestida") and b.estados.tiene("marca"): descripcion = "Marcado + Embestida"
	elif h.activa("Lanza de Marte") and b.estados.tiene("ralentizacion"): descripcion = "Lentitud + Lanza de Marte"
	elif a.contraataque and h.activa("Guardia perfecta"): descripcion = "Guardia + Contraataque"
	if descripcion!="": cadena.emit(a.equipo,descripcion)

func pasivas_contacto(a: F,b: F,factor: float) -> void:
	if a.habilidades.tiene("Filo Envenenado") and (factor>=1 or randf()<factor):
		b.estados.aplicar("veneno","Filo Envenenado")
	if a.habilidades.tiene("Puntas desgarradoras") and randf()<0.25*factor:
		b.estados.aplicar("sangrado","Puntas desgarradoras")

func conectar(a: F,b: F,hirio: bool,critico: bool) -> void:
	var h: F.Habilidades = a.habilidades
	var e: F.Estados = b.estados
	if h.activa("Ariete romano") or h.activa("Quebrantahuesos"): e.aplicar("ruptura")
	if h.activa("Quebrantahuesos"): e.aplicar("vulnerabilidad")
	if h.activa("Ariete romano") or (hirio and h.activa("Barrido de lanza")):
		if not b.habilidades.activa("Posición de falange"): desplazar(b,a.frente*50)
	if not hirio: return
	pasivas_contacto(a,b,1.0)
	if h.activa("Corte profundo"):
		for i: int in 2: e.aplicar("sangrado","Corte profundo")
	if h.activa("Toxina imperial"):
		for i: int in 2: e.aplicar("veneno","Toxina imperial")
		e.aplicar("vulnerabilidad")
	if h.activa("Golpe de escudo") or h.activa("Terremoto") or (h.activa("Golpe de maza") and randf()<0.4):
		e.aplicar("aturdimiento")
	if h.activa("Lanzamiento de red"):
		e.aplicar("inmovilizacion")
		if a.tipo_arma=="tridente": a.margen_punta = 0.78
	if h.activa("Barrido de lanza") and h.tiene("Lanza de Marte") and h.disponible("Lanza de Marte"): a.margen_punta = 0.78
	if h.activa("Red envenenada"): e.aplicar("veneno","Red envenenada")
	if h.activa("Terremoto") or h.activa("Red envenenada") or h.activa("Barrido de lanza"): e.aplicar("ralentizacion")
	if critico and a.contraataque and reaccion(a,"Empalamiento"):
		e.aplicar("sangrado","Empalamiento")
		e.aplicar("ralentizacion")

