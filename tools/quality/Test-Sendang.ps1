param([string]$Godot = 'C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe',[switch]$CheckDisplay)
$project = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '../..')).Path
$log = Join-Path $project '.godot/sendang-check.log'
$mode = @('--headless')
if ($CheckDisplay) { $mode = @('--windowed','--resolution','1280x720') }
$lines = & $Godot @mode --path $project --log-file $log --audio-driver Dummy --max-fps 60 --quit-after 3600 res://tools/quality/SendangGate.tscn -- --uji-sendang 2>&1
$code = $LASTEXITCODE
$report = $lines | Out-String
Write-Output $report
if ($code -ne 0 -or $report -match '(?im)ERROR:|WARNING:|assertion failed|leaked at exit') {
    throw "Sendang checks failed. See $log"
}
foreach ($marker in 'SENDANG_ROUTES_OK','SENDANG_RESTORE_OK','SENDANG_RECIPES_OK','SENDANG_EVIDENCE_OK true','SENDANG_EVIDENCE_OK false','SENDANG_DIALOGUE_OK','SENDANG_GATE_PASSED') {
    if (-not $report.Contains($marker)) { throw "Missing $marker in $log" }
}
