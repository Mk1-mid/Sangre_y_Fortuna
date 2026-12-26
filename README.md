# Sangre por Fortuna

Juego de gestión de una escuela de gladiadores y combate autónomo en tiempo real. El desarrollo principal continúa en `main` con Godot 4.8 y GDScript. La versión 1.0 sigue en desarrollo.

## Jugar en PC

1. Importa [godot/project.godot](godot/project.godot) desde Godot 4.8.
2. Pulsa F5 y crea una partida o carga un perfil.
3. Gestiona el equipo en Barracas, visita el Mercado y elige un duelo en la Arena. Regresar al Ludus tras el resultado avanza un día. Para descansar sin luchar, usa Pasar día.

Las partidas de Godot se guardan en `user://`. La exportación y las pruebas en un dispositivo Android siguen pendientes.

![Duelo en la Arena](docs/arena_pixel.png)

## Estado del juego

El menú, las cuatro pestañas, el inventario, los talentos y los duelos 1v1 ya se pueden probar. Las [Barracas actuales](docs/ludus_pixel.png) muestran prácticas individuales en las tarjetas. El siguiente paso es una villa navegable y después un patio compartido. Consulta el [plan de la versión 1.0](docs/ROADMAP_VISUAL_LUDUS.md).

## Pruebas en Windows

Desde la raíz del repositorio, abre PowerShell y sustituye la ruta por la de tu ejecutable de consola. Importa el proyecto antes de la primera ejecución.

```powershell
$motor = 'C:\Godot\Godot_v4.8-stable_win64_console.exe'
.\probar.ps1 -Godot $motor
& $motor --headless --path godot --script res://tests/test_menu.gd
& $motor --headless --path godot --script res://tests/test_pixel.gd
```

Las dos últimas pruebas se ejecutan por separado. Conserva la carpeta `_referencia_python` junto a `godot` porque la prueba de compatibilidad lee una partida original.

## Documentación

| Para consultar | Documento |
| --- | --- |
| Prioridades, referencias visuales y criterios de entrega | [Roadmap del Ludus](docs/ROADMAP_VISUAL_LUDUS.md) |
| Materiales, colores y controles | [Guía visual](docs/GUIA_VISUAL.md) |
| Sprites, capas, cámara y efectos | [Estándar de pixel art](docs/ESTANDAR_PIXEL_ART.md) |
| Módulos y fórmulas originales | [Mapa de migración](docs/MAPA_MIGRACION.md) |
| Convenciones de desarrollo | [AGENTS.md](AGENTS.md) |

### Archivo histórico de Python

La implementación anterior permanece en [referencia Python](_referencia_python/README.md). Su [historial](_referencia_python/docs/HISTORIAL.md), [guía técnica](_referencia_python/docs/TECNICA.md) y [plan original](_referencia_python/docs/ROADMAP.md) describen la etapa de consola. Para decidir qué implementar ahora, sigue el plan de Godot.

