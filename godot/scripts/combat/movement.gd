extends RefCounted

static func mover(cuerpo: CharacterBody2D, paso: Vector2, limites: Rect2) -> void:
	cuerpo.move_and_collide(paso)
	cuerpo.position = cuerpo.position.clamp(limites.position,limites.end)

static func esquivar(pos: Vector2, frente: Vector2, limites: Rect2) -> Vector2:
	var lado: Vector2 = frente.orthogonal()
	if lado.dot(limites.get_center()-pos) < 0: lado = -lado
	return (lado-frente*0.45).normalized()

