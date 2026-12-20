param(
    [string]$Godot = 'C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe',
    [switch]$CheckDisplay
)
$project = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '../..')).Path
$log = Join-Path $project '.godot/hud-headless.log'
$mode = @('--headless')
if ($CheckDisplay) {
    $log = Join-Path $project '.godot/hud-gate.log'
    $mode = @('--windowed', '--resolution', '1280x720')
}
$lines = & $Godot --path $project --log-file $log --audio-driver Dummy @mode --max-fps 60 --quit-after 1800 res://tools/quality/HudGate.tscn -- --uji-hud 2>&1
$code = $LASTEXITCODE
$report = $lines | Out-String
Write-Output $report
if ($code -ne 0 -or $report -match '(?im)ERROR:|WARNING:|assertion failed|leaked at exit') {
    throw "HUD checks failed. See $log"
}
foreach ($marker in 'HUD_CHAPTER_OK 1','HUD_CHAPTER_OK 2','HUD_CHAPTER_OK 3','HUD_CHAPTER_OK 4','HUD_GATE_PASSED') {
    if (-not $report.Contains($marker)) { throw "Missing $marker in $log" }
}
$expected = if ($CheckDisplay) { 3 } else { 0 }
if (([regex]::Matches($report, 'HUD_SIZE_OK')).Count -ne $expected) {
    throw "Missing HUD layout checks in $log"
}

