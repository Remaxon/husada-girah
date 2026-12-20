param([string]$Godot = 'C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe', [switch]$CheckDisplay)
$project = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '../..')).Path
$log = Join-Path $project '.godot/tutorial-check.log'
$mode = @('--headless')
if ($CheckDisplay) { $mode = @('--windowed','--resolution','1280x720') }
$lines = & $Godot @mode --path $project --log-file $log --audio-driver Dummy --max-fps 60 --quit-after 4000 res://tools/quality/TutorialGate.tscn -- --uji-tutorial 2>&1
$code = $LASTEXITCODE
$report = $lines | Out-String
Write-Output $report
if ($code -ne 0 -or $report -match '(?im)ERROR:|WARNING:|assertion failed|leaked at exit') {
    throw "Tutorial checks failed. See $log"
}
foreach ($marker in 'TUTORIAL_FUNCTIONAL_OK','TUTORIAL_WABAH_OK','TUTORIAL_RECOVERY_OK','TUTORIAL_VISUAL_OK','TUTORIAL_AUTOSAVE_OK','TUTORIAL_GATE_PASSED') {
    if (-not $report.Contains($marker)) { throw "Missing $marker in $log" }
}
