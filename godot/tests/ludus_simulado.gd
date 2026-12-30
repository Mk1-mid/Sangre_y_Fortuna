extends "res://scripts/autoload/game_state.gd"

func persistir() -> bool:
	return super.guardar()

# El torneo liquida recompensas reales, sin tocar archivos de usuario.
func guardar(_destino: String = perfil) -> bool:
	return true
