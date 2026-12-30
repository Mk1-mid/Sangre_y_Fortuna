param(
    [string]$Godot="$env:USERPROFILE\Downloads\Godot_v4.8-stable_mono_win64\Godot_v4.8-stable_mono_win64\Godot_v4.8-stable_mono_win64_console.exe",
    [string]$ISCC="",
    [string]$Plantillas=""
)
$ErrorActionPreference="Stop"
$proyecto=Join-Path $PSScriptRoot "godot"
$salida=Join-Path $proyecto "build/windows"
$local=Join-Path $proyecto ".godot/ally"
if (!$ISCC) {
    $ISCC=@("$local/inno/ISCC.exe","$env:LOCALAPPDATA/Programs/Inno Setup 6/ISCC.exe","${env:ProgramFiles(x86)}/Inno Setup 6/ISCC.exe",(Get-Command ISCC.exe -ErrorAction SilentlyContinue).Source) | Where-Object { $_ -and (Test-Path -LiteralPath $_) } | Select-Object -First 1
}
if (!$ISCC) { throw "Falta Inno Setup 6. Indica -ISCC." }
if (!(Test-Path -LiteralPath $Godot)){throw "Indica la ruta del ejecutable de consola con -Godot"}
if (!$Plantillas) {
    $Plantillas=@($local,"$env:APPDATA/Godot/export_templates/4.8.stable","$env:APPDATA/Godot/export_templates/4.8.stable.mono") | Where-Object {Test-Path "$_/windows_release_x86_64.exe"} | Select-Object -First 1
}
if (!$Plantillas){throw "Falta windows_release_x86_64.exe. Indica -Plantillas."}
$previo=$env:APPDATA
try {
    $env:APPDATA=(New-Item -ItemType Directory -Force "$local/export").FullName
    foreach ($version in @("4.8.stable","4.8.stable.mono")){
        $destino=(New-Item -ItemType Directory -Force "$env:APPDATA/Godot/export_templates/$version").FullName
        Copy-Item "$Plantillas/windows_*x86_64*.exe" $destino -Force
    }
    New-Item -ItemType Directory -Force $salida | Out-Null
    & $Godot --headless --path $proyecto --import
    if ($LASTEXITCODE) {throw "Falló la importación"}
    & $Godot --headless --path $proyecto --export-release "Windows Desktop" "$salida/SangrePorFortuna.exe"
    if ($LASTEXITCODE) {throw "Falló la exportación Windows"}
    & $Godot --headless --path $proyecto --script res://tests/licencias_windows.gd
    if ($LASTEXITCODE) {throw "Falló la copia de licencias"}
    & $ISCC /Qp "$PSScriptRoot/installer/SangrePorFortuna.iss"
    if ($LASTEXITCODE) {throw "Falló Inno Setup"}
    Get-FileHash "$proyecto/build/SangrePorFortuna_Setup.exe" | Format-List
} finally {
    $env:APPDATA=$previo
}
