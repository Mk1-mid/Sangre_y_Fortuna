extends RefCounted

class Weapon:
	var modificacion: String = ""
	var _original: Dictionary = {}
	var nombre: String = ""
	var attack: float = 0.0
	var agilidad: float = 0.0
	var peso: float = 0.0
	var critico_bonus: float = 0.0
	var tier: int = 1
	var str_requirement: int = 10
	var nivel_mejora: int = 0
	var arquetipo: String = "desconocido"
	var rareza: String = "comun"
	var max_nivel_mejora: int = 3
	var es_historica: bool = false
	var efecto_especial: Variant = null
	var cronica: Dictionary = {}

	func _init(data: Dictionary = {}) -> void:
		_original = data.duplicate(true)
		nombre = _original.get("nombre", nombre)
		attack = _original.get("attack", attack)
		agilidad = _original.get("agilidad", agilidad)
		peso = _original.get("peso", peso)
		critico_bonus = _original.get("critico_bonus", critico_bonus)
		tier = _original.get("tier", tier)
		str_requirement = _original.get("str_requirement", str_requirement)
		nivel_mejora = _original.get("nivel_mejora", nivel_mejora)
		arquetipo = _original.get("arquetipo", arquetipo)
		rareza = _original.get("rareza", rareza)
		max_nivel_mejora = _original.get("max_nivel_mejora", max_nivel_mejora)
		es_historica = _original.get("es_historica", es_historica)
		efecto_especial = _original.get("efecto_especial", efecto_especial)
		cronica = _original.get("cronica",{})
		modificacion = _original.get("modificacion","")

	func serializar() -> Dictionary:
		var data: Dictionary = _original.duplicate(true)
		data["nombre"] = nombre
		data["attack"] = attack
		data["agilidad"] = agilidad
		data["peso"] = peso
		data["critico_bonus"] = critico_bonus
		data["tier"] = tier
		data["str_requirement"] = str_requirement
		data["nivel_mejora"] = nivel_mejora
		data["arquetipo"] = arquetipo
		data["rareza"] = rareza
		data["max_nivel_mejora"] = max_nivel_mejora
		data["es_historica"] = es_historica
		data["efecto_especial"] = efecto_especial
		if cronica: data["cronica"] = cronica
		if modificacion: data.modificacion = modificacion
		return data.duplicate(true)

class Armor:
	var modificacion: String = ""
	var _original: Dictionary = {}
	var nombre: String = ""
	var defense: float = 0.0
	var hp: int = 0
	var peso: float = 0.0

	func _init(data: Dictionary = {}) -> void:
		_original = data.duplicate(true)
		nombre = _original.get("nombre", nombre)
		defense = _original.get("defense", defense)
		modificacion = _original.get("modificacion","")
		hp = _original.get("hp", hp)
		peso = _original.get("peso", peso)

	func serializar() -> Dictionary:
		var data: Dictionary = _original.duplicate(true)
		data["nombre"] = nombre
		data["defense"] = defense
		if modificacion: data.modificacion = modificacion
		data["hp"] = hp
		data["peso"] = peso
		return data.duplicate(true)

