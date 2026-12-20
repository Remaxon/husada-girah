param([string]$Godot = 'C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe', [switch]$CheckDisplay)
$project = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '../..')).Path
$log = Join-Path $project '.godot/herb-look-check.log'
$mode = @('--headless')
if ($CheckDisplay) { $mode = @('--windowed','--resolution','1280x720') }
$lines = & $Godot @mode --path $project --log-file $log --audio-driver Dummy --max-fps 60 --quit-after 2400 res://tools/quality/HerbLookGate.tscn -- --uji-herbs 2>&1
$code = $LASTEXITCODE
$report = $lines | Out-String
Write-Output $report
if ($code -ne 0 -or $report -match '(?im)ERROR:|WARNING:|assertion failed|leaked at exit') {
    throw "Herb look checks failed. See $log"
}
foreach ($marker in 'HERB_ASSETS_OK','HERB_STAGE_OK 1','HERB_STAGE_OK 2','HERB_STAGE_OK 3','HERB_STAGE_OK 4','HERB_COVERAGE_40_OK','HERB_HARVEST_SYNC_OK','HERB_LOOK_GATE_PASSED') {
    if (-not $report.Contains($marker)) { throw "Missing $marker in $log" }
}
