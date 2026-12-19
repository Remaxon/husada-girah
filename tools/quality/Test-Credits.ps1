param(
    [string]$Godot = 'C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe',
    [switch]$CheckDisplay
)

# Use the Godot editor executable after importing the project.
$project = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '../..')).Path
$log = Join-Path $project '.godot/credits-check.log'
$mode = @('--headless')
$flags = @('--uji-credits')
if ($CheckDisplay) {
    $mode = @('--windowed', '--resolution', '1280x720')
    $flags += '--uji-credit-sizes'
}
$lines = & $Godot --path $project --log-file $log --audio-driver Dummy @mode --max-fps 60 --quit-after 1800 res://tools/quality/CreditsGate.tscn -- @flags 2>&1
$code = $LASTEXITCODE
$report = $lines | Out-String
Write-Output $report
if ($code -ne 0 -or $report -match '(?im)ERROR:|WARNING:|assertion failed|leaked at exit' -or
    -not $report.Contains('CREDITS_GATE_PASSED')) {
    throw "Credits check failed. See $log"
}
