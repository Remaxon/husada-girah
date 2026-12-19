param(
    [string]$Godot = 'C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe',
    [switch]$CheckDisplay
)

# Use the Godot editor executable after importing the project.
$project = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '../..')).Path
$log = Join-Path $project '.godot/field-book.log'
$mode = @('--headless')
$flags = @('--uji-field-book')
if ($CheckDisplay) {
    $mode = @('--windowed', '--resolution', '1280x720')
    $flags += '--uji-panel-sizes'
}
$lines = & $Godot --path $project --log-file $log --audio-driver Dummy @mode --max-fps 60 --quit-after 9600 res://tools/quality/FieldBookGate.tscn -- @flags 2>&1
$code = $LASTEXITCODE
$report = $lines | Out-String
Write-Output $report
if ($code -ne 0 -or $report -match '(?im)ERROR:|WARNING:|assertion failed|leaked at exit' -or
    -not $report.Contains('FIELD_BOOK_GATE_PASSED')) {
    throw "FieldBook check failed. See $log"
}
foreach ($chapter in 1..4) {
    if (-not $report.Contains("FIELD_HANDOFF_OK $chapter") -or -not $report.Contains("FIELD_CHAPTER_OK $chapter")) {
        throw "Missing chapter $chapter checks in $log"
    }
}
if (-not $report.Contains("FIELD_PHASE_OK 3")) { throw "Missing final boss phase check in $log" }