class Gladiador:
	const Lesiones = preload("res://scripts/core/lesiones.gd")
	var salud: Lesiones.Salud

	func libre() -> bool:
		return estado!="muerto" and ocupacion=="disponible" and hp_actual>0

	func apto() -> bool:
		return libre() and not salud.baja()

	var dominio: Dictionary = {}
	signal equipado(id: String)
	var edad: int = 0
	var potencial: String = ""
	signal subio_niveles(cantidad: int)

	# Comparar contra el punto medio sin perder los bits bajos al multiplicar.
	static func redondear(valor: float, escala: int) -> float:
		var n: int = floori(valor * escala)
		var mitad: float = (n + 0.5) / escala
		if valor == mitad:
			var fraccion: float = valor - floorf(valor)
			var alto: float = floorf(fraccion * 65536.0) / 65536.0
			var resto: float = (fraccion - alto) * escala - (n + 0.5 - floorf(valor) * escala - alto * escala)
			if resto > 0 or (resto == 0 and n % 2 != 0): n += 1
		elif valor > mitad:
			n += 1
		return float(n) / escala

	var _original: Dictionary = {}
	var nombre: String = ""
	var tipo: String = ""
	var nivel: int = 1
	var xp: int = 0
	var hp: int = 100
	var hp_actual: int = 100
	var attack: int = 20
	var defense: float = 5.0
	var agilidad: float = 10.0
	var fuerza: float = 15.0
	var critico: float = 12.0
	var esquiva: float = 8.0
	var estado: String = "sano"
	var hambriento: bool = false
	var moral: int = 70
	var fatiga: int = 0
	var combatio_hoy: bool = false
	var condicion_inicial: String = ""
	var ocupacion: String = "disponible"
	var dias_ocupado: int = 0
	var razon_ocupacion: Variant = null
	var combates_ganados: int = 0
	var combates_perdidos: int = 0
	var uid: String = ""
	var carrera: Dictionary = {}
	var combates_totales: int = 0
	var dinero_generado: int = 0
	var puntos_talento: int = 0
	var arbol_talentos: Dictionary = {"fuerza": 0, "resistencia": 0, "agilidad": 0, "tecnica": 0}
	var habilidades: Variant = null
	var aprendidas: Array = []
	# Porcentaje para un solo duelo. Positivo para ATQ, negativo para DEF.
	var zona_medica: String = ""
	var proteccion_medica: int = 0
	var bono_medico: int = 0
	var balsamo: int = 0
	var reserva_integral: int = 0

	func beneficio_medico() -> String:
		var tecnica: String=tecnica_alta()
		if reserva_integral>0:
			tecnica+=(" · " if tecnica else "")+"Reserva integral −%d fatiga"%reserva_integral
		if proteccion_medica==0: return tecnica
		return tecnica+" · −%d%% %s"%[absi(proteccion_medica),"conmoción" if proteccion_medica>0 else "primer sangrado o veneno"]

	func tecnica_alta() -> String:
		if balsamo>0: return "−%d fatiga al esforzarse" % balsamo
		if bono_medico==0: return ""
		return "+%d%% %s en duelo" % [absi(bono_medico),"ATQ" if bono_medico>0 else "DEF"]
	var en_estudio: String = ""
	var weapon: Weapon
	var izquierda: Weapon
	var armor: Armor # Torso, conserva la clave original.
	var casco: Armor
	var escudo: Armor
	const EXTREMIDADES: Array[String] = ["brazo_der","brazo_izq","pierna_der","pierna_izq"]
	var brazo_der: Armor
	var brazo_izq: Armor
	var pierna_der: Armor
	var pierna_izq: Armor
	var pociones: Dictionary = {}
	var desactivadas: Array = []
	var prioridad: Array = []
	const Hab = preload("res://scripts/combat/habilidades.gd")

	func equipadas() -> Array:
		return Hab.seleccion(tipo,aprendidas,desactivadas,prioridad)

	func ranuras(grupo: String) -> Array[String]:
		var nombres: Array[String] = []
		for h: Array in equipadas():
			if Hab.grupo(tipo,h)==grupo: nombres.append(h[0])
		return nombres

	func normalizar_ranuras() -> void:
		var elegidas: Array = equipadas()
		for h: Array in Hab.repertorio(tipo):
			if h[0] in aprendidas and h[0] not in desactivadas and h not in elegidas:
				desactivadas.append(h[0])
		prioridad = ranuras("Técnica")

	func cambiar_habilidad(nombre: String) -> bool:
		if nombre not in aprendidas: return false
		normalizar_ranuras()
		for h: Array in Hab.repertorio(tipo):
			if h[0]!=nombre: continue
			var grupo: String = Hab.grupo(tipo,h)
			if nombre in desactivadas:
				if ranuras(grupo).size()>=Hab.CUPOS[grupo]: return false
				desactivadas.erase(nombre)
			else:
				desactivadas.append(nombre)
			normalizar_ranuras()
			return true
		return false

	func activas_ordenadas() -> Array[String]:
		var activas: Array[String] = []
		for h: Array in equipadas():
			if Hab.categoria(tipo,h)=="Activa": activas.append(h[0])
		return activas

	func subir_prioridad(nombre: String) -> bool:
		var orden: Array[String] = ranuras("Técnica")
		var activas: Array[String] = activas_ordenadas()
		var posicion: int = activas.find(nombre)
		if posicion<=0: return false
		var i: int = orden.find(nombre)
		var anterior: int = orden.find(activas[posicion-1])
		orden[i] = orden[anterior]
		orden[anterior] = nombre
		prioridad = orden
		return true

	func animo() -> String:
		return "Inspirado" if moral >= 80 else "Desmoralizado" if moral < 40 else "Normal"

	func cansancio() -> String:
		return "Agotado" if fatiga >= 80 else "Cansado" if fatiga >= 60 else "Fresco"

	func condicion() -> String:
		return animo()+" / "+cansancio()

	func ajustar_condicion(delta_moral: int, delta_fatiga: int) -> void:
		if condicion_inicial.is_empty(): condicion_inicial = condicion()
		moral = clampi(moral+delta_moral,0,100)
		if delta_fatiga>0 and balsamo>0:
			delta_fatiga = maxi(0,delta_fatiga-balsamo)
			balsamo = 0
		if delta_fatiga>0 and reserva_integral>0:
			var gasto: int=mini(delta_fatiga,reserva_integral)
			reserva_integral-=gasto
			delta_fatiga-=gasto
		fatiga = clampi(fatiga+delta_fatiga,0,100)

	func registrar_pelea(victoria: bool, oficial: bool) -> void:
		combatio_hoy = true
		ajustar_condicion(12 if victoria else -15,25 if oficial else 15)

	func cerrar_actividad() -> void:
		var cambio: int = -15 if hambriento else 4
		var esfuerzo: int = 0
		if razon_ocupacion in ["cantera","granja","aserradero","entrenamiento"]:
			esfuerzo = 15
		elif not combatio_hoy:
			if ocupacion == "medico" or razon_ocupacion in ["curacion","enfermedad"]:
				esfuerzo = -50
			elif ocupacion == "disponible":
				esfuerzo = -35
				cambio += 5
		ajustar_condicion(cambio,esfuerzo)
		combatio_hoy = false

	func resistencia() -> int:
		return 100 - (10 if hambriento else 0) - (20 if fatiga >= 80 else 10 if fatiga >= 60 else 0)

	func ataque_arena() -> float:
		return ataque_total() * (1.05 if moral >= 80 else 0.95 if moral < 40 else 1.0)

	func piezas() -> Array[Armor]:
		return [armor,casco,escudo,brazo_der,brazo_izq,pierna_der,pierna_izq]

	func ataque_total() -> float:
		return attack + (weapon.attack if weapon else 0) + pociones.get("attack",0)

	func defensa_total() -> float:
		var total: float = defense + pociones.get("defense",0)
		for pieza: Armor in [armor,casco,escudo]:
			if pieza: total += pieza.defense
		return total

	func extra_hp() -> int:
		var total: int = 0
		for pieza: Armor in piezas():
			if pieza: total += pieza.hp
		return total if hp_actual > 0 else 0

	func velocidad_total() -> float:
		return agilidad_efectiva + (weapon.agilidad if weapon else 0) + pociones.get("speed",0)
	var agilidad_efectiva: float

	const NIVEL_MAX: int = 1000
	const FIN_ATRIBUTOS: int = 60

	# Los guardados anteriores solo contienen el total, sin separar entreno y nivel.
	# Conservar los originales y reconstruir la base de Nv. 3 una sola vez.
	func migrar_progresion() -> void:
		if nivel<3 or _original.get("curva_xp",1)>=2: return
		_original["antes_3g"] = {"nivel":nivel,"xp":xp,"hp":hp,"hp_actual":hp_actual,
			"attack":attack,"defense":defense,"agilidad":agilidad,"fuerza":fuerza}
		var requisito: float = floor(100.0 * pow(1.1,mini(nivel,NIVEL_MAX)))
		# Redondear a favor del jugador sin disparar un ascenso en la carga.
		xp = clampi(ceili(float(xp)/requisito*xp_para_siguiente_nivel()),0,xp_para_siguiente_nivel()-1)
		if nivel==3: return
		var anterior: int = hp
		var pasos: int = mini(nivel,NIVEL_MAX)-3
		var aumentos: int = mini(nivel,FIN_ATRIBUTOS)-3
		for i: int in pasos:
			hp = ceili(hp/1.095)
			attack = ceili(attack/1.085)
		hp = mini(anterior,hp+5*aumentos)
		attack = mini(int(_original.get("attack",attack)),attack+aumentos)
		defense = reconvertir(defense,1.075,pasos,0.5*aumentos)
		agilidad = reconvertir(agilidad,1.065,pasos,0.25*aumentos)
		fuerza = reconvertir(fuerza,1.070,pasos,0.5*aumentos)
		if hp_actual>0 and anterior>0:
			hp_actual = maxi(1,roundi(hp_actual*float(hp)/anterior))

	func reconvertir(valor: float, factor: float, pasos: int, bono: float) -> float:
		return minf(valor,redondear(valor/pow(factor,pasos)+bono,100))

	func xp_para_siguiente_nivel() -> int:
		var n: int = clampi(nivel,1,NIVEL_MAX)
		return 110 if n==1 else 121 + 16*(n-2) + 2*(n-2)*(n-2)

	func ganar_xp(cantidad: int) -> bool:
		var anterior: int = nivel
		# Incluso una concesión extrema tiene trabajo y suma acotados.
		if nivel>=NIVEL_MAX or cantidad<=0: return false
		xp += mini(cantidad,1000000000)
		while nivel<NIVEL_MAX and xp >= xp_para_siguiente_nivel():
			xp -= xp_para_siguiente_nivel()
			nivel += 1
			if nivel<=3:
				hp = int(hp * 1.095)
				attack = int(attack * 1.085)
				defense = redondear(defense * 1.075, 100)
				agilidad = redondear(agilidad * 1.065, 100)
				fuerza = redondear(fuerza * 1.070, 100)
			elif nivel<=FIN_ATRIBUTOS:
				hp += 5
				attack += 1
				defense += 0.5
				agilidad += 0.25
				fuerza += 0.5
			puntos_talento += 1
			calcular_stats_finales()
		if nivel>=NIVEL_MAX: xp=0
		if nivel > anterior: subio_niveles.emit(nivel - anterior)
		return nivel != anterior

	func peso_total() -> float:
		var total: float = weapon.peso if weapon else 0.0
		if izquierda: total += izquierda.peso
		for pieza: Armor in piezas():
			if pieza: total += pieza.peso
		return total

	func grado_carga() -> int:
		var proporcion: float = peso_total()/maxf(1,fuerza)
		for i: int in 4:
			if proporcion<=[0.3,0.6,0.8,1.0][i]+0.000001: return i
		return 4

	func resumen_carga() -> String:
		var efectos: Array[String] = ["Ligera · +8 % movilidad y recuperación","Equilibrada","Pesada · −8 % movilidad y recuperación","Sobrecarga · −15 % movilidad · +15 % gasto","Exceso · Quita equipo para combatir"]
		return "Carga %.1f / %.1f   ·   %s" % [peso_total(),maxf(1,fuerza),efectos[grado_carga()]]

	func calcular_stats_finales() -> void:
		var peso: float = weapon.peso if weapon else 0.0
		for pieza: Armor in piezas():
			if pieza: peso += pieza.peso
		agilidad_efectiva = maxf(1, agilidad - peso / maxf(1, fuerza * 0.5))
		var bonus: float = weapon.critico_bonus if weapon else 0.0
		critico = maxf(1, redondear(fuerza * 0.3 + agilidad_efectiva * 0.4 - peso * 0.5 + bonus, 10))
		esquiva = maxf(0, redondear(agilidad_efectiva * 0.5 - peso * 0.6, 10))

	func _init(data: Dictionary = {}) -> void:
		_original = data.duplicate(true)
		nombre = _original.get("nombre", nombre)
		tipo = _original.get("tipo", tipo)
		edad = _original.get("edad",0)
		potencial = _original.get("potencial","")
		dominio = _original.get("dominio",{}).duplicate()
		salud = Lesiones.Salud.new(_original.get("salud",{}))
		nivel = _original.get("nivel", nivel)
		xp = _original.get("xp", xp)
		hp = _original.get("hp", hp)
		hp_actual = _original.get("hp_actual", hp_actual)
		attack = _original.get("attack", attack)
		defense = _original.get("defense", defense)
		agilidad = _original.get("agilidad", agilidad)
		fuerza = _original.get("fuerza", fuerza)
		# Las fichas directas de combate con atributos prefijados no son guardados.
		if data.has("xp"): migrar_progresion()
		critico = _original.get("critico", critico)
		esquiva = _original.get("esquiva", esquiva)
		estado = _original.get("estado", estado)
		hambriento = estado != "muerto" and _original.get("hambriento",false)
		moral = clampi(_original.get("moral",70),0,100)
		fatiga = clampi(_original.get("fatiga",0),0,100)
		combatio_hoy = _original.get("combatio_hoy",false)
		condicion_inicial = _original.get("condicion_inicial","")
		ocupacion = _original.get("ocupacion", ocupacion)
		dias_ocupado = _original.get("dias_ocupado", dias_ocupado)
		razon_ocupacion = _original.get("razon_ocupacion", razon_ocupacion)
		combates_ganados = _original.get("combates_ganados", combates_ganados)
		combates_perdidos = _original.get("combates_perdidos", combates_perdidos)
		uid = _original.get("id_gladiador","")
		salud.titular = uid
		carrera = _original.get("carrera",{}).duplicate(true)
		combates_totales = _original.get("combates_totales", combates_totales)
		dinero_generado = _original.get("dinero_generado", dinero_generado)
		puntos_talento = _original.get("puntos_talento", puntos_talento)
		arbol_talentos = _original.get("arbol_talentos", arbol_talentos)
		habilidades = _original.get("habilidades", habilidades)
		aprendidas = _original.get("aprendidas",[])
		zona_medica = _original.get("zona_medica","")
		proteccion_medica = clampi(_original.get("proteccion_medica",0),-40,25)
		bono_medico = _original.get("bono_medico",0)
		balsamo = _original.get("balsamo",0)
		reserva_integral=clampi(_original.get("reserva_integral",0),0,30)
		en_estudio = _original.get("en_estudio","")
		pociones = _original.get("pociones_preparadas",{})
		desactivadas = _original.get("habilidades_desactivadas",[])
		prioridad = _original.get("prioridad_habilidades",[])
		if data.get("weapon"):
			weapon = Weapon.new(data.weapon)
		if data.get("izquierda"): izquierda = Weapon.new(data.izquierda)
		if data.get("armor"):
			armor = Armor.new(data.armor)
		if data.get("casco"): casco = Armor.new(data.casco)
		if data.get("escudo"): escudo = Armor.new(data.escudo)
		for lado: String in EXTREMIDADES:
			if data.get(lado): set(lado,Armor.new(data[lado]))
		if armor and not data.has("casco") and not data.has("escudo"):
			if armor.nombre == "Escudo Imperial":
				escudo = armor
				armor = null
			elif armor.nombre in ["Armadura Espartana","Casco corintio"]:
				casco = armor
				armor = null
		if casco and casco.nombre=="Armadura Espartana":
			casco.nombre = "Casco corintio"
		if not data.has("nivel"):
			var bases: Dictionary = {"Murmillo": [25,10], "Retiarius": [12,22], "Secutor": [18,15], "Thraex": [20,14], "Hoplomachus": [16,12]}
			if bases.has(tipo):
				fuerza = bases[tipo][0]
				agilidad = bases[tipo][1]
		calcular_stats_finales()

	func serializar() -> Dictionary:
		var data: Dictionary = _original.duplicate(true)
		data["nombre"] = nombre
		data["tipo"] = tipo
		data["edad"] = edad
		data["potencial"] = potencial
		if dominio: data["dominio"] = dominio.duplicate()
		if salud.historial or salud.expediente.ingresos or salud.expediente.dias_baja or salud.expediente.narrativa or salud.maximo()>0 or data.has("salud"): data.salud = salud.serializar()
		data["curva_xp"] = 2
		data["nivel"] = nivel
		data["xp"] = xp
		data["hp"] = hp
		data["hp_actual"] = hp_actual
		data["attack"] = attack
		data["defense"] = defense
		data["agilidad"] = agilidad
		data["fuerza"] = fuerza
		data["critico"] = critico
		data["esquiva"] = esquiva
		data["estado"] = estado
		data["hambriento"] = hambriento
		data["moral"] = moral
		data["fatiga"] = fatiga
		data["combatio_hoy"] = combatio_hoy
		data["condicion_inicial"] = condicion_inicial
		data["ocupacion"] = ocupacion
		data["dias_ocupado"] = dias_ocupado
		data["razon_ocupacion"] = razon_ocupacion
		data["combates_ganados"] = combates_ganados
		data["combates_perdidos"] = combates_perdidos
		data["id_gladiador"] = uid
		data["carrera"] = carrera.duplicate(true)
		data["combates_totales"] = combates_totales
		data["dinero_generado"] = dinero_generado
		data["puntos_talento"] = puntos_talento
		data["arbol_talentos"] = arbol_talentos
		data["habilidades"] = habilidades
		data["aprendidas"] = aprendidas.duplicate()
		data["prioridad_habilidades"] = prioridad.duplicate()
		data["zona_medica"] = zona_medica
		data["proteccion_medica"] = proteccion_medica
		data["bono_medico"] = bono_medico
		data["balsamo"] = balsamo
		if reserva_integral or data.has("reserva_integral"): data["reserva_integral"]=reserva_integral
		data["en_estudio"] = en_estudio
		if not pociones.is_empty() or data.has("pociones_preparadas"):
			data.pociones_preparadas = pociones
		if not desactivadas.is_empty() or data.has("habilidades_desactivadas"):
			data.habilidades_desactivadas = desactivadas
		data.weapon = weapon.serializar() if weapon else null
		data.izquierda = izquierda.serializar() if izquierda else null
		data.armor = armor.serializar() if armor else null
		data.casco = casco.serializar() if casco else null
		data.escudo = escudo.serializar() if escudo else null
		for lado: String in EXTREMIDADES:
			var pieza: Armor = get(lado)
			data[lado] = pieza.serializar() if pieza else null
		return data.duplicate(true)

