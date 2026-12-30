extends RefCounted

const M = preload("res://scripts/core/models.gd")
const Dominio = preload("res://scripts/core/dominio.gd")
var dominio: Dominio
const Fisico = preload("res://scripts/core/dano_fisico.gd")
const Anatomia = preload("res://scripts/core/anatomia.gd")
const Trauma = preload("res://scripts/core/trauma.gd")
var anatomia: Anatomia = Anatomia.new()
var traumas: Array[Trauma] = [Trauma.new(),Trauma.new()]
var reloj: float = 0.0
const Lesiones = preload("res://scripts/core/lesiones.gd")
const Manos = preload("res://scripts/combat/manos_combate.gd")
var lesiones: Array[Lesiones] = [Lesiones.new(),Lesiones.new()]
var manos: Array[Manos] = [Manos.new(),Manos.new()]
var proporcion_puno: float = 1
var critico_arma: float = 0
var defensa_escudo: float = 0
var defensa_local: Dictionary = {}
var factores: Array[float] = [1.0,1.0]
var factor_izquierda: float = 1.0
const Estados = preload("res://scripts/core/estados.gd")
var estados: Array[Estados] = [Estados.new(),Estados.new()]
var causa_final: String = ""
var vencedor: int = -1
# Tipo, vida, ataque, defensa, agilidad, crítico, esquiva (enemies.py).
const TIPOS: Array = [
	["Murmillo",120,15,20,10,7.5,0.5],
	["Retiarius",60,22,3,22,11.5,9.9],
	["Secutor",90,18,10,15,7.5,2.9],
	["Thraex",85,25,5,14,8.5,1.8],
	["Hoplomachus",110,16,22,12,6.5,1.2]
]
var actores: Array
var vida: Array[float]
const Calculo = preload("res://scripts/combat/damage_calculator.gd")
var tipos: Array[String]
var talentos: Dictionary
var peso_arma: float
var carga: int = 1
var peso_izquierda: float = 0
var proporcion_izquierda: float = 1
var diferencia_critico: float = 0
var peso_protecciones: float = 0
var superviviente: Array[bool] = [false,false]
var salvado: int = -1
var resistencia_maxima: float
var proteccion: float
var bloqueo: float
var herido: bool
var arma: String
var atuendo: Dictionary
var equipadas: Array
var bono: Dictionary
var sin_talentos: Array
var turno: int
var dificultad: int
var indice: int
var etapa: int=10
var modo: int=-1
const PREMIOS: Array[int]=[110,105,95]
const RESIDUAL: Array[float]=[0.20,0.46,0.75]

func oro_base() -> int:
	return PREMIOS[modo] if modo>=0 else 100

var ceremonial: bool=false
var liquidado: bool = false
var inspirado: bool
var con_pociones: bool
const Carrera = preload("res://scripts/core/carrera.gd")
var parte: Carrera = Carrera.new()
var critico_o_bloqueo: bool = false

