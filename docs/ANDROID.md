# Android · Godot 4.8

El [preset Android](../godot/export_presets.cfg) prepara una APK de depuración para teléfonos ARM64, sin compilación Gradle personalizada. Usa el identificador provisional `com.mk1mid.sangreporfortuna`, versión 1.0.0 y código 1. Confirmar el identificador antes de publicar.

## Preparar Windows

1. Abrir `godot/project.godot` con el editor 4.8 estable. En **Editor → Administrar plantillas de exportación**, instalar las plantillas de la misma edición y versión. El ejecutable Mono de este equipo busca `android_debug.apk` y `android_release.apk` en `%APPDATA%\Godot\export_templates\4.8.stable.mono\`.
2. Instalar OpenJDK 17 y el SDK de Android. En SDK Manager seleccionar Platform Tools, Build Tools 36.1.0, Android 36, Command-line Tools (latest), NDK 29.0.14206865 y CMake 3.22.1 según la [guía de Godot 4.8](https://docs.godotengine.org/en/4.8/tutorials/export/exporting_for_android.html).
3. En **Editor → Ajustes del editor → Exportar → Android**, indicar la raíz del JDK en Java SDK Path y la raíz del SDK en Android SDK Path. Comprobar que contengan respectivamente `bin/java.exe` y `platform-tools/adb.exe`. Tener adb en el PATH por sí solo no configura el editor.
4. En **Proyecto → Exportar → Android**, comprobar que desaparecen los errores. Mantener la firma debug para las pruebas. Para distribución, configurar una clave privada fuera del repositorio y verificar el nombre de paquete, permisos, ABI y número de versión.

## Compilar y probar

Desde la raíz en PowerShell, ajustar la ruta al editor instalado. La ruta de salida se resuelve desde la carpeta del proyecto, como explica la [guía de exportación](https://docs.godotengine.org/en/stable/tutorials/export/exporting_projects.html).

```powershell
$motor = "$env:USERPROFILE\Downloads\Godot_v4.8-stable_mono_win64\Godot_v4.8-stable_mono_win64\Godot_v4.8-stable_mono_win64_console.exe"
New-Item -ItemType Directory -Force godot/build | Out-Null
New-Item -ItemType File -Force godot/build/.gdignore | Out-Null
& $motor --headless --path godot --import
& $motor --headless --path godot --export-debug Android build/SangrePorFortuna.apk
if ($LASTEXITCODE -ne 0) { throw "Revisar requisitos de exportación" }
```

Instalar la APK en un teléfono de pruebas ARM64. Validar inicio en horizontal, toque en edificios y fichas, cambio de música, volumen y silencio tras reiniciar, pausa y reanudación, carga del perfil, compra y reventa, combate y avance de un solo día. Comprobar que la interfaz no queda bajo recortes de pantalla.

**Estado local** · Se generó `godot/build/SangrePorFortuna.apk` de depuración ARM64 con Godot 4.8 Mono, las plantillas correspondientes, el JDK integrado de Android Studio y el SDK con plataforma 36. El proyecto activa ETC2/ASTC. La firma v2 y v3 pasó la verificación con apksigner. Godot imprimió un error de EditorSettings al cerrar el editor sin ventana, después de completar la exportación. Falta comprobar la instalación en un teléfono físico.
