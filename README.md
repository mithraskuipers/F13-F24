# F13-F24

Remap Ctrl+Shift+F1 to F12 into F13 to F24 for terminal emulators that need them.

Many keyboards have no physical F13 to F24 keys, but mainframe terminal emulators (3270/5250) often expect them. This script runs in a visible console window, prints a line every time a hotkey fires, and sends the right keystroke to whatever window is focused.

## Usage

1. Download `Invoke-F13F24Remap.ps1`, `Start-F13F24Remap.bat`, and `Stop-F13F24Remap.bat` into the same folder.
2. Double click `Start-F13F24Remap.bat`. A console window opens and stays open, this is normal and expected.
3. Press Ctrl+Shift+F1 for F13, Ctrl+Shift+F2 for F14, and so on up to Ctrl+Shift+F12 for F24. Each press prints a line to that window like:
   ```
   [14:32:07] Ctrl+Shift+F3 pressed -> sent F15
   ```

No need to change your system's ExecutionPolicy. The batch file handles that for you.

Leave the window open while you work. To stop the remapper, close that window, press Ctrl+C in it, or double click `Stop-F13F24Remap.bat`.

## Changing the hotkey

Open `Invoke-F13F24Remap.ps1` and edit this line near the top:

```powershell
$Modifiers = "Ctrl+Shift"
```

You can use any combination of `Ctrl`, `Alt`, `Shift`, and `Win`, joined with `+`. The F1 to F12 trigger keys stay fixed.

## Troubleshooting

If the window closes immediately or a hotkey line shows `[FAILED]` next to it, something else on your system already owns that combo. Check `%TEMP%\F13F24Remap.log` for details, and try a different `$Modifiers` setting if needed.

## Notes

Check if your terminal emulator has its own keyboard remapping settings first. Many do, and using those avoids running a separate script.
