param(
    [string]$Godot = 'C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe',
    [switch]$CheckDisplay
)
$project = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '../..')).Path
$log = Join-Path $project '.godot/dialogue-gate.log'
$mode = @('--headless')
if ($CheckDisplay) {
    $mode = @('--windowed', '--resolution', '1280x720')
}
$lines = & $Godot --path $project --log-file $log --audio-driver Dummy @mode --max-fps 60 --quit-after 1800 res://tools/quality/DialogueGate.tscn -- --uji-dialog 2>&1
$code = $LASTEXITCODE
$report = $lines | Out-String
Write-Output $report
if ($code -ne 0 -or $report -match '(?im)ERROR:|WARNING:|assertion failed|leaked at exit') {
    throw "Dialogue checks failed. See $log"
}
foreach ($marker in 'DIALOGUE_RESUME_OK','DIALOGUE_BAHULA_OK','DIALOGUE_GATE_EXIT_OK','DIALOGUE_GATE_PASSED') {
    if (-not $report.Contains($marker)) { throw "Missing $marker in $log" }
}
$expected = if ($CheckDisplay) { 4 } else { 1 }
if (([regex]::Matches($report, 'DIALOGUE_BOUNDS_OK \d+ lines / 30 portraits')).Count -ne $expected) {
    throw "Missing dialogue layout checks in $log"
}