class Equipo:
	var _original: Dictionary = {}
	var dinero: int = 0
	var raciones: int = 20
	var oro_ganado_acumulado: int = 0
	var literas: int = 2
	var espacios_totales: int = 4
	var reclutamiento: Dictionary = {}
	var honra: int = 50
	var racha_victorias_limpias: int = 0
	var materiales: Dictionary = {}
	var habilitado_clandestino: bool = false
	var rumor_ofrecido: bool = false
	var fama: int = 0
	var prestamos_pendientes: Array = []
	var penitencia_fama_dias: int = 0
	var instalaciones: Variant = null
	var trabajadores_activos: Array = []
	const Identidad = preload("res://scripts/core/identidad.gd")
	var retirados: Array = []
	var siguiente_id: int = 1
	var gladiadores: Array[Gladiador] = []

	func lamentar_baja() -> void:
		for g: Gladiador in gladiadores:
			if g.estado != "muerto": g.ajustar_condicion(-10,0)

	func ingresar(monto: int, capital: int = 0) -> void:
		dinero += monto
		oro_ganado_acumulado += maxi(0,monto-capital)

	func modificar_honra(delta: int) -> int:
		honra = clampi(honra + delta, 0, 100)
		return honra

	func modificador_mercado() -> float:
		if honra >= 70:
			return 0.90
		return 1.15 if honra <= 19 else 1.0

	func _init(data: Dictionary = {}) -> void:
		_original = data.duplicate(true)
		dinero = _original.get("dinero", dinero)
		raciones = maxi(0,_original.get("raciones",20))
		oro_ganado_acumulado = _original.get("oro_ganado_acumulado",0)
		literas = _original.get("literas", literas)
		espacios_totales = _original.get("espacios_totales", espacios_totales)
		reclutamiento = _original.get("reclutamiento",{})
		honra = _original.get("honra", honra)
		racha_victorias_limpias = _original.get("racha_victorias_limpias", racha_victorias_limpias)
		materiales = _original.get("materiales", materiales)
		habilitado_clandestino = _original.get("habilitado_clandestino", habilitado_clandestino)
		rumor_ofrecido = _original.get("rumor_ofrecido", rumor_ofrecido)
		fama = _original.get("fama", fama)
		prestamos_pendientes = _original.get("prestamos_pendientes", prestamos_pendientes)
		penitencia_fama_dias = _original.get("penitencia_fama_dias", penitencia_fama_dias)
		instalaciones = _original.get("instalaciones", instalaciones)
		trabajadores_activos = _original.get("trabajadores_activos", trabajadores_activos)
		for registro: Dictionary in data.get("gladiadores", []):
			var g: Gladiador = Gladiador.new(registro)
			# Antes de existir el árbol, cada miembro de la plantilla tenía las cinco.
			if not registro.has("aprendidas"):
				g.aprendidas = preload("res://scripts/combat/habilidades.gd").originales(g.tipo)
			g.normalizar_ranuras()
			gladiadores.append(g)
		retirados = data.get("retirados",[]).duplicate(true)
		siguiente_id = data.get("siguiente_id",1)
		Identidad.asegurar(self)

	func serializar() -> Dictionary:
		var data: Dictionary = _original.duplicate(true)
		data["dinero"] = dinero
		data["raciones"] = raciones
		data["oro_ganado_acumulado"] = oro_ganado_acumulado
		data["literas"] = literas
		data["espacios_totales"] = espacios_totales
		data["reclutamiento"] = reclutamiento
		data["honra"] = honra
		data["racha_victorias_limpias"] = racha_victorias_limpias
		data["materiales"] = materiales
		data["habilitado_clandestino"] = habilitado_clandestino
		data["rumor_ofrecido"] = rumor_ofrecido
		data["fama"] = fama
		data["prestamos_pendientes"] = prestamos_pendientes
		data["penitencia_fama_dias"] = penitencia_fama_dias
		data["instalaciones"] = instalaciones
		data["trabajadores_activos"] = trabajadores_activos
		Identidad.asegurar(self)
		data.retirados = retirados.duplicate(true)
		data.siguiente_id = siguiente_id
		data.gladiadores = []
		for gladiador: Gladiador in gladiadores:
			data.gladiadores.append(gladiador.serializar())
		return data.duplicate(true)

