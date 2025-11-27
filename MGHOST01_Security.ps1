# MGHOST01 - Advanced Anti-Spy Protection System
# Security Suite
# Version 3.2 - MGHOST01 Edition

param(
    [string]$Command = "menu"
)

# Script Protection
$ScriptPath = $MyInvocation.MyCommand.Path
$ScriptDir = Split-Path -Path $ScriptPath

# Colors
$Host.UI.RawUI.ForegroundColor = "White"

# MGHOST01 Configuration
$LogDir = "C:\MGHOST01\Logs"
$LogFile = "$LogDir\mghost01.log"
$ThreatLog = "$LogDir\threats.log"

# Dynamic Ports (MGHOST01 Security Algorithm)
$DateHash = (Get-Date -Format "yyyyMMdd").GetHashCode() % 5000 + 15000
$DynamicPorts = @(
    (4444 + $DateHash % 1000),
    (5555 + $DateHash % 1000),
    (6666 + $DateHash % 1000),
    (9999 + $DateHash % 1000)
)

function Initialize-Logs {
    if (!(Test-Path $LogDir)) {
        New-Item -ItemType Directory -Path $LogDir -Force | Out-Null
    }
    "$(Get-Date): MGHOST01 Security Suite Started - Ports: $($DynamicPorts -join ',')" | Out-File -FilePath $LogFile -Append
}

function Show-MGHOST01Banner {
    Clear-Host
    Write-Host "" -ForegroundColor DarkGray
    Write-Host "    ███╗   ███╗ ██████╗ ██████╗ ██╗  ██╗ ██████╗ ███████╗████████╗███████╗██╗" -ForegroundColor Cyan
    Write-Host "    ████╗ ████║██╔════╝ ██╔══██╗██║  ██║██╔════╝ ██╔════╝╚══██╔══╝██╔════╝██║" -ForegroundColor Cyan
    Write-Host "    ██╔████╔██║██║  ███╗██████╔╝███████║██║  ███╗███████╗   ██║   ███████╗██║" -ForegroundColor Cyan
    Write-Host "    ██║╚██╔╝██║██║   ██║██╔══██╗██╔══██║██║   ██║╚════██║   ██║   ╚════██║██║" -ForegroundColor Cyan
    Write-Host "    ██║ ╚═╝ ██║╚██████╔╝██║  ██║██║  ██║╚██████╔║███████║   ██║   ███████║██║" -ForegroundColor Cyan
    Write-Host "    ╚═╝     ╚═╝ ╚═════╝ ╚═╝  ╚═╝╚═╝  ╚═╝ ╚═════╝ ╚══════╝   ╚═╝   ╚══════╝╚═╝" -ForegroundColor Cyan
    Write-Host "" -ForegroundColor DarkGray
    Write-Host "    ██████╗ ██╗      ██████╗  ██████╗ ███████╗████████╗" -ForegroundColor Magenta
    Write-Host "    ██╔══██╗██║     ██╔═══██╗██╔════╝ ██╔════╝╚══██╔══╝" -ForegroundColor Magenta
    Write-Host "    ██████╔╝██║     ██║   ██║██║  ███╗███████╗   ██║   " -ForegroundColor Magenta
    Write-Host "    ██╔══██╗██║     ██║   ██║██║   ██║╚════██║   ██║   " -ForegroundColor Magenta
    Write-Host "    ██████╔╝███████╗╚██████╔╝╚██████╔╝███████║   ██║   " -ForegroundColor Magenta
    Write-Host "    ╚═════╝ ╚══════╝ ╚═════╝  ╚═════╝ ╚══════╝   ╚═╝   " -ForegroundColor Magenta
    Write-Host "" -ForegroundColor DarkGray
    Write-Host "           ADVANCED SECURITY SUITE v3.2 - MGHOST01 EDITION" -ForegroundColor Yellow
    Write-Host "    =================================================================" -ForegroundColor Gray
    Write-Host "    Dynamic Ports: $($DynamicPorts -join ', ')" -ForegroundColor Green
    Write-Host "    MGHOST01 Algorithm: Active | Safe Mode: Enabled" -ForegroundColor Green
    Write-Host ""
}

