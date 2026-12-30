# Sangre por Fortuna · Windows x64 y ROG Ally

## Instalación en la consola

1. Copia [SangrePorFortuna_Setup.exe](../godot/build/SangrePorFortuna_Setup.exe) a la Ally con un USB o mediante tu carpeta compartida. Solo necesitas el instalador. Las compilaciones de prueba carecen de firma digital y Windows puede mostrar el editor como desconocido. Comprueba el origen del archivo y su hash antes de ejecutarlo.
2. Abre el instalador desde Windows. La instalación es para el usuario actual y crea accesos en el escritorio y en Inicio. El directorio predeterminado es `%LOCALAPPDATA%\Programs\SangrePorFortuna`.
3. Si no aparece en la biblioteca de Armoury Crate, añade manualmente el programa instalado `SangrePorFortuna.exe`. Selecciona el perfil **Gamepad** y activa el mando integrado. En modo escritorio la consola puede emular teclado y ratón.
4. Inicia el juego. Comprueba Nueva partida, nombre, Villa, Mercado y un duelo. Puedes alternar ventana y pantalla completa. Las partidas de cada ordenador se guardan localmente en `%APPDATA%\Godot\app_userdata\Sangre por Fortuna`. El instalador deja esta carpeta intacta. Para transferir partidas, cierra el juego en ambos equipos y haz una copia de seguridad de ambos perfiles antes de copiar los archivos.

## Controles

| Acción | Xbox y Ally | PlayStation |
|---|---|---|
| Mover el foco | Cruceta o stick izquierdo | Cruceta o stick izquierdo |
| Elegir o escribir | A | ✕ |
| Volver, cancelar o cerrar inspección | B | ○ |
| Pestaña anterior y siguiente | LB y RB | L1 y R1 |
| Desplazamiento libre de listas | Stick derecho | Stick derecho |
| Enfocar el consejo de Aulo en gestión | Y | △ |
| Control anterior y siguiente en listas | LT y RT | L2 y R2 |
| Partidas desde gestión o pausa en combate | Menu / Start | Options |
| Velocidad en combate | X | □ |
| Línea de ataque | Y | △ |
| Inspeccionar luchador izquierdo o derecho | LB o RB | L1 o R1 |
| Alternar pantalla completa | View | Create / Share |

Selecciona el campo del nombre y pulsa confirmar para abrir el teclado del juego. Elige letras, espacio o borrar y termina en **Listo**. Cancelar restaura el nombre previo. Después selecciona la acción de fundar la escuela o confirmar la sucesión.

Una escuela nueva inicia con el creador del fundador y la guía de Aulo. Desde una partida anterior, abre **Partidas → Repetir tutorial**. En gestión puedes usar F1, Y o △ para enfocar el consejo y pulsar de nuevo para enfocar Omitir guía. En la Arena las opciones de la guía están en pausa.

En Barracas puedes elegir desde el listado, en Enfermería desde los controles del paciente y en el Atrium mediante Anterior y Siguiente. El desmontaje abre la confirmación con el foco en Cancelar. En PC se mantienen el ratón, el tacto, las flechas, Intro, Escape y F11. Los avisos de mando siguen el nombre que recibe Godot. Si un adaptador expone un mando PlayStation como XInput, se mostrarán indicaciones de Xbox.

## Compilar desde la raíz

Se usa Godot 4.8 estable, plantillas de exportación de la misma versión para Windows x86_64 e Inno Setup 6 con idioma español. El editor Mono puede exportar con la plantilla estándar para este proyecto en GDScript. El preset **Windows Desktop** activa la característica `ally` que solicita pantalla completa al arrancar. No incluye los tests, el directorio de compilación ni la referencia Python.

```powershell
.\probar.ps1
.\empaquetar_windows.ps1
Get-FileHash .\godot\build\SangrePorFortuna_Setup.exe
```

El script admite rutas explícitas. La carpeta de plantillas contiene `windows_release_x86_64.exe`. Las herramientas y los binarios generados en `.godot` y `build` están excluidos de Git.

```powershell
.\empaquetar_windows.ps1 -Godot "C:\Motores\Godot_console.exe" -Plantillas "C:\Motores\plantillas" -ISCC "C:\Inno Setup 6\ISCC.exe"
```

El script aísla los ajustes de exportación, genera el EXE y PCK en `godot/build/windows`, recopila licencias y ejecuta [Inno Setup](../installer/SangrePorFortuna.iss). El instalador lleva ambos archivos y las licencias. Para abrir la compilación directamente, conserva el PCK junto al EXE.

## Alcance de la validación

[Prueba automatizada](../godot/tests/test_mandos.gd) con eventos simulados, cambio de escena, controles de nombre, vuelta de fichas, confirmación de desmontaje, pausa, velocidad y siluetas. Con un entorno gráfico se pueden regenerar las capturas y probar el cambio de pantalla con el botón View.

```powershell
& $Godot --path godot --rendering-method gl_compatibility --script res://tests/test_mandos.gd -- --captura
```

- [Pantalla completa de PC a 1920 × 1080](capturas/ally_completa_1920.png) y [Villa a 1080p](capturas/ally_villa_1920.png).
- [Villa a 1280 × 720](capturas/ally_villa_1280.png), [Carrera con indicaciones de PlayStation](capturas/ally_carrera_1280.png) y [Arena](capturas/ally_arena_1280.png) con escala real de 0,8.
- En el equipo de compilación Godot 4.8 Mono registra al cerrar el editor un error de EditorSettings relacionado con `export/android/shutdown_adb_on_exit`. La exportación Windows y el empaquetado finalizaron con código 0. El ejecutable de lanzamiento cargó el menú en una prueba aislada de 15 fotogramas sin errores.
- Pendiente de comprobar en hardware la instalación en la Ally, la detección de cada mando físico y el modo de pantalla completa con el escritorio configurado a 720p.


## Prueba portátil de F2.7

La versión portátil de prueba incluye Ajustes. El instalador 0.2.9 incluye F2.8. Ejecuta SangrePorFortuna.exe sin argumentos para la campaña completa o con `-- --demo` para el recorrido separado de diez días. Los gatillos LT/RT permiten recorrer los botones del panel en orden. Descomprime la carpeta completa y ejecuta `SangrePorFortuna.exe` junto a su archivo PCK. Ambos usan la misma carpeta de partidas del usuario de Windows. Haz una copia si vas a alternar versiones.

Para la pantalla de 7 pulgadas, comienza con texto Grande y navegación Normal. Si el foco se mueve solo, sube la zona muerta. Si cuesta iniciar el movimiento, bájala. Confirma con Aplicar y guardar y vuelve a abrir el juego para probar la persistencia.

La [tabla de controles y ajustes](CATALOGO.md#f27--accesibilidad-pantalla-y-controles) incluye los valores iniciales. Para recuperar el modo de ventana si no puedes acceder al menú, cierra el juego y renombra únicamente `ajustes.cfg` dentro de la carpeta de usuario. Esto restablece las preferencias gráficas y de mando sin borrar las partidas.
