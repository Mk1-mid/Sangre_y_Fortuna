extends Area2D

var consumido: bool = false

func configurar(alcance: float) -> void:
	var forma: RectangleShape2D = RectangleShape2D.new()
	forma.size = Vector2(alcance,28)
	$CollisionShape2D.shape = forma
	$CollisionShape2D.position.x = alcance*0.5

func contacto(objetivo: Area2D) -> bool:
	if consumido or not overlaps_area(objetivo):
		return false
	consumido = true
	return true

