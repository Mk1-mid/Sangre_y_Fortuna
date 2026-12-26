param([string]$Godot = 'C:/Users/calle/Downloads/Godot_v4.8-stable_mono_win64/Godot_v4.8-stable_mono_win64/Godot_v4.8-stable_mono_win64_console.exe')
$proyecto = Join-Path $PSScriptRoot 'godot'
& $Godot --headless --path $proyecto --script res://tests/test_save.gd --quit-after 2
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --script res://tests/test_hub.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_arena.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_fisica.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --script res://tests/test_stamina.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --script res://tests/test_maestrias.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_equipo.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_jornada.gd
exit $LASTEXITCODE
