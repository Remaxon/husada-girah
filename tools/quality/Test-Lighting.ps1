param([string]$Godot = 'C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe', [switch]$CheckDisplay)
$project = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '../..')).Path
$log = Join-Path $project '.godot/lighting-check.log'
$mode = @('--headless','--max-fps','60')
if ($CheckDisplay) { $mode = @('--windowed','--resolution','1280x720','--disable-vsync') }
$lines = & $Godot @mode --path $project --log-file $log --audio-driver Dummy --quit-after 8500 res://tools/quality/LightingGate.tscn -- --uji-light 2>&1
$code = $LASTEXITCODE
$report = $lines | Out-String
Write-Output $report
if ($code -ne 0 -or $report -match '(?im)ERROR:|WARNING:|assertion failed|leaked at exit' -or -not $report.Contains('LIGHT_GATE_PASSED')) {
    throw "Lighting checks failed. See $log"
}
foreach ($chapter in 1..4) {
    if (-not $report.Contains("LIGHT_STAGE_OK $chapter")) { throw "Missing stage $chapter" }
    if ($CheckDisplay) {
        if ($report -notmatch "LIGHT_MEDIAN_US $chapter (\d+)") { throw "Missing timing for stage $chapter" }
        foreach ($shot in 'normal','near','wide','area') {
            $path = Join-Path $project ".godot/lighting/after_${chapter}_$shot.png"
            if (-not (Test-Path -LiteralPath $path)) { throw "Missing $path" }
        }
    }
}
