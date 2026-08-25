# F13-F24

Remap Ctrl+Shift+F1 to F12 into F13 to F24 for terminal emulators that need them.

Many keyboards have no physical F13 to F24 keys, but mainframe terminal emulators (3270/5250) often expect them. This script runs quietly in the background and sends the right keystroke to whatever window is focused.

## Usage

1. Download `Invoke-F13F24Remap.ps1`, `Start-F13F24Remap.bat`, and `Stop-F13F24Remap.bat` into the same folder.
2. Double click `Start-F13F24Remap.bat`.
3. Press Ctrl+Shift+F1 for F13, Ctrl+Shift+F2 for F14, and so on up to Ctrl+Shift+F12 for F24.

No need to change your system's ExecutionPolicy. The batch file handles that for you.

The console window that briefly appears when you double click `Start-F13F24Remap.bat` is expected to close right away. That window just launches the hidden background process and then it is done. The actual remapper keeps running as a hidden `powershell.exe` process, it does not show a window.

To stop it, double click `Stop-F13F24Remap.bat`. You can also end the `powershell.exe` process running in the background from Task Manager, or check `%TEMP%\F13F24Remap.log` if something seems wrong, since errors are written there instead of just closing silently.

## Changing the hotkey

Open `Invoke-F13F24Remap.ps1` and edit this line near the top:

```powershell
$Modifiers = "Ctrl+Shift"
```

You can use any combination of `Ctrl`, `Alt`, `Shift`, and `Win`, joined with `+`. The F1 to F12 trigger keys stay fixed.

## Notes

Check if your terminal emulator has its own keyboard remapping settings first. Many do, and using those avoids running a separate background script.
