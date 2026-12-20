param([string]$Godot = 'C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe', [switch]$CheckDisplay)
$project = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '../..')).Path
$log = Join-Path $project '.godot/hero-look-check.log'
$mode = @('--headless','--max-fps','60')
if ($CheckDisplay) { $mode = @('--windowed','--resolution','1280x720','--disable-vsync') }
$lines = & $Godot @mode --path $project --log-file $log --audio-driver Dummy --quit-after 6500 res://tools/quality/HeroLookGate.tscn -- --uji-heroes 2>&1
$code = $LASTEXITCODE
$report = $lines | Out-String
Write-Output $report
if ($code -ne 0 -or $report -match '(?im)ERROR:|WARNING:|assertion failed|leaked at exit') {
    throw "Hero checks failed. See $log"
}
foreach ($marker in 'HERO_STAGE_OK 1','HERO_STAGE_OK 2','HERO_STAGE_OK 3','HERO_STAGE_OK 4','HERO_LOOK_PASSED') {
    if (-not $report.Contains($marker)) { throw "Missing $marker in $log" }
}
if ($CheckDisplay) {
    foreach ($name in 'before','after') {
        if ($report -notmatch "HERO_MEDIAN_US $name (\d+)") { throw "Missing timing for $name" }
        foreach ($chapter in 1..4) {
            foreach ($angle in 0,90,180) {
                $file = Join-Path $project ".godot/hero-look/${name}_${chapter}_$angle.png"
                if (-not (Test-Path -LiteralPath $file)) { throw "Missing $file" }
            }
        }
    }
}
