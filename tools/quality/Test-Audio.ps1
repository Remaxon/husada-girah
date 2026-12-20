param(
    [string]$Godot = 'C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe'
)

$project = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '../..')).Path
$log = Join-Path $project '.godot/audio-gate.log'
$lines = & $Godot --path $project --log-file $log --audio-driver Dummy --headless --max-fps 60 --quit-after 3600 res://tools/quality/AudioGate.tscn -- --uji-audio 2>&1
$code = $LASTEXITCODE
$report = $lines | Out-String
Write-Output $report
if ($code -ne 0 -or $report -match '(?im)ERROR:|WARNING:|assertion failed|leaked at exit') {
    throw "Audio checks failed. See $log"
}
foreach ($marker in 'AUDIO_STAGE1_OK', 'AUDIO_STAGE2_OK', 'AUDIO_STAGE3_OK', 'AUDIO_STAGE4_OK', 'AUDIO_MENU_OK', 'AUDIO_GATE_PASSED') {
    if (-not $report.Contains($marker)) {
        throw "Missing $marker in $log"
    }
}