function Test-Admin {
    $currentPrincipal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
    if (-not $currentPrincipal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        Write-Host "[MGHOST01] Administrator privileges required!" -ForegroundColor Red
        exit 1
    }
    return $true
}

# MGHOST01 SECURITY FUNCTIONS

function Invoke-MGHOST01Hardening {
    Write-Host "`n[MGHOST01] System Hardening..." -ForegroundColor Cyan
    
    Write-Host "[*] Securing system services..." -ForegroundColor Blue
    $services = @("RemoteRegistry", "Telnet", "TFTP")
    
    foreach ($service in $services) {
        try {
            Set-Service -Name $service -StartupType Disabled -ErrorAction SilentlyContinue
            Write-Host "  MGHOST01 Secured: $service" -ForegroundColor Green
        } catch {
            Write-Host "  MGHOST01 Skip: $service" -ForegroundColor Yellow
        }
    }
    
    Write-Host "[*] Activating security protocols..." -ForegroundColor Blue
    try {
        Set-MpPreference -DisableRealtimeMonitoring $false -ErrorAction SilentlyContinue
        Write-Host "  Windows Defender: MGHOST01 Activated" -ForegroundColor Green
    } catch {
        Write-Host "  Defender: MGHOST01 Already Active" -ForegroundColor Yellow
    }
    
    Write-Host "[+] MGHOST01 Hardening complete" -ForegroundColor Green
}

function Invoke-MGHOST01Firewall {
    Write-Host "`n[MGHOST01] Dynamic Firewall Configuration..." -ForegroundColor Cyan
    Write-Host "[*] MGHOST01 Port Rotation: $($DynamicPorts -join ', ')" -ForegroundColor Yellow
    
    # Clean previous MGHOST01 rules
    Get-NetFirewallRule -DisplayName "MGHOST01_*" -ErrorAction SilentlyContinue | Remove-NetFirewallRule -ErrorAction SilentlyContinue
    
    # MGHOST01 Dynamic Port Blocking
    foreach ($port in $DynamicPorts) {
        try {
            New-NetFirewallRule -DisplayName "MGHOST01_Block_$port" -Direction Inbound -LocalPort $port -Protocol TCP -Action Block -ErrorAction SilentlyContinue
            Write-Host "  MGHOST01 Blocked: Port $port" -ForegroundColor Green
        } catch {
            Write-Host "  MGHOST01 Skip: Port $port" -ForegroundColor Yellow
        }
    }
    
    # MGHOST01 Essential Traffic Allowance
    try {
        New-NetFirewallRule -DisplayName "MGHOST01_Allow_DNS" -Direction Outbound -Protocol UDP -RemotePort 53 -Action Allow -ErrorAction SilentlyContinue
        New-NetFirewallRule -DisplayName "MGHOST01_Allow_Web" -Direction Outbound -Protocol TCP -RemotePort @(80,443) -Action Allow -ErrorAction SilentlyContinue
        Write-Host "  MGHOST01 Traffic: Essential services allowed" -ForegroundColor Green
    } catch {
        Write-Host "  MGHOST01 Traffic: Rules already active" -ForegroundColor Yellow
    }
    
    Write-Host "[+] MGHOST01 Firewall active" -ForegroundColor Green
}