func _init(g: M.Gladiador, elegido: int, rango: int, tipo_rival: int = -1, campaña: int=-1, dia: int=1) -> void:
	modo=clampi(campaña,-1,2)
	if modo>=0: etapa=clampi((dia-1)/10,0,10)
	indice = elegido
	traumas[0].puntos = g.salud.puntos.duplicate()
	lesiones[0].actualizar(traumas[0])
	dominio = Dominio.new(g.dominio)
	carga = g.grado_carga()
	inspirado = g.moral >= 80
	con_pociones = not g.pociones.is_empty()
	dificultad = rango
	var rival: Array = TIPOS[tipo_rival].duplicate() if tipo_rival >= 0 else TIPOS.pick_random().duplicate()
	tipos = [g.tipo,rival[0]]
	talentos = g.arbol_talentos.duplicate()
	arma = g.weapon.arquetipo if g.weapon else ""
	parte.herido = g.hp_actual<g.hp or g.estado in ["herido","critico"]
	atuendo = preload("res://scripts/core/equipamiento.gd").apariencia(g)
	for zona: String in M.Gladiador.EXTREMIDADES:
		var local: M.Armor = g.get(zona)
		if local: defensa_local[zona] = local.defense
	var resistencia: Vector3 = Vector3(Fisico.RIVALES[rival[0]])
	factores[0] = Fisico.factor(Fisico.perfil(atuendo.weapon,g.tipo,arma),resistencia)
	factores[1] = Fisico.factor(Fisico.perfil("",rival[0]),Fisico.resistencia(atuendo))
	if g.izquierda:
		factor_izquierda = Fisico.factor(Fisico.perfil(atuendo.id_izquierda,g.tipo,g.izquierda.arquetipo),resistencia)
	peso_arma = maxf(0,g.weapon.peso) if g.weapon else 0.0
	if g.weapon:
		proporcion_puno = (g.ataque_total()-g.weapon.attack)/maxf(1,g.ataque_total())
		critico_arma = g.weapon.critico_bonus
	if g.escudo: defensa_escudo = g.escudo.defense
	if g.izquierda and g.weapon:
		peso_izquierda = g.izquierda.peso
		proporcion_izquierda = (g.ataque_total()-g.weapon.attack+g.izquierda.attack)/maxf(1,g.ataque_total())
		diferencia_critico = g.izquierda.critico_bonus-g.weapon.critico_bonus
	for pieza: M.Armor in g.piezas():
		if pieza: peso_protecciones += pieza.peso
	resistencia_maxima = g.resistencia()
	var catalogo: Dictionary = preload("res://scripts/core/equipamiento.gd").DATOS
	proteccion = catalogo.get(atuendo.id_casco,{}).get("tier",0) * 0.05
	var escudo: Dictionary = catalogo.get(atuendo.id_escudo,{})
	bloqueo = escudo.get("bloqueo",escudo.get("tier",0)*3)*0.01
	herido = g.estado in ["herido","critico"]
	equipadas = g.equipadas()
	bono = Calculo.bonus(talentos)
	var nivel: int = rango + 1
	if randf() < (0.4 + nivel*0.1)*minf(1,etapa/3.0):
		rival[2] += 5 + nivel*2
	if randf() < (0.3 + nivel*0.1)*minf(1,etapa/3.0):
		rival[3] += 3 + nivel*2
	var agilidad: float = g.velocidad_total() * (0.90 if g.fatiga >= 80 else 1.0)
	var critico: float = g.critico * (1.05 if g.moral >= 80 else 0.90 if g.moral < 40 else 1.0)
	actores = [[g.nombre,g.hp+g.extra_hp(),g.ataque_arena(),g.defensa_total(),agilidad,critico,g.esquiva],rival]
	vida = [float(g.hp_actual+g.extra_hp()),float(rival[1])]
	estados[0].conmocion=maxi(0,g.proteccion_medica)
	estados[0].hierbas=maxi(0,-g.proteccion_medica)
	if g.bono_medico!=0:
		var atributo: int = 2 if g.bono_medico>0 else 3
		actores[0][atributo] *= 1.0+absi(g.bono_medico)/100.0
	sin_talentos = actores[0].duplicate()
	var pasivos: Dictionary = Calculo.bonus(talentos,4)
	var claves: Array = ["","HP_MAX","ATK","DEFENSA","SPD","CRITICO","ESQUIVA"]
	for i: int in range(1,7):
		actores[0][i] *= 1.0+pasivos.get(claves[i],0.0)
	vida[0] *= 1.0+bono.get("HP_MAX",0.0)
	turno = 0 if actores[0][4] >= rival[4] else 1

func ficha(lado: int) -> Variant:
	return self if lado==0 else null

func terminado() -> bool:
	return causa_final=="incapacidad" or vida.min() <= 0

func victoria_jugador() -> bool:
	return vencedor==0 if causa_final=="incapacidad" else vida[0]>0

