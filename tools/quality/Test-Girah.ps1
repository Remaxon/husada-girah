param([string]$Godot = 'C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe',[switch]$CheckDisplay)
$project = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '../..')).Path
$log = Join-Path $project '.godot/girah-check.log'
$mode = @('--headless')
if ($CheckDisplay) { $mode = @('--windowed','--resolution','1280x720') }
$lines = & $Godot @mode --path $project --log-file $log --audio-driver Dummy --max-fps 60 --quit-after 3600 res://tools/quality/GirahGate.tscn -- --uji-girah 2>&1
$code = $LASTEXITCODE
$report = $lines | Out-String
Write-Output $report
if ($code -ne 0 -or $report -match '(?im)ERROR:|WARNING:|assertion failed|leaked at exit') {
    throw "Girah checks failed. See $log"
}
foreach ($marker in 'GIRAH_ASSETS_OK','GIRAH_LINES_OK','GIRAH_INTRO_OK','GIRAH_BUILDING_FADE_OK','GIRAH_REVISIT_OK','GIRAH_STAGE4_SAFE_OK','GIRAH_GATE_PASSED') {
    if (-not $report.Contains($marker)) { throw "Missing $marker in $log" }
}
