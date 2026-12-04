param([switch]$NoPause)

$ErrorActionPreference = "Stop"
$serviceName = "localsend-hosts-sync"
$firewallName = "LocalSendHostsSync-UDP53317"
$root = $PSScriptRoot
$serviceExe = Join-Path $root "localsend-hosts-sync.exe"
$appExe = Join-Path $root "app\localsend-hosts-sync-core.exe"

$identity = [Security.Principal.WindowsIdentity]::GetCurrent()
$principal = [Security.Principal.WindowsPrincipal]::new($identity)
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    throw "Run install.cmd as Administrator."
}

function Wait-ServiceStopped {
    param([string]$Name, [int]$TimeoutSeconds = 30)

    $deadline = (Get-Date).AddSeconds($TimeoutSeconds)
    while ((Get-Date) -lt $deadline) {
        $service = Get-Service -Name $Name -ErrorAction SilentlyContinue
        if ($null -eq $service -or $service.Status -eq "Stopped") {
            return
        }
        Start-Sleep -Milliseconds 500
    }
    throw "Service did not stop within $TimeoutSeconds seconds: $Name"
}

Push-Location $root
try {
    if (Get-Service -Name $serviceName -ErrorAction SilentlyContinue) {
        & $serviceExe stop
        Wait-ServiceStopped -Name $serviceName
        & $serviceExe uninstall
    }

    & $serviceExe install
    if ($LASTEXITCODE -ne 0) {
        throw "Service installation failed with exit code: $LASTEXITCODE"
    }

    Get-NetFirewallRule -Name $firewallName -ErrorAction SilentlyContinue |
        Remove-NetFirewallRule
    New-NetFirewallRule `
        -Name $firewallName `
        -DisplayName "LocalSend Hosts Sync (UDP 53317)" `
        -Direction Inbound `
        -Action Allow `
        -Protocol UDP `
        -LocalPort 53317 `
        -Program $appExe `
        -Profile Any | Out-Null

    & $serviceExe start
    if ($LASTEXITCODE -ne 0) {
        throw "Service startup failed with exit code: $LASTEXITCODE"
    }

    $service = Get-Service -Name $serviceName
    Write-Host "Installation completed: $($service.Status)"
    Write-Host "Log directory: $(Join-Path $root 'logs')"
}
finally {
    Pop-Location
    if (-not $NoPause) {
        Read-Host "Press Enter to close"
    }
}
