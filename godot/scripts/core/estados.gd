extends RefCounted

# Segundos de simulación. En el 1v1 la fuente siempre es el contrincante.
const DURACION: Dictionary = {
	"sangrado":5.0, "veneno":6.0, "aturdimiento":0.45, "ralentizacion":3.0,
	"ruptura":1.5, "vulnerabilidad":4.0, "desarme":1.5, "inmovilizacion":1.5,"marca":3.0
}
const LIMITES: Dictionary = {"sangrado":3,"veneno":2}
const INMUNIDAD: float = 1.5
const EPS: float = 0.000001
var activos: Dictionary = {}
var aplicaciones: Dictionary = {}
var inmunidad: float = 0.0
var plazos: Dictionary = {}
var paso_firme: bool = false
var conmocion: int=0
var hierbas: int=0
var fortaleza: bool = false

func tiene(tipo: String) -> bool:
	return activos.has(tipo)

func aplicar(tipo: String, fuente: String = "",duracion: float = -1) -> bool:
	if not DURACION.has(tipo): return false
	if tipo=="ruptura" and fortaleza: return false
	if tipo=="aturdimiento" and (tiene(tipo) or inmunidad>EPS): return false
	if not tiene(tipo):
		activos[tipo] = {"nivel":0,"pulso":1.0}
	var efecto: Dictionary = activos[tipo]
	efecto.fuente = fuente
	efecto.nivel = mini(efecto.nivel+1,LIMITES.get(tipo,1))
	# Renovar la duración nunca aplaza el siguiente pulso.
	efecto.resta = (DURACION[tipo] if duracion<0 else duracion)*plazos.get(tipo,1.0)
	if hierbas>0 and tipo in ["veneno","sangrado"]:
		efecto.resta*=1-hierbas/100.0
		hierbas=0
	aplicaciones[tipo] = aplicaciones.get(tipo,0)+1
	return true

func movilidad() -> float:
	if tiene("inmovilizacion") or tiene("aturdimiento"): return 0.0
	return (0.85 if paso_firme else 0.7) if tiene("ralentizacion") else 1.0

func recuperacion() -> float:
	return 0.65 if tiene("veneno") else 1.0

func avanzar(dt: float, objetivo: int, pulsos: Array[Dictionary]) -> void:
	inmunidad = maxf(0.0,inmunidad-dt)
	if activos.is_empty(): return
	for tipo: String in activos.keys():
		var efecto: Dictionary = activos[tipo]
		if LIMITES.has(tipo):
			var tramo: float = minf(dt,efecto.resta)
			while efecto.pulso<=tramo+EPS:
				pulsos.append({"t":snappedf(efecto.pulso,EPS),"objetivo":objetivo,"tipo":tipo,"dano":efecto.nivel,"fuente":efecto.fuente})
				efecto.pulso += 1.0
			efecto.pulso -= tramo
		efecto.resta -= dt
		if efecto.resta<=EPS:
			if tipo=="aturdimiento": inmunidad = maxf(0.0,INMUNIDAD+efecto.resta)
			activos.erase(tipo)

func limpiar() -> void:
	conmocion=0
	hierbas=0
	activos.clear()
	inmunidad = 0.0
