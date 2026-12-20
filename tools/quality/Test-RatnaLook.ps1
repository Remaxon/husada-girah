param([string]$Godot = 'C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe', [switch]$CheckDisplay)
$project = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '../..')).Path
$log = Join-Path $project '.godot/ratna-look-check.log'
$mode = @('--headless')
if ($CheckDisplay) { $mode = @('--windowed','--resolution','1280x720') }
$lines = & $Godot @mode --path $project --log-file $log --audio-driver Dummy --max-fps 60 --quit-after 1800 res://tools/quality/RatnaLookGate.tscn -- --uji-ratna 2>&1
$code = $LASTEXITCODE
$report = $lines | Out-String
Write-Output $report
if ($code -ne 0 -or $report -match '(?im)ERROR:|WARNING:|assertion failed|leaked at exit') {
    throw "Ratna checks failed. See $log"
}
foreach ($marker in 'RATNA_LOOK_OK 3','RATNA_LOOK_OK 4','RATNA_GATE_PASSED') {
    if (-not $report.Contains($marker)) { throw "Missing $marker in $log" }
}
