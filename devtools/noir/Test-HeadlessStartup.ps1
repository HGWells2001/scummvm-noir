param(
    [Parameter(Mandatory)][string]$ScummVM,
    [Parameter(Mandatory)][string]$GameDirectory,
    [Parameter(Mandatory)][string]$ScratchDirectory,
    [string]$ExtraPath
)

$ErrorActionPreference = 'Stop'
$executable = (Get-Item -LiteralPath $ScummVM).FullName
$game = (Get-Item -LiteralPath $GameDirectory).FullName
$scratch = (Get-Item -LiteralPath $ScratchDirectory).FullName
$run = (New-Item -ItemType Directory -Path (Join-Path $scratch ('noir-smoke-' + [guid]::NewGuid()))).FullName
$config = Join-Path $run 'scummvm.ini'

$addOutput = & $executable "--config=$config" "--path=$game" --add
if ($LASTEXITCODE -ne 0 -or !($addOutput -match 'GameID:\s+director:noir\s*$')) {
    throw "Adding the Italian Windows game failed. Run directory: $run"
}
if (!(Select-String -LiteralPath $config -Pattern '^language=it$' -Quiet)) {
    throw "The detected game language is not Italian. Run directory: $run"
}

$ini = Get-Content -LiteralPath $config
$ini = $ini -replace '^\[scummvm\]$', "[scummvm]`nenable_unsupported_game_warning=false"
$ini | Set-Content -LiteralPath $config -Encoding utf8

$videoDriver = $env:SDL_VIDEODRIVER
$audioDriver = $env:SDL_AUDIODRIVER
try {
    $env:SDL_VIDEODRIVER = 'dummy'
    $env:SDL_AUDIODRIVER = 'dummy'
    $arguments = @(
        "--config=`"$config`"", "--savepath=`"$run`"", '--gfx-mode=surfacesdl', '--debuglevel=2',
        '--debugflags=fewframesonly,screenshot', 'noir-win-it'
    )
    if ($ExtraPath) {
        $extra = (Get-Item -LiteralPath $ExtraPath).FullName
        $arguments = @("--extrapath=`"$extra`"") + $arguments
    }

    $stdout = Join-Path $run 'stdout.log'
    $stderr = Join-Path $run 'stderr.log'
    $proc = Start-Process -FilePath $executable -WorkingDirectory $run -ArgumentList $arguments `
        -WindowStyle Hidden -PassThru -RedirectStandardOutput $stdout -RedirectStandardError $stderr
    if (!$proc.WaitForExit(30000)) {
        Stop-Process -InputObject $proc
        throw "The early startup check timed out. Run directory: $run"
    }
    if ($proc.ExitCode -ne 0) {
        throw "ScummVM exited with code $($proc.ExitCode). Run directory: $run"
    }

    $frames = @(Get-ChildItem -LiteralPath (Join-Path $run 'dumps') -Filter 'NOIR.EXE-*.png')
    if (!$frames.Count) {
        throw "The original projector emitted no rendered frames. Run directory: $run"
    }
    "PASS: Italian Windows detection and $($frames.Count) early startup frames. Run directory: $run"
} finally {
    $env:SDL_VIDEODRIVER = $videoDriver
    $env:SDL_AUDIODRIVER = $audioDriver
}
