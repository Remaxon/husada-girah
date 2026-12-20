param(
    [string]$Godot = 'C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe',
    [switch]$CheckDisplay
)
$project = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '../..')).Path
$log = Join-Path $project '.godot/results-headless.log'
$mode = @('--headless')
if ($CheckDisplay) {
    $log = Join-Path $project '.godot/results-gate.log'
    $mode = @('--windowed', '--resolution', '1280x720')
}
$lines = & $Godot --path $project --log-file $log --audio-driver Dummy @mode --max-fps 60 --quit-after 5400 res://tools/quality/ResultsGate.tscn -- --uji-results 2>&1
$code = $LASTEXITCODE
$report = $lines | Out-String
Write-Output $report
if ($code -ne 0 -or $report -match '(?im)ERROR:|WARNING:|assertion failed|leaked at exit') {
    throw "RESULTS checks failed. See $log"
}
foreach ($marker in 'RESULTS_CHAPTER_OK 1','RESULTS_CHAPTER_OK 2','RESULTS_CHAPTER_OK 3','RESULTS_CHAPTER_OK 4','RESULTS_GATE_PASSED') {
    if (-not $report.Contains($marker)) { throw "Missing $marker in $log" }
}
$expected = if ($CheckDisplay) { 3 } else { 0 }
if (([regex]::Matches($report, 'RESULTS_SIZE_OK')).Count -ne $expected) {
    throw "Missing RESULTS layout checks in $log"
}

