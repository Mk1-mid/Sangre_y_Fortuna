param([string]$Godot = 'C:/Users/calle/Downloads/Godot_v4.8-stable_mono_win64/Godot_v4.8-stable_mono_win64/Godot_v4.8-stable_mono_win64_console.exe')
$proyecto = Join-Path $PSScriptRoot 'godot'
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_menu.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --script res://tests/test_mezcla.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_archivo_largo.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_generaciones.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_campana.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_memorial.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_rudis.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_apodos.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_memoria.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --script res://tests/test_progresion.gd --quit-after 2
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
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
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --script res://tests/test_paridad.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --script res://tests/test_pulido.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_reclutamiento.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_patio.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_alimentacion.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_moral.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_contratos.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_villa.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_politica.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_inventario.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_tema.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_auras.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_formacion.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_personal.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_estados.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_tactica.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_tecnicas.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_arbol.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_sinergias.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_arbol_ui.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_balance.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_armamento.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_dual.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_dano_fisico.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_carga.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_arsenal.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_propiedades.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_reliquias.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_vestidor.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_coliseo.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_listas.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_mandos.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_rostros.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_romano.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_piloto.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_resolucion.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_forja_dominio.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_torneo.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_cierre.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_trauma.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_lesiones.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_siluetas.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_salud.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_auxilio.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_tratamientos.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_pronostico.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_expediente.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_resiliencia.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_economia_medica.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_campana_salud.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_tutorial.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_ajustes.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path $proyecto --fixed-fps 60 --script res://tests/test_playtest.gd -- --demo
exit $LASTEXITCODE