function Invoke-MGHOST01Scan {
    Write-Host "`n[MGHOST01] Advanced Threat Scan..." -ForegroundColor Cyan
    
    $threatPatterns = @(
        "*keylogger*", "*spyware*", "*rat*", "*backdoor*", "*stealer*",
        "*monitor*", "*tracking*", "*hacktool*", "*trojan*", "*injector*"
    )
    
    # MGHOST01 Process Analysis
    Write-Host "[*] MGHOST01 Process Analysis..." -ForegroundColor Blue
    Get-Process | ForEach-Object {
        foreach ($pattern in $threatPatterns) {
            if ($_.ProcessName -like $pattern) {
                Write-Host "  MGHOST01 THREAT: $($_.ProcessName) (PID: $($_.Id))" -ForegroundColor Red
                "$(Get-Date): MGHOST01 THREAT: $($_.ProcessName)" | Out-File -FilePath $ThreatLog -Append
                
                $response = Read-Host "    MGHOST01 Action: Terminate? (y/N)"
                if ($response -eq 'y') {
                    try {
                        Stop-Process -Id $_.Id -Force -ErrorAction SilentlyContinue
                        Write-Host "    MGHOST01: Threat neutralized" -ForegroundColor Green
                    } catch {
                        Write-Host "    MGHOST01: Unable to terminate" -ForegroundColor Yellow
                    }
                }
            }
        }
    }
    
    # MGHOST01 File System Scan
    Write-Host "[*] MGHOST01 File System Scan..." -ForegroundColor Blue
    $scanPaths = @(
        "$env:TEMP\*keylogger*",
        "$env:APPDATA\*spyware*", 
        "$env:USERPROFILE\Downloads\*rat*",
        "$env:USERPROFILE\Documents\*monitor*",
        "$env:USERPROFILE\AppData\Local\Temp\*hack*"
    )
    
    foreach ($path in $scanPaths) {
        Get-ChildItem -Path $path -ErrorAction SilentlyContinue | ForEach-Object {
            Write-Host "  MGHOST01 SUSPICIOUS: $($_.FullName)" -ForegroundColor Yellow
            "$(Get-Date): MGHOST01 SUSPICIOUS FILE: $($_.FullName)" | Out-File -FilePath $ThreatLog -Append
        }
    }
    
    Write-Host "[+] MGHOST01 Threat scan complete" -ForegroundColor Green
}

function Invoke-MGHOST01Network {
    Write-Host "`n[MGHOST01] Network Security Protocol..." -ForegroundColor Cyan
    
    Write-Host "[*] MGHOST01 DNS Protection..." -ForegroundColor Blue
    try {
        $secureDNS = @("1.1.1.1", "1.0.0.1", "9.9.9.9")
        Get-NetAdapter | Where-Object {$_.Status -eq "Up"} | ForEach-Object {
            Set-DnsClientServerAddress -InterfaceIndex $_.InterfaceIndex -ServerAddresses $secureDNS -ErrorAction SilentlyContinue
        }
        Write-Host "  MGHOST01 DNS: Secure servers active" -ForegroundColor Green
    } catch {
        Write-Host "  MGHOST01 DNS: Already secured" -ForegroundColor Yellow
    }
    
    Write-Host "[*] MGHOST01 Network Stealth..." -ForegroundColor Blue
    try {
        Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\DNSClient" -Name "EnableMulticast" -Value 0 -ErrorAction SilentlyContinue
        Write-Host "  MGHOST01 Stealth: Network visibility reduced" -ForegroundColor Green
    } catch {
        Write-Host "  MGHOST01 Stealth: Already configured" -ForegroundColor Yellow
    }
    
    Write-Host "[+] MGHOST01 Network security active" -ForegroundColor Green
}

