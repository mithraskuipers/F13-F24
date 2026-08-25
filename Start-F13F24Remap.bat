@echo off
REM Runs Invoke-F13F24Remap.ps1 in this window, visibly, without needing
REM to touch the system's ExecutionPolicy. Leave the window open while
REM you work; it prints a line every time a hotkey fires.
REM Just double-click this file to start the remapper.

powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Invoke-F13F24Remap.ps1"
