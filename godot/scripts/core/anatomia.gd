extends RefCounted

const ZONAS: Array[String] = ["cabeza","torso","brazo_der","brazo_izq","pierna_der","pierna_izq"]
const PERFILES: Dictionary = {
	"espada_corta":[10,40,15,15,10,10],
	"espada_larga":[12,36,17,17,9,9],
	"daga":[8,52,14,14,6,6],
	"hacha":[16,32,18,18,8,8],
	"hacha_grande":[20,40,12,12,8,8],
	"martillo":[22,42,12,12,6,6],
	"maza":[18,38,15,15,7,7],
	"lanza":[8,54,10,10,9,9],
	"tridente":[8,42,12,12,13,13],
	"sica":[8,24,20,26,11,11],
	"falx":[20,30,15,21,7,7],
	"desarmado":[25,35,15,15,5,5]
}
const DIRIGIDOS: Dictionary = {
	"barrido":[70,["pierna_der","pierna_izq"]],
	"rompeguardia":[60,["brazo_izq"]],
	"descendente":[40,["cabeza"]],
	"estocada":[70,["torso"]],
	"desarme":[75,["brazo_der"]],
	"espalda":[60,["torso"]]
}

var azar: RandomNumberGenerator = RandomNumberGenerator.new()

func elegir(familia: String, etiqueta: String = "") -> String:
	var pesos: Array = PERFILES.get(familia,PERFILES.espada_corta)
	var excluir: Array = []
	var total: int = 100
	if DIRIGIDOS.has(etiqueta):
		var regla: Array = DIRIGIDOS[etiqueta]
		excluir = regla[1]
		if azar.randi_range(1,100)<=regla[0]:
			return excluir[azar.randi_range(0,excluir.size()-1)]
		for zona: String in excluir:
			total -= pesos[ZONAS.find(zona)]
	var tirada: int = azar.randi_range(1,total)
	for i: int in ZONAS.size():
		if ZONAS[i] in excluir: continue
		tirada -= pesos[i]
		if tirada<=0: return ZONAS[i]
	return "torso"
