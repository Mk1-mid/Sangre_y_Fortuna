extends Control

const Arte = preload("res://scenes/arena/legionario.gd")
const F = preload("res://scripts/combat/fighter.gd")
const M = preload("res://scripts/core/models.gd")
var actor: Arte = Arte.new()
var arma: String
var tiempo: float
var ritmo: float
var cuadro: int = -1

func _init(g: M.Gladiador, indice: int) -> void:
	custom_minimum_size = Vector2(96,112)
	size_flags_vertical = SIZE_SHRINK_CENTER
	mouse_filter = MOUSE_FILTER_IGNORE
	clip_contents = true
	texture_filter = TEXTURE_FILTER_NEAREST
	add_child(actor)
	actor.preparar(g.tipo,false)
	arma = g.weapon.arquetipo if g.weapon else ""
	if not F.ALCANCES.has(arma):
		arma = {"Hoplomachus":"lanza","Retiarius":"tridente","Thraex":"daga"}.get(g.tipo,"espada_corta")
	tiempo = indice*1.37
	ritmo = 10.0+indice*0.47
	_process(0)

func _process(delta: float) -> void:
	tiempo += delta
	var paso: int = int(tiempo*ritmo)%36
	if paso == cuadro: return
	cuadro = paso
	var pose: String = "idle"
	var fase: int = (paso/3)%4
	var avance: int = 0
	if paso < 5:
		pose = "run"
		fase = paso%4
		avance = paso*2
	elif paso < 9 or paso in range(13,17):
		pose = "attack_heavy" if paso >= 13 else "attack_light"
		fase = (paso-5)%4
		avance = 12 if fase == 2 else 8
	elif paso < 20:
		pose = "block/hurt"
		fase = 0
		avance = 8
	elif paso < 25:
		pose = "run"
		fase = (24-paso)%4
		avance = (24-paso)*2
	actor.posar(pose,fase,arma,F.ALCANCES[arma],Vector2.RIGHT)
	actor.scale = Vector2.ONE
	actor.position = Vector2(66-roundf(F.ALCANCES[arma]/4.0)+avance,87)
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(0,0,96,112),Color("563729"))
	draw_rect(Rect2(3,3,90,106),Color("956442"))
	for y: int in range(4,64,12):
		for x: int in range(-18 if y%24 == 4 else 4,92,24):
			draw_rect(Rect2(x,y,22,10),Color("ba8958"))
	draw_rect(Rect2(3,62,90,47),Color("dbb273"))
	draw_rect(Rect2(3,62,90,6),Color("ab784c"))
	for i: int in 24:
		draw_rect(Rect2(5+i*31%84,71+i*17%35,2,1),Color("bf905b"))
	draw_rect(Rect2(actor.position.x-12,86,26,4),Color("976139"))
	var golpe: bool = cuadro in [7,15]
	var x: int = 81 if golpe else 78
	draw_rect(Rect2(67,86,23,4),Color("67402c"))
	draw_rect(Rect2(x-3,48,6,39),Color("593826"))
	draw_rect(Rect2(x-7,55,14,21),Color("86442e"))
	for y: int in [56,60,70,74]:
		draw_rect(Rect2(x-7,y,14,2),Color("e6b567"))
	if golpe:
		for i: int in 4:
			draw_rect(Rect2(68+i*5,49-i%2*5,2,3),Color("fff2ae"))

