@echo off
REM Stops the background F13-F24 remapper started by Start-F13F24Remap.bat.
REM Just double-click this file to stop it.

powershell.exe -NoProfile -ExecutionPolicy Bypass -Command ^
  "$lock = Join-Path $env:TEMP 'F13F24Remap.pid';" ^
  "if (Test-Path $lock) {" ^
  "  $target = Get-Content $lock;" ^
  "  try {" ^
  "    Stop-Process -Id $target -Force -ErrorAction Stop;" ^
  "    Write-Host ('Stopped F13-F24 remapper (PID ' + $target + ').')" ^
  "  } catch {" ^
  "    Write-Host 'Remapper process was not running (it may have already stopped).'" ^
  "  }" ^
  "  Remove-Item $lock -ErrorAction SilentlyContinue" ^
  "} else {" ^
  "  Write-Host 'F13-F24 remapper does not appear to be running.'" ^
  "}"

pause
