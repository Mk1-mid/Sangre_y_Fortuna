extends SceneTree

const A = preload("res://scripts/core/armamento.gd")
const E = preload("res://scripts/core/equipamiento.gd")
const M = preload("res://scripts/core/models.gd")

func _initialize() -> void:
	create_timer(5).timeout.connect(quit.bind(1))
	probar.call_deferred()

func probar() -> void:
	assert(E.RANURAS.size()==8 and A.MODELOS.size()==100)
	for item: Array in E.C.ITEMS:
		var id: String = item[0]
		var datos: Dictionary = E.DATOS[id]
		if datos.has("tipo"):
			assert(A.modelo(id)==null)
			continue
		var pieza: A.Modelo = A.modelo(id)
		assert(pieza.modelo==item[1] and pieza.durabilidad_max==0)
		assert(pieza.ranura==datos.get("slot","weapon"))
		assert(pieza.familia.clave==datos.get("arquetipo",{"brazo":"brazal","pierna":"greba"}.get(pieza.ranura,pieza.ranura)))
	assert(A.alcances()=={"daga":90,"espada_corta":126,"espada_larga":154,"lanza":194,"tridente":186,"martillo":118,"hacha":124,"hacha_grande":152,"maza":114,"sica":108,"falx":166})
	assert(A.mano("","",false)==A.DESARMADO and A.mano("13","",true)==A.DESARMADO)
	assert(A.mano("13","19",true).clave=="escudo")
	assert(A.mano("8","",true)==A.mano("8","",false))
	var g: M.Gladiador = M.Gladiador.new({"tipo":"Murmillo","armor":{"nombre":"Escudo Imperial","defense":10}})
	assert(g.escudo!=null and g.armor==null)
	var base: float = g.defensa_total()
	var n: int = 0
	for lado: String in M.Gladiador.EXTREMIDADES:
		assert(g.get(lado)==null)
		n+=1
		g.set(lado,M.Armor.new({"nombre":lado,"defense":n}))
	var copia: M.Gladiador = M.Gladiador.new(JSON.parse_string(JSON.stringify(g.serializar())))
	assert(copia.defensa_total()==base)
	for lado: String in M.Gladiador.EXTREMIDADES:
		assert(copia.get(lado).nombre==lado)
	print("OK 100 modelos, ocho ranuras, empuñaduras, alcance y guardado")
	quit()
