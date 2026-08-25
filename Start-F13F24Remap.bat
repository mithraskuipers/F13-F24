@echo off
REM Launches Invoke-F13F24Remap.ps1 in the background, hidden, without
REM needing to touch the system's ExecutionPolicy.
REM Just double-click this file to start the remapper.

start "" /min powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "%~dp0Invoke-F13F24Remap.ps1"
