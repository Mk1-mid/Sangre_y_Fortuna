extends RefCounted

const Hab = preload("res://scripts/combat/habilidades.gd")
const Maestras = preload("res://scripts/combat/maestrias.gd")
const BORDE = preload("res://scenes/arena/aura.gdshader")
const ROJO: Color = Color("ff4538")
const NARANJA: Color = Color("ffae27")
const ACERO: Color = Color("c5d1d7")
const AZUL: Color = Color("47bcff")
const VERDE: Color = Color("59ee8b")
const ORO: Color = Color("ffda76")
const TONOS: Dictionary = {
	"FUERZA":ROJO,"ATK":ROJO,"DANO":ROJO,"CRITICO":NARANJA,
	"DEFENSA":ACERO,"AGILIDAD":AZUL,"ESQUIVA":AZUL,"CURACION":VERDE
}
const RAMAS: Dictionary = {"fuerza":ROJO,"resistencia":ACERO,"agilidad":AZUL,"tecnica":ORO}

static func color_de(bonos: Dictionary) -> Color:
	var mayor: float = 0
	var tono: Color = ORO
	for clave: String in bonos:
		if TONOS.has(clave) and bonos[clave] > mayor:
			mayor = bonos[clave]
			tono = TONOS[clave]
	return tono

static func color_nombre(nombre: String) -> Color:
	for tipo: String in Hab.PLANES:
		var indice: int = Hab.PLANES[tipo].find(nombre)
		if indice>0:
			var bonos: Dictionary = Hab.Escuela.DATOS[nombre][0]
			return color_de(bonos) if not bonos.is_empty() else [ROJO,ACERO,AZUL][(indice-1)/5]
	for h: Array in Hab.ESCUELA.values():
		if h[0] == nombre: return color_de(h[1])
	for rama: String in Maestras.NOMBRES:
		if Maestras.NOMBRES[rama] == nombre: return RAMAS[rama]
	for lista: Array in Hab.CATALOGO.values():
		for h: Array in lista:
			if h[0] == nombre: return color_de(h[1])
	return ORO

static func sigue(nombre: String, habilidades: Hab, maestras: Maestras) -> bool:
	var rama: Variant = Maestras.NOMBRES.find_key(nombre)
	if rama != null: return rama != "tecnica" and maestras.activas.get(rama,false)
	return habilidades.duraciones.get(nombre,0) > 0

static func halo(lienzo: CanvasItem, pie: Vector2, tono: Color, tiempo: float, fase: float, radio: float) -> void:
	# Elipse de suelo y motas sobre una cuadrícula de dos píxeles.
	var pulso: float = 0.5+0.5*sin(tiempo*6.0)
	lienzo.draw_set_transform(pie,0,Vector2(1,0.31))
	lienzo.draw_circle(Vector2.ZERO,radio,Color(tono,0.19+0.12*pulso))
	lienzo.draw_circle(Vector2.ZERO,radio,Color("34201bc0"),false,5)
	lienzo.draw_circle(Vector2.ZERO,radio,tono,false,3)
	if fase < 0.55:
		lienzo.draw_circle(Vector2.ZERO,radio+fase*72,Color(tono,1-fase/0.55),false,5)
	lienzo.draw_set_transform(Vector2.ZERO)
	for j: int in 16:
		var t: float = fmod(tiempo*0.83+j*0.618,1.0)
		var x: float = cos(j*2.4+tiempo*2)*radio*(1.0-0.42*t)
		var pos: Vector2 = (pie+Vector2(x,-t*97)).snapped(Vector2(2,2))
		var luz: Color = Color(tono,sin(t*PI))
		lienzo.draw_rect(Rect2(pos,Vector2(2,4+j%3*2)),luz)
		if tono == VERDE: lienzo.draw_rect(Rect2(pos+Vector2(-2,2),Vector2(6,2)),luz)

static func estallido(lienzo: CanvasItem, centro: Vector2, tono: Color, t: float, intensidad: float=1.0) -> void:
	var alfa: float = (1.0-t)*intensidad
	for j: int in 14:
		var dir: Vector2 = Vector2.RIGHT.rotated(TAU*j/14)
		var punta: Vector2 = centro+dir*(10+sqrt(t)*(32+j%3*11))
		lienzo.draw_line(punta.round(),(punta-dir*alfa*18).round(),Color(tono,alfa),3)
		lienzo.draw_rect(Rect2(punta.round(),Vector2(3,3)),Color(1,0.96,0.78,alfa))