func impactar(indice_atacante: int, critico_extra: float = 0.0, presion: bool = false, ajustes: Dictionary = {}) -> String:
	if terminado(): return ""
	var objetivo: int = 1-indice_atacante
	var origen: Variant = ficha(indice_atacante)
	var destino: Variant = ficha(objetivo)
	var mano: Manos = manos[indice_atacante]
	var lesion: Lesiones = lesiones[indice_atacante]
	var secundaria: bool = ajustes.get("izquierda",false)
	if mano.espera>0 or (secundaria and mano.sin_apoyo): return ""
	var izquierda: bool = secundaria or mano.secundaria
	var familia: String = origen.atuendo.izquierda if izquierda and origen else origen.arma if origen else ""
	if mano.puno: familia="desarmado"
	if familia.is_empty(): familia = Fisico.BASICAS.get(tipos[indice_atacante],"espada_corta")
	var zona: String = anatomia.elegir(familia,ajustes.get("direccion",""))
	var defensor: Array = actores[objetivo].duplicate()
	if destino: defensor[3] += destino.defensa_local.get(zona,0.0)
	var atacante: Array = actores[indice_atacante].duplicate()
	if critico_extra>0 or ajustes.has("ataque"):
		atacante[5] += critico_extra
		atacante[2] *= ajustes.get("ataque",1.0)
	if origen and mano.secundaria:
		atacante[2] *= origen.proporcion_izquierda
		atacante[5] += origen.diferencia_critico
	elif origen and mano.puno:
		atacante[2] *= origen.proporcion_puno
		atacante[5] -= origen.critico_arma
	atacante[5] = maxf(0,atacante[5]*lesion.critico)
	defensor[6] *= lesiones[objetivo].esquiva if manos[objetivo].espera<=0 else 0.0
	if destino and manos[objetivo].sin_apoyo:
		defensor[3] = maxf(0,defensor[3]-destino.defensa_escudo)
	if presion or estados[objetivo].tiene("vulnerabilidad") or estados[objetivo].tiene("marca") or ajustes.has("defensa"):
		defensor[3] *= ajustes.get("defensa",1.0)
		if estados[objetivo].tiene("marca"): defensor[6] *= 0.75
		if presion: defensor[6] *= 0.8
		if estados[objetivo].tiene("vulnerabilidad"): defensor[3] *= 0.8
	var golpe: Dictionary = Calculo.resolver(atacante,defensor,destino.proteccion if destino else 0.0)
	golpe.zona = zona
	medir(indice_atacante,golpe)
	var id: String = origen.atuendo.get("id_izquierda" if izquierda else "weapon","") if origen else ""
	if mano.puno: id=""
	if golpe.dano>0:
		var factor: float = factores[indice_atacante]
		if izquierda and origen: factor = origen.factor_izquierda
		var solto_escudo: bool = destino!=null and manos[objetivo].sin_apoyo and destino.atuendo.escudo
		if mano.puno or solto_escudo:
			var prendas: Dictionary = destino.atuendo.duplicate() if destino else {}
			if solto_escudo: prendas.id_escudo = ""
			var resistencia: Vector3 = Fisico.resistencia(prendas) if destino else Vector3(Fisico.RIVALES[tipos[objetivo]])
			factor = Fisico.factor(Fisico.perfil(id,tipos[indice_atacante],familia),resistencia)
		if origen:
			if secundaria: factor *= 0.55
			elif origen.atuendo.get("versatil",false) and not mano.sin_apoyo: factor *= 1.05
		factor *= mano.eficacia*maxf(0.75,lesion.dano(izquierda or mano.izquierda))
		factor *= ajustes.get("fraccion",1.0)
		if factor!=1:
			golpe.dano *= factor
			golpe.texto = ("¡Crítico! " if golpe.critico else "")+"−%.2f" % golpe.dano
	if golpe.dano>0 and ajustes.get("danza",false):
		var parte: float = golpe.dano*0.45
		golpe.dano = parte*3
		golpe.texto = ("¡Crítico! " if golpe.critico else "")+"3 × −%.1f" % parte
	elif golpe.critico and ajustes.get("carniceria",false):
		golpe.dano *= 1.25
		golpe.texto = "¡Crítico! −%.1f" % golpe.dano
	if indice_atacante == 0 and golpe.critico: critico_o_bloqueo = true
	var previa: float = vida[objetivo]
	recibir(objetivo,golpe.dano,"critico" if golpe.critico else "golpe")
	if vida[objetivo]<previa:
		if indice_atacante==0:
			parte.criticos += int(golpe.critico)
			parte.remate_izquierdo = vida[objetivo]<=0 and (izquierda or mano.izquierda)
		var perfil: Vector3i = Fisico.perfil(id,tipos[indice_atacante],familia)
		if indice_atacante==0 and vida[objetivo]<=0: parte.cortante=perfil.max_axis_index()==0
		var categoria: String = Trauma.categoria(zona,destino.atuendo) if destino else ""
		var t: Trauma = traumas[objetivo]
		var antes: int = Lesiones.grado(t.puntos[zona])
		t.aplicar(zona,previa-vida[objetivo],defensor[1],perfil,categoria,reloj)
		if Lesiones.grado(t.puntos[zona])>antes and t.puntos[zona]>=40:
			var modelo: Variant = Fisico.A.modelo(id)
			t.causas[zona]={"reliquia":id in ["101","102","103","104","105"],"arma":modelo.modelo if modelo else familia.capitalize(),
				"tipo":Fisico.NOMBRES[perfil.max_axis_index()]}
	return golpe.texto

