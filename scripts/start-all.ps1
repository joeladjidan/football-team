Param(
    [string]$Profile = "dev",
    [string]$FrontendPort = "4200"
)

$scriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Definition

Write-Host "Starting backend and frontend with profile='$Profile' and frontend port='$FrontendPort'..." -ForegroundColor Cyan

function Kill-Port {
    param([int]$Port)
    try {
        # Prefer Get-NetTCPConnection when available
        if (Get-Command Get-NetTCPConnection -ErrorAction SilentlyContinue) {
            $conns = Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue
            $pids = $conns | ForEach-Object { $_.OwningProcess } | Select-Object -Unique
        }
    } catch {}

    if (-not $pids -or $pids.Count -eq 0) {
        try {
            $lines = netstat -ano -p tcp | Select-String ":$Port\s" -AllMatches | ForEach-Object { $_.ToString() }
            $pids = @()
            foreach ($l in $lines) {
                $cols = $l -split '\s+' | Where-Object { $_ -ne '' }
                $pid = $cols[-1]
                if ($pid) { $pids += $pid }
            }
            $pids = $pids | Select-Object -Unique
        } catch {}
    }

    if ($pids -and $pids.Count -gt 0) {
        Write-Host "Killing processes on port $Port: $($pids -join ', ')" -ForegroundColor Yellow
        foreach ($pid in $pids) {
            try { Stop-Process -Id ([int]$pid) -Force -ErrorAction Stop; Write-Host "Killed PID $pid" -ForegroundColor Green } catch { Write-Host "Failed to kill PID $pid: $_" -ForegroundColor Red }
        }
    }
}

# Start backend in a new PowerShell window
$backendArgs = "-NoExit","-Command","Set-Location -Path `"$scriptRoot\..\backend`"; mvn \"-Dspring-boot.run.profiles=$Profile\" spring-boot:run"
Start-Process -FilePath powershell -ArgumentList $backendArgs

# Start frontend in a new PowerShell window (install deps if needed) and pass port
$frontendArgs = "-NoExit","-Command","Set-Location -Path `"$scriptRoot\..\frontend`"; `n# attempt to free the frontend port (best-effort)`n; & { Kill-Port -Port $FrontendPort }; $env:PROFILE='$Profile'; if (Test-Path node_modules -PathType Container) { npm start -- --port=$FrontendPort } else { npm install; npm start -- --port=$FrontendPort }"
Start-Process -FilePath powershell -ArgumentList $frontendArgs

Write-Host "Processes launched. Check the two new PowerShell windows for logs." -ForegroundColor Green