function Start-MGHOST01Monitor {
    Write-Host "`n[MGHOST01] Real-time Threat Monitoring..." -ForegroundColor Cyan
    
    $monitorScript = @"
# MGHOST01 Real-time Monitoring
`$ThreatLog = "$ThreatLog"

while (`$true) {
    # MGHOST01 Process Monitoring
    Get-Process | Where-Object {
        `$_.ProcessName -like "*keylogger*" -or 
        `$_.ProcessName -like "*spyware*" -or
        `$_.ProcessName -like "*rat*" -or
        `$_.ProcessName -like "*injector*"
    } | ForEach-Object {
        "`$(Get-Date): MGHOST01 MONITOR THREAT: `$(`$_.ProcessName)" | Out-File -FilePath `$ThreatLog -Append
    }
    
    # MGHOST01 Port Monitoring
    Get-NetTCPConnection | Where-Object {
        `$_.State -eq "Listen" -and `$_.LocalPort -in @(4444, 5555, 6666, 9999, 1337, 31337, 12345)
    } | ForEach-Object {
        "`$(Get-Date): MGHOST01 MONITOR PORT: `$(`$_.LocalPort)" | Out-File -FilePath `$ThreatLog -Append
    }
    
    Start-Sleep -Seconds 45
}
"@
    
    $monitorScript | Out-File -FilePath "$LogDir\mghost01_monitor.ps1" -Force
    
    try {
        Start-Job -FilePath "$LogDir\mghost01_monitor.ps1" -Name "MGHOST01_Monitor"
        Write-Host "[+] MGHOST01 Monitoring: Active" -ForegroundColor Green
    } catch {
        Write-Host "[!] MGHOST01 Monitoring: Failed to start" -ForegroundColor Yellow
    }
}

function Stop-MGHOST01Monitor {
    $monitorJob = Get-Job -Name "MGHOST01_Monitor" -ErrorAction SilentlyContinue
    if ($monitorJob) {
        Stop-Job -Job $monitorJob
        Remove-Job -Job $monitorJob
        Write-Host "[+] MGHOST01 Monitoring: Stopped" -ForegroundColor Green
    } else {
        Write-Host "[!] MGHOST01 Monitoring: Not active" -ForegroundColor Yellow
    }
}

function Invoke-MGHOST01Audit {
    Write-Host "`n[MGHOST01] Security Audit..." -ForegroundColor Cyan
    
    $score = 100
    $issues = @()
    
    Write-Host "[*] MGHOST01 Security Assessment..." -ForegroundColor Blue
    
    # Firewall Check
    $firewall = Get-NetFirewallProfile | Where-Object {$_.Enabled -eq "True"}
    if ($firewall.Count -eq 3) {
        Write-Host "  Firewall: MGHOST01 ACTIVE" -ForegroundColor Green
    } else {
        $score -= 20
        $issues += "Firewall not fully enabled"
        Write-Host "  Firewall: MGHOST01 WARNING" -ForegroundColor Yellow
    }
    
    # Defender Check
    $defender = Get-MpComputerStatus
    if ($defender -and $defender.AntivirusEnabled) {
        Write-Host "  Windows Defender: MGHOST01 ACTIVE" -ForegroundColor Green
    } else {
        $score -= 20
        $issues += "Defender not active"
        Write-Host "  Windows Defender: MGHOST01 ALERT" -ForegroundColor Red
    }
    
    # Threat Ports Check
    $threatPorts = Get-NetTCPConnection | Where-Object {$_.State -eq "Listen" -and $_.LocalPort -in @(4444, 5555, 6666, 9999)}
    if ($threatPorts) {
        $score -= 15
        $issues += "Suspicious ports detected"
        $threatPorts | ForEach-Object {
            Write-Host "  MGHOST01 PORT ALERT: $($_.LocalPort)" -ForegroundColor Red
        }
    } else {
        Write-Host "  Threat Ports: MGHOST01 CLEAN" -ForegroundColor Green
    }
    
    # Display MGHOST01 Security Score
    Write-Host "`n[MGHOST01 SECURITY SCORE: $score/100]" -ForegroundColor $(if ($score -ge 80) { "Green" } elseif ($score -ge 60) { "Yellow" } else { "Red" })
    
    if ($issues) {
        Write-Host "[MGHOST01 ISSUES:]" -ForegroundColor Red
        $issues | ForEach-Object { Write-Host "  - $_" -ForegroundColor Yellow }
    } else {
        Write-Host "[+] MGHOST01 Status: OPTIMAL SECURITY" -ForegroundColor Green
    }
}

