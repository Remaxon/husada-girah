param([string]$Godot = 'C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe')

# Run with the editor executable (debug assertions enabled), after project import.
$project = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '../..')).Path
$checks = @{
    write = @('WRITE_CHAPTER_OK 1','WRITE_CHAPTER_OK 2','WRITE_CHAPTER_OK 3','WRITE_CHAPTER_OK 4','AUTOSAVE_WRITE_OK')
    read = @('READ_CHAPTER_OK 1','READ_CHAPTER_OK 2','READ_CHAPTER_OK 3','READ_CHAPTER_OK 4','RETRY_OK','AUTOSAVE_READ_OK')
    regression = @('RECOVERY_OK','LEGACY_OK','NEW_GAME_OK','MENU_OK','VICTORY_OK','CARRY_OK','DEFEAT_OK','AUTOSAVE_REGRESSION_OK')
}
foreach ($mode in 'write','read','regression') {
    $log = Join-Path $project ".godot/autosave-$mode.log"
    $lines = & $Godot --headless --path $project --audio-driver Dummy --log-file $log --max-fps 90 --quit-after 7500 res://tools/quality/AutosaveGate.tscn -- "--uji-save-$mode" 2>&1
    $code = $LASTEXITCODE
    $report = $lines | Out-String
    Write-Output $report
    if ($code -ne 0 -or $report -match '(?im)ERROR:|WARNING:|assertion failed|leaked at exit') {
        throw "Autosave $mode failed. See $log"
    }
    foreach ($marker in $checks[$mode]) {
        if (-not $report.Contains($marker)) { throw "Missing $marker in $log" }
    }
}
Write-Output 'AUTOSAVE_QUALITY_GATE_PASSED'