func medir(_lado: int,_golpe: Dictionary) -> void:
	pass

func recibir(objetivo: int, cantidad: float, causa: String) -> void:
	if terminado() or cantidad<=0: return
	if objetivo==0 and modo>=0: cantidad*=0.95+modo*0.05
	var resiste: bool = superviviente[objetivo] and cantidad>=vida[objetivo] and vida[objetivo]>=actores[objetivo][1]*0.2
	var efectivo: float = vida[objetivo]-1 if resiste else minf(vida[objetivo],cantidad)
	if objetivo==0: parte.recibido+=efectivo
	else: parte.causado+=efectivo
	if resiste:
		superviviente[objetivo] = false
		salvado = objetivo
		vida[objetivo] = 1
		return
	vida[objetivo] = maxf(0,vida[objetivo]-cantidad)
	if vida[objetivo]<=0:
		vencedor = 1-objetivo
		causa_final = causa
		for efectos: Estados in estados: efectos.limpiar()


static func recompensa(nivel: int, variacion: float) -> int:
	return int((57 + 9*(clampi(nivel,1,10)-1))*variacion)

func riesgo() -> float:
	return maxf(0.05 if herido else 0.0, [0.0,0.0,0.05,0.10][dificultad])

func aplicar_salud(g: M.Gladiador, dado: float) -> void:
	var inicial: int=g.hp_actual
	if vida[0] <= 0:
		g.hp_actual = 0 if dado < riesgo() else 1
		g.estado = "muerto" if not g.hp_actual else "critico" if riesgo() > 0 else "herido"
		if modo<0 or g.hp_actual==0: return
	# Quitar los multiplicadores temporales y absorber primero el daño con el HP extra.
	var base: float = vida[0] * sin_talentos[1] / actores[0][1]
	g.hp_actual = clampi(ceili(base - 0.000001),1,inicial)
	if modo>=0:
		g.hp_actual=maxi(1,inicial-roundi((inicial-g.hp_actual)*randf_range(RESIDUAL[modo],RESIDUAL[modo]+0.20)))
	g.estado = "critico" if dificultad >= 2 and g.hp_actual < g.hp*0.25 else "herido" if g.hp_actual < g.hp*0.75 else "sano"
