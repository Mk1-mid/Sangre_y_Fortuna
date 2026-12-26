# Sangre por Fortuna — Godot 4.8

- Trata `_referencia_python/` como fuente de verdad de solo lectura. Conserva fórmulas, costes, probabilidades y reglas. Consulta src/ y tests/ antes de migrar cada sistema. Documenta cualquier discrepancia.
- Abre `godot/project.godot`. Usa exclusivamente GDScript con tipos explícitos para variables, parámetros y retornos. Objetivos principales PC y Android.
- Mantén la lógica pura en `godot/scripts/core/`, sin interfaz ni dependencias de escenas. Contrasta los resultados con los casos Python en `godot/tests/` usando datos aislados.
- En `godot/scripts/autoload/`, GameState coordina el estado, SaveManager gestiona JSON en user:// y AudioManager controla el sonido. Nunca escribas en las partidas de referencia.
- En `godot/scenes/ui/`, usa Control, papiro, madera y pizarra oscura. Prioriza una barra superior fija con oro, día, honra/título y liga, y pestañas inferiores LUDUS, MERCADO, ARENA y COMPETENCIA.
- Diseña para toque y clic, botones principales de al menos 56 px de alto y ninguna acción exclusiva del cursor. Comprueba formato horizontal 16:9 y pantallas alargadas.
- Reserva `godot/scenes/arena/` para la representación en tiempo real con 5–6 animaciones base, efectos y pausa de impacto. Mantén las reglas independientes de la animación.
