param(
    [string]$Godot = 'C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe',
    [switch]$CheckDisplay
)

# Use the Godot editor executable after importing the project.
$project = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '../..')).Path
$log = Join-Path $project '.godot/archive-check.log'
$mode = @('--headless')
$flags = @('--uji-panels')
if ($CheckDisplay) {
    $mode = @('--windowed', '--resolution', '1280x720')
    $flags += '--uji-panel-sizes'
}
$lines = & $Godot --path $project --log-file $log --audio-driver Dummy @mode --max-fps 60 --quit-after 4600 res://tools/quality/ArchiveGate.tscn -- @flags 2>&1
$code = $LASTEXITCODE
$report = $lines | Out-String
Write-Output $report
if ($code -ne 0 -or $report -match '(?im)ERROR:|WARNING:|assertion failed|leaked at exit' -or
    -not $report.Contains('ARCHIVE_GATE_PASSED')) {
    throw "Archive check failed. See $log"
}
