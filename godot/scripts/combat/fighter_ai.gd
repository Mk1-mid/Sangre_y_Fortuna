extends RefCounted

const ESTILOS: Dictionary = {
	"Murmillo":"Bastión frontal · recupera stamina al bloquear de frente y resiste la ruptura.",
	"Retiarius":"Control · esquiva y retrocede. +5 puntos de crítico en la punta del tridente.",
	"Secutor":"Cazador · al perseguir reduce un 20 % la evasión rival durante el ataque.",
	"Thraex":"Flanqueo · presiona la guardia con golpes bloqueados y ataques laterales.",
	"Hoplomachus":"Contraguardia · tras bloqueo o fallo rival, contraataca más rápido a punta de lanza."
}
var clase: String
var apertura: float = 0.0
var presion: float = 0.0
var avance: float = 0.0
var cargas: int = 0
var ventana: float = 0.0
var bono_bloqueo: float = 0.0
var aggro: float = 1
var turtle: float = 1
var evasion: float = 1

func _init(tipo: String, talentos: Dictionary) -> void:
	clase = tipo
	match tipo:
		"Murmillo":
			turtle = 3.5
			evasion = 0.65
		"Secutor":
			aggro = 2.0
			turtle = 1.9
			evasion = 0.8
		"Retiarius":
			evasion = 3.6
			turtle = 0.55
		"Thraex":
			evasion = 1.5
			aggro = 2.3
		"Hoplomachus":
			turtle = 1.5
			evasion = 0.65
			aggro = 1.75
	aggro += talentos.get("fuerza",0)*0.2
	turtle += talentos.get("resistencia",0)*0.2
	evasion += talentos.get("agilidad",0)*0.2
	turtle += talentos.get("tecnica",0)*0.1

func avanzar(dt: float) -> void:
	apertura = maxf(0,apertura-dt)
	presion = maxf(0,presion-dt)
	ventana = maxf(0,ventana-dt)
	if ventana<=0: cargas = 0

func perseguir(recorrido: float) -> void:
	if clase!="Secutor": return
	avance = avance+recorrido if recorrido>0 else 0.0
	if avance>=32: presion = 0.65

func reaccion(bajo_presion: bool = false,falange: bool = false) -> int:
	var bloqueo: float = bono_bloqueo+(0.2 if falange else 0.0)
	if bloqueo > 0 and randf() < bloqueo: return 1
	var dado: float = randf()*(aggro+turtle+evasion*(0.8 if bajo_presion else 1.0))
	if dado < aggro: return 0
	return 1 if dado < aggro+turtle else 2

func aproximacion(frente: Vector2, sentido: float, reloj: float) -> Vector2:
	match clase:
		"Secutor": return frente*1.15
		"Murmillo": return frente
		"Thraex": return frente.rotated(sentido*0.52)
		"Hoplomachus": return frente*0.96
	return frente.rotated(sin(reloj*3)*sentido*0.36)

func recuperar(frente: Vector2, sentido: float, proporcion: float) -> Vector2:
	var lateral: Vector2 = frente.orthogonal()*sentido
	match clase:
		"Murmillo": return frente*0.22 if proporcion>0.68 else Vector2.ZERO
		"Secutor": return frente*0.58 if proporcion>0.6 else lateral*0.3
		"Thraex": return lateral*0.65-frente*0.08
		"Retiarius": return lateral*0.32-frente*clampf((0.95-proporcion)*2,0,0.82)
	return -frente*clampf((0.88-proporcion)*1.2,0,0.4)

func oportunidad() -> void:
	if clase=="Hoplomachus": apertura = 1.0

func preparacion(base: float, arma: String, proporcion: float) -> float:
	if clase=="Secutor" and presion>0: return base*0.78
	if clase=="Thraex" and arma=="daga": return base*0.85
	if clase=="Hoplomachus" and arma=="lanza":
		var replica: bool = apertura>0
		apertura = 0
		if proporcion<0.5: return base*1.35
		if replica: return base*0.7
		if proporcion<0.85: return base*1.2
	return base

func disputar_punta(arma: String, alcance: float, rival: float, distancia: float) -> bool:
	return clase=="Retiarius" and arma=="tridente" and rival>alcance and distancia>=alcance*0.75

func critico_extra(arma: String, proporcion: float) -> float:
	return 5.0 if clase=="Retiarius" and arma=="tridente" and proporcion>=0.75 else 0.0

func presionar_guardia(bastion: bool, frontal: bool) -> bool:
	if clase!="Thraex": return false
	ventana = 3.0
	cargas += 1 if frontal else 2
	if cargas < (3 if bastion and frontal else 2): return false
	cargas = 0
	return true

