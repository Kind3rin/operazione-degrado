param(
    [string]$GodotPath = "",
    [int]$Port = 3107
)

$ErrorActionPreference = "Stop"
if ([string]::IsNullOrWhiteSpace($GodotPath)) {
    $godotCommand = Get-Command godot -ErrorAction SilentlyContinue
    if ($null -eq $godotCommand) {
        throw "Godot non trovato. Passa -GodotPath con il percorso dell'eseguibile 4.4.x."
    }
    $GodotPath = $godotCommand.Source
}
$repo = Split-Path -Parent $PSScriptRoot
$runDir = Join-Path ([System.IO.Path]::GetTempPath()) ("operazione-degrado-e2e-" + [guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $runDir | Out-Null

$roomFile = Join-Path $runDir "room.txt"
$hostResult = Join-Path $runDir "host-result.txt"
$guestResult = Join-Path $runDir "guest-result.txt"
$server = $null
$hostClient = $null
$guestClient = $null

try {
    Push-Location (Join-Path $repo "server")
    try {
        & npm.cmd run build
        if ($LASTEXITCODE -ne 0) {
            throw "Build server fallita"
        }
    } finally {
        Pop-Location
    }

    $env:PORT = [string]$Port
    $env:HOST = "127.0.0.1"
    $server = Start-Process -FilePath "node" -ArgumentList "dist/index.js" `
        -WorkingDirectory (Join-Path $repo "server") `
        -RedirectStandardOutput (Join-Path $runDir "server.out.log") `
        -RedirectStandardError (Join-Path $runDir "server.err.log") `
        -WindowStyle Hidden -PassThru

    $ready = $false
    for ($attempt = 0; $attempt -lt 50; $attempt += 1) {
        try {
            $response = Invoke-WebRequest -Uri "http://127.0.0.1:$Port/health" -UseBasicParsing -TimeoutSec 1
            if ($response.StatusCode -eq 200) {
                $ready = $true
                break
            }
        } catch {
        }
        Start-Sleep -Milliseconds 100
    }
    if (-not $ready) {
        throw "Server locale non pronto"
    }

    $env:OPERAZIONE_DEGRADO_SERVER = "ws://127.0.0.1:$Port/ws"
    $hostArguments = @(
        "--headless", "--path", "game", "--script", "res://tests/multiplayer_probe.gd", "--",
        "--role=host", "--room-file=$roomFile", "--result-file=$hostResult"
    )
    $hostClient = Start-Process -FilePath $GodotPath -ArgumentList $hostArguments `
        -WorkingDirectory $repo `
        -RedirectStandardOutput (Join-Path $runDir "host.out.log") `
        -RedirectStandardError (Join-Path $runDir "host.err.log") `
        -WindowStyle Hidden -PassThru

    for ($attempt = 0; $attempt -lt 100 -and -not (Test-Path -LiteralPath $roomFile); $attempt += 1) {
        Start-Sleep -Milliseconds 100
    }
    if (-not (Test-Path -LiteralPath $roomFile)) {
        throw "Host non ha creato il codice stanza"
    }

    $guestArguments = @(
        "--headless", "--path", "game", "--script", "res://tests/multiplayer_probe.gd", "--",
        "--role=guest", "--room-file=$roomFile", "--result-file=$guestResult"
    )
    $guestClient = Start-Process -FilePath $GodotPath -ArgumentList $guestArguments `
        -WorkingDirectory $repo `
        -RedirectStandardOutput (Join-Path $runDir "guest.out.log") `
        -RedirectStandardError (Join-Path $runDir "guest.err.log") `
        -WindowStyle Hidden -PassThru

    if (-not $guestClient.WaitForExit(20000)) {
        throw "Timeout guest Godot"
    }
    $guestClient.WaitForExit()
    $guestClient.Refresh()
    if (-not $hostClient.WaitForExit(20000)) {
        throw "Timeout host Godot"
    }
    $hostClient.WaitForExit()
    $hostClient.Refresh()

    $hostText = if (Test-Path -LiteralPath $hostResult) { Get-Content -LiteralPath $hostResult -Raw } else { "" }
    $guestText = if (Test-Path -LiteralPath $guestResult) { Get-Content -LiteralPath $guestResult -Raw } else { "" }
    Write-Output "E2E logs: $runDir"
    Write-Output "Host: $hostText"
    Write-Output "Guest: $guestText"
    if ($hostText -notmatch "^OK host " -or $guestText -notmatch "^OK guest ") {
        Get-Content -LiteralPath (Join-Path $runDir "host.err.log"), (Join-Path $runDir "guest.err.log") `
            -ErrorAction SilentlyContinue
        throw "Test multiplayer E2E fallito"
    }
} finally {
    foreach ($process in @($guestClient, $hostClient, $server)) {
        if ($null -ne $process -and -not $process.HasExited) {
            Stop-Process -Id $process.Id -Force
        }
    }
    $env:PORT = $null
    $env:HOST = $null
    $env:OPERAZIONE_DEGRADO_SERVER = $null
}
