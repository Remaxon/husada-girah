param([string]$Godot = 'C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe',[switch]$CheckDisplay)
$project = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '../..')).Path
$log = Join-Path $project '.godot/durga-check.log'
$mode = @('--headless')
if ($CheckDisplay) { $mode = @('--windowed','--resolution','1280x720') }
$lines = & $Godot @mode --path $project --log-file $log --audio-driver Dummy --max-fps 60 --quit-after 3600 res://tools/quality/DurgaGate.tscn -- --uji-durga 2>&1
$code = $LASTEXITCODE
$report = $lines | Out-String
Write-Output $report
if ($code -ne 0 -or $report -match '(?im)ERROR:|WARNING:|assertion failed|leaked at exit') {
    throw "Durga checks failed. See $log"
}
foreach ($marker in 'DURGA_ASSETS_OK','DURGA_LINES_OK','DURGA_INTRO_OK','DURGA_REVISIT_OK','DURGA_REPENT_RESUME_OK','DURGA_PHASES_REPENT_OK','DURGA_GATE_PASSED') {
    if (-not $report.Contains($marker)) { throw "Missing $marker in $log" }
}
