param([switch]$NoPause)

$ErrorActionPreference = "Stop"
$serviceName = "localsend-hosts-sync"
$firewallName = "LocalSendHostsSync-UDP53317"
$root = $PSScriptRoot
$serviceExe = Join-Path $root "localsend-hosts-sync.exe"

$identity = [Security.Principal.WindowsIdentity]::GetCurrent()
$principal = [Security.Principal.WindowsPrincipal]::new($identity)
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    throw "Run uninstall.cmd as Administrator."
}

Push-Location $root
try {
    if (Get-Service -Name $serviceName -ErrorAction SilentlyContinue) {
        & $serviceExe stop

        $deadline = (Get-Date).AddSeconds(30)
        while ((Get-Date) -lt $deadline) {
            $service = Get-Service -Name $serviceName -ErrorAction SilentlyContinue
            if ($null -eq $service -or $service.Status -eq "Stopped") {
                break
            }
            Start-Sleep -Milliseconds 500
        }

        & $serviceExe uninstall
    }

    Get-NetFirewallRule -Name $firewallName -ErrorAction SilentlyContinue |
        Remove-NetFirewallRule
    Write-Host "Service and firewall rule removed."
}
finally {
    Pop-Location
    if (-not $NoPause) {
        Read-Host "Press Enter to close"
    }
}
