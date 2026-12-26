# Mapa de migración de Python a Godot

## 1. Dónde buscar cada sistema

Los archivos Python están en `_referencia_python/src/`. Las rutas de destino parten de `godot/`. Esta tabla indica dónde revisar cada sistema. La paridad completa requiere pruebas por mecánica.

| Referencia Python | Destino en Godot |
| --- | --- |
| models.py, persistence.py | scripts/core/models.gd y scripts/autoload/save_manager.gd |
| combat.py, enemies.py | scripts/core/duelo.gd, scripts/combat/ y scenes/arena/ |
| habilidades.py, talents.py | scripts/combat/habilidades.gd, scripts/combat/maestrias.gd y scripts/core/models.gd |
| store.py, facilities.py, instalaciones.py | scripts/core/catalogo.gd, equipamiento.gd y jornada.gd |
| events.py, misiones.py, patricios.py, leaderboards.py | scripts/core/jornada.gd, progreso.gd, catalogo.gd y patricios.gd |
| main.py en la raíz de Python | scripts/autoload/game_state.gd, scenes/ui/main_menu.gd y scenes/ui/main_hub.gd |

## 2. Balance fijo

- XP de gladiador (`models.py`) · `int(100 × 1.1^nivel)`. Restar cada umbral, conservar excedente y sumar un talento por nivel.
- Forja (`facilities.py`) · `int(base × tipo × (mejora + 1)²)`. Bases por tier 100/200/400/800. Armas cortas, medias y grandes multiplican por 0.8/1/1.3.
- Rareza (`instalaciones.py`) · aplicar multiplicadores por días, normalizar al 100 %, limitar mítica a 8 % y elevar común a 60 % si queda por debajo. Especial absorbe la diferencia.
- Honra (`models.py`) · inicio 50, límites 0–100. Mercado ×1.15 entre 0 y 19, ×1 entre 20 y 69, ×0.90 desde 70.

## 3. Verificación pendiente

Comprobar los efectos de las armas históricas por separado de su persistencia. Los campos guardados no garantizan que el combate aplique cada efecto. El [roadmap de Godot](ROADMAP_VISUAL_LUDUS.md) recoge el orden de trabajo vigente.