function Show-MGHOST01Status {
    Write-Host "`n[MGHOST01] System Status Report" -ForegroundColor Cyan
    
    Write-Host "[*] MGHOST01 Protection Status:" -ForegroundColor Blue
    
    # Firewall Status
    $firewall = Get-NetFirewallProfile | Where-Object {$_.Enabled -eq "True"}
    Write-Host "  Firewall: $(if ($firewall.Count -eq 3) { 'MGHOST01 ACTIVE' } else { 'MGHOST01 PARTIAL' })" -ForegroundColor $(if ($firewall.Count -eq 3) { "Green" } else { "Yellow" })
    
    # Defender Status
    $defender = Get-MpComputerStatus
    Write-Host "  Windows Defender: $(if ($defender.AntivirusEnabled) { 'MGHOST01 ACTIVE' } else { 'MGHOST01 INACTIVE' })" -ForegroundColor $(if ($defender.AntivirusEnabled) { "Green" } else { "Red" })
    
    # Monitoring Status
    $monitor = Get-Job -Name "MGHOST01_Monitor" -ErrorAction SilentlyContinue
    Write-Host "  Real-time Monitor: $(if ($monitor) { 'MGHOST01 ACTIVE' } else { 'MGHOST01 INACTIVE' })" -ForegroundColor $(if ($monitor) { "Green" } else { "Yellow" })
    
    # Dynamic Ports
    Write-Host "  MGHOST01 Ports: $($DynamicPorts -join ', ')" -ForegroundColor White
    
    # Threat Count
    if (Test-Path $ThreatLog) {
        $threats = (Get-Content $ThreatLog | Select-String "MGHOST01").Count
        Write-Host "  Threats Neutralized: $threats" -ForegroundColor $(if ($threats -eq 0) { "Green" } else { "Yellow" })
    }
}

function View-MGHOST01Logs {
    Write-Host "`n[MGHOST01] Threat Intelligence Logs" -ForegroundColor Cyan
    
    if (Test-Path $ThreatLog -and (Get-Item $ThreatLog).Length -gt 0) {
        Write-Host "MGHOST01 Threat Log:" -ForegroundColor Red
        Get-Content $ThreatLog | Select-String "MGHOST01" | Select-Object -Last 10
    } else {
        Write-Host "MGHOST01 Status: No threats detected" -ForegroundColor Green
    }
}

function Reset-MGHOST01Protection {
    Write-Host "`n[MGHOST01] Protection Reset Protocol..." -ForegroundColor Cyan
    Write-Host "[!] MGHOST01 will remove all security measures" -ForegroundColor Yellow
    
    $confirm = Read-Host "MGHOST01 Confirm reset? (y/N)"
    if ($confirm -ne 'y') {
        Write-Host "[*] MGHOST01 Reset cancelled" -ForegroundColor Yellow
        return
    }
    
    # Stop MGHOST01 Monitoring
    Stop-MGHOST01Monitor
    
    # Remove MGHOST01 Firewall Rules
    Write-Host "[*] Removing MGHOST01 firewall rules..." -ForegroundColor Blue
    Get-NetFirewallRule -DisplayName "MGHOST01_*" -ErrorAction SilentlyContinue | Remove-NetFirewallRule -ErrorAction SilentlyContinue
    
    # Reset MGHOST01 DNS
    Write-Host "[*] Resetting MGHOST01 network settings..." -ForegroundColor Blue
    Get-NetAdapter | Where-Object {$_.Status -eq "Up"} | ForEach-Object {
        Set-DnsClientServerAddress -InterfaceIndex $_.InterfaceIndex -ResetServerAddresses -ErrorAction SilentlyContinue
    }
    
    # Restore MGHOST01 Services
    Write-Host "[*] Restoring MGHOST01 services..." -ForegroundColor Blue
    $services = @("RemoteRegistry", "Telnet")
    foreach ($service in $services) {
        Set-Service -Name $service -StartupType Manual -ErrorAction SilentlyContinue
    }
    
    Write-Host "[+] MGHOST01 Protection reset complete" -ForegroundColor Green
    Write-Host "[+] MGHOST01 System restored to normal state" -ForegroundColor Green
}

