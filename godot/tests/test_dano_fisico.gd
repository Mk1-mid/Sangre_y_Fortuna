extends SceneTree

const F = preload("res://scripts/core/dano_fisico.gd")
const E = preload("res://scripts/core/equipamiento.gd")
const M = preload("res://scripts/core/models.gd")
const D = preload("res://scripts/core/duelo.gd")

func _initialize() -> void:
	create_timer(5).timeout.connect(quit.bind(1))
	probar.call_deferred()

func probar() -> void:
	for id: String in F.A.MODELOS:
		if E.ranura(id)!="weapon":
			assert(F.PIEZAS.has(id))
			continue
		for mezcla: Vector3i in [F.A.modelo(id).perfil(),F.A.modelo(id).familia.dano]:
			assert(mini(mezcla.x,mini(mezcla.y,mezcla.z))>=0 and mezcla.x+mezcla.y+mezcla.z==100)
	assert(F.etiqueta("13")=="Cortante 70 % · Contundente 30 %")
	assert(F.perfil("3","")!=F.perfil("6",""))
	assert(F.MAZA.dano==F.A.DESARMADO.dano and F.MAZA.dano==Vector3i(0,0,100))
	for i: int in 3:
		var defensa: Vector3 = Vector3([F.LIGERA,F.MEDIA,F.RIGIDA][i])
		var puro: Vector3i = Vector3i.ZERO
		puro[i] = 100
		assert(is_equal_approx(F.factor(puro,defensa),1.08))
		assert(F.factor(puro,Vector3.ONE*100)==0.92 and F.factor(puro,-Vector3.ONE*100)==1.08)
	var g: M.Gladiador = M.Gladiador.new({"tipo":"Murmillo"})
	var datos: Dictionary = {"inventario":{"13":2,"1":1,"18":1,"22":1,"19":1}}
	E.aplicar(datos,g,"13")
	E.aplicar(datos,g,"13",false,true)
	var d: D = D.new(g,0,0,0)
	assert(is_equal_approx(d.factores[0],0.968) and d.factor_izquierda==d.factores[0])
	for izq: bool in [false,true]:
		d.actores[0][2] = 20
		d.actores[0][5] = 0
		d.actores[1][6] = 0
		var hp: float = d.vida[1]
		seed(17)
		var base: Dictionary = D.Calculo.resolver(d.actores[0],d.actores[1])
		seed(17)
		d.impactar(0,0,false,{"izquierda":izq})
		assert(is_equal_approx(hp-d.vida[1],base.dano*0.968*(0.55 if izq else 1.0)))
	E.aplicar(datos,g,"1",false,true)
	var mixto: D = D.new(g,0,0,0)
	assert(is_equal_approx(mixto.factor_izquierda,0.965) and mixto.factores[0]==d.factores[0])
	for id: String in ["18","22","19"]: E.aplicar(datos,g,id)
	var protegido: D = D.new(g,0,0,0)
	assert(protegido.factores[1]<d.factores[1])
	print("OK perfiles físicos, topes, armaduras, doble hacha y mezcla por mano")
	quit()
