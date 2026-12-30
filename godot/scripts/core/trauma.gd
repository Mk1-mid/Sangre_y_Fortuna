extends RefCounted

const A = preload("res://scripts/core/anatomia.gd")
const Fisico = preload("res://scripts/core/dano_fisico.gd")
const ABSORCION: Dictionary = {
	"Textil":Vector3(10,5,8),"Cuero":Vector3(20,12,15),
	"Malla":Vector3(35,18,10),"Laminada":Vector3(40,30,22),
	"Rígida":Vector3(50,35,25)
}
var puntos: Dictionary = {}
var recientes: Dictionary = {}
var ultima: String = ""
var mezcla: Vector3i = Vector3i.ZERO
var causas: Dictionary = {}

func _init() -> void:
	for zona: String in A.ZONAS:
		puntos[zona] = 0.0
		recientes[zona] = []

static func categoria(zona: String,atuendo: Dictionary) -> String:
	var clave: String = "id_casco" if zona=="cabeza" else "armor" if zona=="torso" else zona
	return Fisico.PIEZAS.get(atuendo.get(clave,""),"")

func aplicar(zona: String,dano: float,hp: float,perfil: Vector3i,proteccion: String,tiempo: float) -> float:
	if dano<=0 or hp<=0 or not puntos.has(zona): return 0.0
	var sensibilidad: float = 1.2 if zona=="cabeza" else 0.85 if zona=="torso" else 1.5
	var reparto: Vector3 = Vector3(perfil)/100.0
	var tipo: float = reparto.dot(Vector3(1,0.95,1.15))
	var absorcion: float = reparto.dot(ABSORCION.get(proteccion,Vector3.ZERO))/100.0
	var bruto: float = 200.0*dano/hp*sensibilidad*tipo*(1.0-absorcion)
	var ventana: Array = recientes[zona]
	while not ventana.is_empty() and tiempo-ventana[0][0]>=1.0-0.0000001:
		ventana.pop_front()
	var disponible: float = 50.0
	var margen: float = 50.0
	for entrada: Array in ventana:
		disponible -= entrada[1]
		margen -= entrada[2]
	# La carga física acumula impactos en una misma zona. La curva amortigua los dispersos.
	var incremento: float = clampf(bruto,0.0,maxf(0.0,minf(40.0,margen)))
	var previa: float = 100.0*pow(puntos[zona]/100.0,0.4)
	var objetivo: float = 100.0*pow(minf(1.0,(previa+incremento)/100.0),2.5)
	var suma: float = clampf(objetivo-puntos[zona],0.0,maxf(0.0,minf(40.0,disponible)))
	if incremento<=0: return 0.0
	if suma>0:
		ventana.append([tiempo,suma,incremento])
		puntos[zona] += suma
		ultima = zona
		mezcla = perfil
	return suma
