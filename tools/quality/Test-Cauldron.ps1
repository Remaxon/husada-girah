param(
    [string]$Godot = 'C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe',
    [switch]$CheckDisplay
)
$project = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '../..')).Path
$log = Join-Path $project '.godot/cauldron.log'
$mode = @('--headless')
if ($CheckDisplay) {
    $mode = @('--windowed', '--resolution', '1280x720')
}
$lines = & $Godot --path $project --log-file $log --audio-driver Dummy @mode --max-fps 60 --quit-after 5000 res://tools/quality/CauldronGate.tscn -- --uji-kuali 2>&1
$code = $LASTEXITCODE
$report = $lines | Out-String
Write-Output $report
if ($code -ne 0 -or $report -match '(?im)ERROR:|WARNING:|assertion failed|leaked at exit' -or
    -not $report.Contains('CAULDRON_GATE_PASSED 36') -or -not $report.Contains('CAULDRON_ACTIONS_OK')) {
    throw "Cauldron check failed. See $log"
}
foreach ($chapter in 1..4) {
    if (-not $report.Contains("CAULDRON_CHAPTER_OK $chapter")) { throw "Missing chapter $chapter checks in $log" }
}
if ($CheckDisplay -and ([regex]::Matches($report, 'CAULDRON_BOUNDS_OK')).Count -ne 4) {
    throw "Missing display checks in $log"
}
if (-not $CheckDisplay -and -not $report.Contains("CAULDRON_TEXT_OK 12300")) {
    throw "Missing mixture text checks in $log"
}
