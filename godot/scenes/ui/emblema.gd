extends Control

var penacho: Color = Color("9E2A2B")

func _init() -> void:
	custom_minimum_size = Vector2(112,134)
	mouse_filter = MOUSE_FILTER_IGNORE

func _draw() -> void:
	var tinta: Color = Color("2B2118")
	var oro: Color = Color("D9A441")
	draw_set_transform(size/2.0)
	draw_circle(Vector2.ZERO,53,tinta)
	draw_arc(Vector2.ZERO,49,0,TAU,80,oro,1.5,true)
	for i: int in range(-6,7):
		var v: Vector2 = Vector2.UP.rotated(i*0.18)
		draw_line(Vector2(0,5)+v*30,Vector2(0,5)+v*49,penacho,6,true)
	draw_colored_polygon(PackedVector2Array([Vector2(-26,1),Vector2(-22,-13),Vector2(-12,-21),Vector2(0,-24),Vector2(12,-21),Vector2(22,-13),Vector2(26,1),Vector2(3,5),Vector2(0,20),Vector2(-3,5)]),oro)
	for lado: int in [-1,1]:
		draw_colored_polygon(PackedVector2Array([Vector2(24*lado,4),Vector2(21*lado,26),Vector2(6*lado,36),Vector2(8*lado,13),Vector2(18*lado,10)]),oro)
	draw_line(Vector2(0,-23),Vector2(0,2),Color("E8D8B5"),3,true)
	draw_line(Vector2(-22,-3),Vector2(22,-3),tinta,2,true)
