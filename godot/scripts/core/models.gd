extends RefCounted

class Weapon:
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
		return data.duplicate(true)

class Armor:
	var _original: Dictionary = {}
	var nombre: String = ""
	var defense: float = 0.0
	var hp: int = 0
	var peso: float = 0.0

	func _init(data: Dictionary = {}) -> void:
		_original = data.duplicate(true)
		nombre = _original.get("nombre", nombre)
		defense = _original.get("defense", defense)
		hp = _original.get("hp", hp)
		peso = _original.get("peso", peso)

	func serializar() -> Dictionary:
		var data: Dictionary = _original.duplicate(true)
		data["nombre"] = nombre
		data["defense"] = defense
		data["hp"] = hp
		data["peso"] = peso
		return data.duplicate(true)

class Gladiador:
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
	var ocupacion: String = "disponible"
	var dias_ocupado: int = 0
	var razon_ocupacion: Variant = null
	var combates_ganados: int = 0
	var combates_perdidos: int = 0
	var combates_totales: int = 0
	var dinero_generado: int = 0
	var puntos_talento: int = 0
	var arbol_talentos: Dictionary = {"fuerza": 0, "resistencia": 0, "agilidad": 0, "tecnica": 0}
	var habilidades: Variant = null
	var weapon: Weapon
	var armor: Armor
	var pociones: Dictionary = {}
	var desactivadas: Array = []

	func ataque_total() -> float:
		return attack + (weapon.attack if weapon else 0) + pociones.get("attack",0)

	func defensa_total() -> float:
		return defense + (armor.defense if armor else 0) + pociones.get("defense",0)

	func extra_hp() -> int:
		return armor.hp if armor and hp_actual > 0 else 0

	func velocidad_total() -> float:
		return agilidad_efectiva + (weapon.agilidad if weapon else 0) + pociones.get("speed",0)
	var agilidad_efectiva: float

	func xp_para_siguiente_nivel() -> int:
		return int(100 * pow(1.1, nivel))

	func ganar_xp(cantidad: int) -> bool:
		var anterior: int = nivel
		xp += maxi(0, cantidad)
		while xp >= xp_para_siguiente_nivel():
			xp -= xp_para_siguiente_nivel()
			nivel += 1
			hp = int(hp * 1.095)
			attack = int(attack * 1.085)
			defense = snappedf(defense * 1.075, 0.01)
			agilidad = snappedf(agilidad * 1.065, 0.01)
			fuerza = snappedf(fuerza * 1.070, 0.01)
			puntos_talento += 1
			calcular_stats_finales()
		return nivel != anterior

	func calcular_stats_finales() -> void:
		var peso: float = (weapon.peso if weapon else 0.0) + (armor.peso if armor else 0.0)
		agilidad_efectiva = maxf(1, agilidad - peso / maxf(1, fuerza * 0.5))
		var bonus: float = weapon.critico_bonus if weapon else 0.0
		critico = maxf(1, snappedf(fuerza * 0.3 + agilidad_efectiva * 0.4 - peso * 0.5 + bonus, 0.1))
		esquiva = maxf(0, snappedf(agilidad_efectiva * 0.5 - peso * 0.6, 0.1))

	func _init(data: Dictionary = {}) -> void:
		_original = data.duplicate(true)
		nombre = _original.get("nombre", nombre)
		tipo = _original.get("tipo", tipo)
		nivel = _original.get("nivel", nivel)
		xp = _original.get("xp", xp)
		hp = _original.get("hp", hp)
		hp_actual = _original.get("hp_actual", hp_actual)
		attack = _original.get("attack", attack)
		defense = _original.get("defense", defense)
		agilidad = _original.get("agilidad", agilidad)
		fuerza = _original.get("fuerza", fuerza)
		critico = _original.get("critico", critico)
		esquiva = _original.get("esquiva", esquiva)
		estado = _original.get("estado", estado)
		ocupacion = _original.get("ocupacion", ocupacion)
		dias_ocupado = _original.get("dias_ocupado", dias_ocupado)
		razon_ocupacion = _original.get("razon_ocupacion", razon_ocupacion)
		combates_ganados = _original.get("combates_ganados", combates_ganados)
		combates_perdidos = _original.get("combates_perdidos", combates_perdidos)
		combates_totales = _original.get("combates_totales", combates_totales)
		dinero_generado = _original.get("dinero_generado", dinero_generado)
		puntos_talento = _original.get("puntos_talento", puntos_talento)
		arbol_talentos = _original.get("arbol_talentos", arbol_talentos)
		habilidades = _original.get("habilidades", habilidades)
		pociones = _original.get("pociones_preparadas",{})
		desactivadas = _original.get("habilidades_desactivadas",[])
		if data.get("weapon"):
			weapon = Weapon.new(data.weapon)
		if data.get("armor"):
			armor = Armor.new(data.armor)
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
		data["ocupacion"] = ocupacion
		data["dias_ocupado"] = dias_ocupado
		data["razon_ocupacion"] = razon_ocupacion
		data["combates_ganados"] = combates_ganados
		data["combates_perdidos"] = combates_perdidos
		data["combates_totales"] = combates_totales
		data["dinero_generado"] = dinero_generado
		data["puntos_talento"] = puntos_talento
		data["arbol_talentos"] = arbol_talentos
		data["habilidades"] = habilidades
		if not pociones.is_empty() or data.has("pociones_preparadas"):
			data.pociones_preparadas = pociones
		if not desactivadas.is_empty() or data.has("habilidades_desactivadas"):
			data.habilidades_desactivadas = desactivadas
		data.weapon = weapon.serializar() if weapon else null
		data.armor = armor.serializar() if armor else null
		return data.duplicate(true)

class Equipo:
	var _original: Dictionary = {}
	var dinero: int = 0
	var literas: int = 2
	var espacios_totales: int = 4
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
	var gladiadores: Array[Gladiador] = []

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
		literas = _original.get("literas", literas)
		espacios_totales = _original.get("espacios_totales", espacios_totales)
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
			gladiadores.append(Gladiador.new(registro))

	func serializar() -> Dictionary:
		var data: Dictionary = _original.duplicate(true)
		data["dinero"] = dinero
		data["literas"] = literas
		data["espacios_totales"] = espacios_totales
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
		data.gladiadores = []
		for gladiador: Gladiador in gladiadores:
			data.gladiadores.append(gladiador.serializar())
		return data.duplicate(true)