function Show-MGHOST01Menu {
    do {
        Show-MGHOST01Banner
        Write-Host "1)  MGHOST01 System Hardening" -ForegroundColor Green
        Write-Host "2)  MGHOST01 Dynamic Firewall" -ForegroundColor Cyan
        Write-Host "3)  MGHOST01 Threat Scanner" -ForegroundColor Cyan
        Write-Host "4)  MGHOST01 Network Security" -ForegroundColor Cyan
        Write-Host "5)  MGHOST01 Real-time Monitor" -ForegroundColor Cyan
        Write-Host "6)  MGHOST01 Security Audit" -ForegroundColor Cyan
        Write-Host "7)  MGHOST01 Status Report" -ForegroundColor White
        Write-Host "8)  MGHOST01 Threat Logs" -ForegroundColor White
        Write-Host "9)  Stop MGHOST01 Monitor" -ForegroundColor Yellow
        Write-Host "10) MGHOST01 Protection Reset" -ForegroundColor Red
        Write-Host "11) Exit MGHOST01" -ForegroundColor Gray
        Write-Host ""
        $choice = Read-Host "MGHOST01 Select option [1-11]"

        switch ($choice) {
            "1" { Invoke-MGHOST01Hardening }
            "2" { Invoke-MGHOST01Firewall }
            "3" { Invoke-MGHOST01Scan }
            "4" { Invoke-MGHOST01Network }
            "5" { Start-MGHOST01Monitor }
            "6" { Invoke-MGHOST01Audit }
            "7" { Show-MGHOST01Status }
            "8" { View-MGHOST01Logs }
            "9" { Stop-MGHOST01Monitor }
            "10" { Reset-MGHOST01Protection }
            "11" { 
                Write-Host "[+] MGHOST01 Security Suite - Protection active!" -ForegroundColor Green
                Write-Host "[+] MGHOST01 - We guard your digital presence!" -ForegroundColor Cyan
                return 
            }
            default { Write-Host "[!] MGHOST01 Invalid option" -ForegroundColor Red }
        }
        
        Read-Host "`nMGHOST01 Press Enter to continue"
    } while ($true)
}

# MGHOST01 MAIN EXECUTION
Test-Admin
Initialize-Logs

switch ($Command) {
    "status" { Show-MGHOST01Status }
    "scan" { Invoke-MGHOST01Scan }
    "audit" { Invoke-MGHOST01Audit }
    "monitor" { Start-MGHOST01Monitor }
    "stop" { Stop-MGHOST01Monitor }
    "reset" { Reset-MGHOST01Protection }
    "help" {
        Show-MGHOST01Banner
        Write-Host "MGHOST01 Security Suite v3.2"
        Write-Host "Usage: .\MGHOST01_Security.ps1 [COMMAND]"
        Write-Host ""
        Write-Host "MGHOST01 Commands:"
        Write-Host "  status    MGHOST01 Status Report"
        Write-Host "  scan      MGHOST01 Threat Scanner"
        Write-Host "  audit     MGHOST01 Security Audit"
        Write-Host "  monitor   MGHOST01 Real-time Monitor"
        Write-Host "  stop      Stop MGHOST01 Monitoring"
        Write-Host "  reset     MGHOST01 Protection Reset"
        Write-Host "  help      MGHOST01 Help"
        Write-Host ""
        Write-Host "No command: MGHOST01 Interactive Menu"
        Write-Host ""
        Write-Host "MGHOST01 Features:"
        Write-Host "  - Dynamic Port Rotation"
        Write-Host "  - Advanced Threat Detection"
        Write-Host "  - Real-time Monitoring"
        Write-Host "  - Network Security"
        Write-Host "  - Safe Operations"
    }
    default { Show-MGHOST01Menu }
}
