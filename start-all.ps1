Write-Host "Stopping any existing processes on ports 3000, 3001, 4000..." -ForegroundColor Yellow
foreach ($port in 3000, 3001, 4000) {
  $conns = Get-NetTCPConnection -LocalPort $port -ErrorAction SilentlyContinue
  foreach ($c in $conns) {
    if ($c.OwningProcess -and $c.OwningProcess -ne 0) {
      Stop-Process -Id $c.OwningProcess -Force -ErrorAction SilentlyContinue
    }
  }
}

Start-Sleep -Milliseconds 500
Write-Host "Starting KSR Coconuts platform (Backend :4000, Admin :3001, Frontend :3000)..." -ForegroundColor Green

Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$PSScriptRoot\backend'; npm run dev"
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$PSScriptRoot\admin'; npm run build; npm run start"
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$PSScriptRoot\frontend'; npm run dev"

Write-Host "Open http://localhost:3000 for Customer Website and http://localhost:3000/admin for Admin Dashboard." -ForegroundColor Cyan
