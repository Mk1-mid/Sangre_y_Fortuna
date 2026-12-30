# Sangre por Fortuna

Juego de gestión de una escuela de gladiadores y combate autónomo en tiempo real. El desarrollo principal continúa en `main` con Godot 4.8 y GDScript. La versión 1.0 sigue en desarrollo.

## Versión de pruebas 0.2.9

- [Instalación para Windows y ROG Ally](docs/INSTALADOR_ALLY.md) · [Controles y balance de campaña](docs/CATALOGO.md)
- [Galería de interfaz](docs/capturas/GALERIA_F22B.html) · [Galería de gladiadores](docs/capturas/GALERIA_F23.html). Abre los HTML en local junto a las imágenes.
- La campaña completa arranca por defecto. Para probar los diez días de demo, ejecuta `SangrePorFortuna.exe -- --demo`. Los perfiles de demo se guardan por separado.
- Las capturas viven en `docs/capturas/`. Los instaladores y las exportaciones locales quedan en `godot/build/` fuera del repositorio.

## Jugar en PC

1. Importa [godot/project.godot](godot/project.godot) desde Godot 4.8.
2. Pulsa F5 y crea una partida o carga un perfil.
3. Gestiona el equipo en Barracas, visita el Mercado y elige un duelo en la Arena. Regresar al Ludus tras el resultado avanza un día. Para descansar sin luchar, usa Pasar día.

Las partidas de Godot se guardan en `user://`. El preset está en [Exportación Android](docs/ANDROID.md). La APK de depuración ARM64 se genera en `godot/build/SangrePorFortuna.apk` y queda fuera del control de versiones. Falta validar el juego en un teléfono físico.

**Opciones de audio** aparece en el menú de inicio y en Partidas. El volumen y el silencio se guardan en `user://audio.cfg`. El menú y el Ludus comparten la pista de villa. La Arena cambia de pista al comenzar el duelo. Los siete clips originales de Sound están en `godot/assets/audio/` en WAV mono a 24 kHz. AudioManager también admite sustituciones OGG con el mismo nombre.

![Duelo en la Arena](docs/capturas/arena_pixel.png)

## Estado del juego

El Ludus abre la [villa romana](docs/capturas/villa_1280.png). Toca un edificio para gestionar sus servicios o un solar para consultar requisitos y costes. En el [patio de Barracas](docs/capturas/patio_1280.png), toca a un gladiador o elige su nombre en la lista para consultar su ficha. Consulta la [hoja de ruta de Steam 1.0](docs/ROADMAP_STEAM_1_0.md).

## Pruebas en Windows

Desde la raíz del repositorio, abre PowerShell y sustituye la ruta por la de tu ejecutable de consola. Importa el proyecto antes de la primera ejecución.

```powershell
$motor = 'C:\Godot\Godot_v4.8-stable_win64_console.exe'
.\probar.ps1 -Godot $motor
& $motor --headless --path godot --script res://tests/test_menu.gd
& $motor --headless --path godot --script res://tests/test_pixel.gd
& $motor --headless --path godot --script res://tests/test_villa.gd
& $motor --headless --path godot --script res://tests/test_ranuras.gd
& $motor --headless --path godot --script res://tests/test_patio.gd
& $motor --headless --path godot --script res://tests/test_pulido.gd
```

Las seis últimas pruebas se ejecutan por separado. Conserva la carpeta `_referencia_python` junto a `godot` porque la prueba de compatibilidad lee una partida original.

## Documentación

| Para consultar | Documento |
| --- | --- |
| Precios, equipo y compatibilidad por clase | [Catálogo](docs/CATALOGO.md) |
| Prioridades tras los bloques, demo y lanzamiento en PC | [Steam 1.0](docs/ROADMAP_STEAM_1_0.md) |
| Ideas futuras y secuencia del arsenal | [Expansiones](docs/EXPANSIONES.md) |
| Prioridades, referencias visuales y criterios de entrega | [Roadmap del Ludus](docs/ROADMAP_VISUAL_LUDUS.md) |
| Materiales, colores y controles | [Guía visual](docs/GUIA_VISUAL.md) |
| Sprites, capas, cámara y efectos | [Estándar de pixel art](docs/ESTANDAR_PIXEL_ART.md) |
| Módulos y fórmulas originales | [Mapa de migración](docs/MAPA_MIGRACION.md) |
| Convenciones de desarrollo | [AGENTS.md](AGENTS.md) |

### Archivo histórico de Python

La implementación anterior permanece en [referencia Python](_referencia_python/README.md). Su [historial](_referencia_python/docs/HISTORIAL.md), [guía técnica](_referencia_python/docs/TECNICA.md) y [plan original](_referencia_python/docs/ROADMAP.md) describen la etapa de consola. Para decidir qué implementar ahora, sigue el plan de Godot.

