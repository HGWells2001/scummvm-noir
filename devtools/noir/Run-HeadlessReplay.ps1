param(
    [Parameter(Mandatory)][string]$ScummVM,
    [Parameter(Mandatory)][string]$Configuration,
    [Parameter(Mandatory)][string]$Baseline,
    [Parameter(Mandatory)][string]$Scenario,
    [Parameter(Mandatory)][string]$ScratchDirectory,
    [string]$RecorderTool = (Join-Path $PSScriptRoot '../event_recorder_tool.py'),
    [string[]]$EmbedSave = @(),
    [string]$ExtraPath,
    [string[]]$ExpectedMovie = @(),
    [string[]]$ExpectedScreenshot = @(),
    [string[]]$ExpectedCursor = @(),
    [switch]$ExtendIdle,
    [switch]$DumpScripts,
    [ValidateRange(1, 1800)][int]$TimeoutSeconds = 120
)

$ErrorActionPreference = 'Stop'
$exe = (Get-Item -LiteralPath $ScummVM).FullName
$template = (Get-Item -LiteralPath $Configuration).FullName
$baselinePath = (Get-Item -LiteralPath $Baseline).FullName
$scenarioPath = (Get-Item -LiteralPath $Scenario).FullName
$tool = (Get-Item -LiteralPath $RecorderTool).FullName
$scratch = (New-Item -ItemType Directory -Path $ScratchDirectory -Force).FullName
$run = (New-Item -ItemType Directory -Path (Join-Path $scratch ('noir-replay-' + [guid]::NewGuid()))).FullName
$config = Join-Path $run 'scummvm.ini'
$record = 'scenario.bin'
$stdout = Join-Path $run 'stdout.log'
$stderr = Join-Path $run 'stderr.log'
Copy-Item -LiteralPath $template -Destination $config

$spliceArgs = @($tool, 'splice', $baselinePath, $scenarioPath, (Join-Path $run $record), '--tail', '6000')
foreach ($save in $EmbedSave) {
    $spliceArgs += @('--embed-save', (Get-Item -LiteralPath $save).FullName)
}
if ($ExtendIdle) {
    $spliceArgs += '--extend-idle'
}
& python @spliceArgs
if ($LASTEXITCODE -ne 0) {
    throw "Could not prepare the replay. Run directory: $run"
}

$debugFlags = 'events,eventrec'
if ($ExpectedCursor.Count) {
    $debugFlags += ',images'
}
$arguments = @(
    "--config=`"$config`"", "--savepath=`"$run`"", "--screenshotpath=`"$run`"",
    '--gfx-mode=surfacesdl', '--debuglevel=2', "--debugflags=$debugFlags",
    '--record-mode=fast_playback', "--record-file-name=$record", 'noir-win-it'
)
if ($ExtraPath) {
    $extra = (Get-Item -LiteralPath $ExtraPath).FullName
    $arguments = @("--extrapath=`"$extra`"") + $arguments
}
if ($DumpScripts) {
    New-Item -ItemType Directory -Path (Join-Path $run 'dumps') | Out-Null
    $arguments = @('--dump-scripts') + $arguments
}

$videoDriver = $env:SDL_VIDEODRIVER
$audioDriver = $env:SDL_AUDIODRIVER
$proc = $null
try {
    $env:SDL_VIDEODRIVER = 'dummy'
    $env:SDL_AUDIODRIVER = 'dummy'
    $proc = Start-Process -FilePath $exe -WorkingDirectory $run -ArgumentList $arguments `
        -WindowStyle Hidden -PassThru -RedirectStandardOutput $stdout -RedirectStandardError $stderr
    $timer = [Diagnostics.Stopwatch]::StartNew()
    while ($timer.Elapsed.TotalSeconds -lt $TimeoutSeconds -and !$proc.WaitForExit(1000)) {
        if (Select-String -LiteralPath $stdout -SimpleMatch 'playback:action=post-quit reason=EOF' -Quiet) {
            break
        }
    }
    if ($proc.HasExited -and $proc.ExitCode -ne 0) {
        throw "ScummVM exited with code $($proc.ExitCode). Run directory: $run"
    }
    if (!(Select-String -LiteralPath $stdout -SimpleMatch 'playback:action=post-quit reason=EOF' -Quiet)) {
        throw "Replay ended before reaching the end of the record. Run directory: $run"
    }
} finally {
    if ($proc -and !$proc.HasExited) {
        Stop-Process -InputObject $proc
        $proc.WaitForExit()
    }
    $env:SDL_VIDEODRIVER = $videoDriver
    $env:SDL_AUDIODRIVER = $audioDriver
}

$movies = @(
    Select-String -LiteralPath $stdout -Pattern "Switching to movie '([^']+)'" |
        ForEach-Object { $_.Matches[0].Groups[1].Value }
)
$nextMovie = 0
foreach ($movie in $movies) {
    if ($nextMovie -lt $ExpectedMovie.Count -and $movie -ieq $ExpectedMovie[$nextMovie]) {
        $nextMovie++
    }
}
if ($nextMovie -ne $ExpectedMovie.Count) {
    throw "Expected transition to $($ExpectedMovie[$nextMovie]). Run directory: $run"
}
foreach ($name in $ExpectedScreenshot) {
    if ([IO.Path]::GetFileName($name) -ne $name -or !(Test-Path -LiteralPath (Join-Path $run $name) -PathType Leaf)) {
        throw "Missing screenshot $name. Run directory: $run"
    }
}
if ($ExpectedCursor.Count) {
    $cursorPattern = 'Cursor::readFromCast: setting cursor: member (\d+) of castLib (\d+), mask: member (\d+) of castLib (\d+)'
    $nextCursor = 0
    foreach ($match in (Select-String -LiteralPath $stdout -Pattern $cursorPattern)) {
        $imageMember, $imageLib, $maskMember, $maskLib = $match.Matches[0].Groups[1..4].Value
        $pair = "${imageLib}/${imageMember}:${maskLib}/${maskMember}"
        if ($pair -eq $ExpectedCursor[$nextCursor]) {
            $nextCursor++
            if ($nextCursor -eq $ExpectedCursor.Count) {
                break
            }
        }
    }
    if ($nextCursor -ne $ExpectedCursor.Count) {
        throw "Expected cursor $($ExpectedCursor[$nextCursor]). Run directory: $run"
    }
    if (Select-String -LiteralPath $stderr -Pattern 'Cursor::readFromCast: (No bitmap cast for cursor|Invalid bitmap mask)' -Quiet) {
        throw "A cursor bitmap could not be resolved. Run directory: $run"
    }
}
"PASS: Replay reached EOF and produced the expected evidence. Run directory: $run"
