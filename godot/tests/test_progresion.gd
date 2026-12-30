extends SceneTree

const M = preload("res://scripts/core/models.gd")
const D = preload("res://scripts/core/duelo.gd")

func _initialize() -> void:
	quit(1)
	var g: M.Gladiador = M.Gladiador.new({"nombre":"Ferox","tipo":"Murmillo"})
	var ultimo: int = 0
	var ratio: float = 1.0
	for n: int in range(1,1001):
		assert(g.nivel==n)
		var coste: int = g.xp_para_siguiente_nivel()
		var premio: int = D.recompensa(n,1.1)
		assert(coste>ultimo and premio<=151)
		if n>=4: assert(float(premio)/coste<ratio)
		ratio = float(premio)/coste
		ultimo = coste
		if n<1000: assert(g.ganar_xp(coste))
	assert(g.puntos_talento==999 and g.xp==0)
	assert(g.hp==404 and g.attack==79 and g.agilidad<30 and g.fuerza<60)
	assert(not g.ganar_xp(9223372036854775807))
	var extremo: M.Gladiador = M.Gladiador.new({})
	assert(extremo.ganar_xp(9223372036854775807))
	assert(extremo.nivel==1000 and extremo.hp==g.hp and extremo.xp==0)
	var anual: M.Gladiador = M.Gladiador.new({})
	for dia: int in 365:
		anual.ganar_xp(D.recompensa(anual.nivel,1.1))
		if dia in [99,110,364]:
			print("Veterano ",dia+1," victorias máximas · nivel ",anual.nivel," HP ",anual.hp)
	assert(anual.nivel>=20 and anual.nivel<60)
	for n: int in [3,4,10,20,60,220]:
		var antiguo: Dictionary = {"nombre":"Ferox","tipo":"Murmillo","nivel":n,"xp":int(50*pow(1.1,n)),
			"hp":100,"hp_actual":100,"attack":20,"defense":5.0,"agilidad":10.0,"fuerza":25.0,
			"puntos_talento":n-2,"aprendidas":["test"],"arbol_talentos":{"fuerza":1}}
		for paso: int in n-1:
			antiguo.hp = int(antiguo.hp*1.095)
			antiguo.attack = int(antiguo.attack*1.085)
			antiguo.defense *= 1.075
			antiguo.agilidad *= 1.065
			antiguo.fuerza *= 1.07
		antiguo.hp_actual = int(antiguo.hp*0.5)
		var v: M.Gladiador = M.Gladiador.new(antiguo)
		assert(v.nivel==n and v.puntos_talento==n-2 and v.arbol_talentos.fuerza==1)
		assert(v.aprendidas==["test"] and v.hp<=404 and v.attack<=79)
		assert(absf(float(v.hp_actual)/v.hp-0.5)<0.01)
		assert(absf(float(v.xp)/v.xp_para_siguiente_nivel()-0.5)<0.01)
		var copia: M.Gladiador = M.Gladiador.new(JSON.parse_string(JSON.stringify(v.serializar())))
		assert(copia.hp==v.hp and copia.xp==v.xp and copia.attack==v.attack)
		assert(copia.serializar().antes_3g.hp==antiguo.hp)
		antiguo.hp_actual = 0
		antiguo.estado = "muerto"
		assert(M.Gladiador.new(antiguo).hp_actual==0)
	print("OK progresión 3G · 1000 niveles, 365 victorias, migración y recarga")
	quit(0)
