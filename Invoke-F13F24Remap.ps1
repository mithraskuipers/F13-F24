<#
.SYNOPSIS
    Hotkey remapper: [Modifier]+F1..[Modifier]+F12  ->  F13..F24

.DESCRIPTION
    Many keyboards have no physical F13-F24 keys, which mainframe terminal
    emulators (3270/5250) often expect. This script listens globally for a
    modifier combo (Ctrl+Shift by default) held with F1 through F12, and
    injects the corresponding F13-F24 keystroke into whatever window
    currently has focus (e.g. your terminal emulator).

    It runs in a visible console window and prints a line to stdout every
    time a hotkey fires, so you can confirm it is actually working.

    The F1-F12 trigger keys are fixed. The MODIFIER is the only thing you
    change - edit the $Modifiers setting just below.

.USAGE
    Just double-click Start-F13F24Remap.bat. A console window opens and
    stays open. Leave it open while you work; closing it (or Ctrl+C, or
    Stop-F13F24Remap.bat) stops the remapper.

.NOTES
    - Some terminal emulators (e.g. IBM Personal Communications, Attachmate
      Extra!, Micro Focus Rumba, quick3270) let you remap keys in their own
      settings instead - check there first, since it avoids running an
      extra process and won't conflict with this script.
#>

# ============================================================================
# USER SETTING: which modifier(s) must be held with F1-F12 to trigger F13-F24
# Combine any of: Ctrl, Alt, Shift, Win  using a "+", e.g.:
#   "Ctrl+Shift"      (default)
#   "Ctrl"
#   "Alt+Shift"
#   "Ctrl+Alt+Shift"
#   "Win"
# ============================================================================
$Modifiers = "Ctrl+Shift"

# --- Lock file used so Stop-F13F24Remap.bat can find and stop this process,
# and so double-clicking Start-F13F24Remap.bat twice won't launch duplicates.
$LockFile = Join-Path $env:TEMP "F13F24Remap.pid"
$LogFile  = Join-Path $env:TEMP "F13F24Remap.log"

if (Test-Path $LockFile) {
    $existingPid = Get-Content $LockFile -ErrorAction SilentlyContinue
    if ($existingPid -and (Get-Process -Id $existingPid -ErrorAction SilentlyContinue)) {
        Write-Host "Already running as PID $existingPid. Close that window or run Stop-F13F24Remap.bat first."
        Read-Host "Press Enter to close"
        exit
    }
}
$PID | Out-File $LockFile -Force

try {

Write-Host "F13-F24 remapper starting..."
Write-Host "Modifier: $Modifiers  (held with F1-F12 to send F13-F24)"
Write-Host "PID: $PID   Log file: $LogFile"
Write-Host "Leave this window open. Close it, press Ctrl+C, or run Stop-F13F24Remap.bat to stop."
Write-Host "----------------------------------------------------------------"

# --- Translate the setting above into Win32 MOD_* flags. No need to edit below. ---
$ModifierFlagMap = @{
    "ALT"   = 0x0001
    "CTRL"  = 0x0002
    "SHIFT" = 0x0004
    "WIN"   = 0x0008
}

$ModifierFlags = 0
foreach ($part in ($Modifiers -split '\+')) {
    $key = $part.Trim().ToUpper()
    if ($ModifierFlagMap.ContainsKey($key)) {
        $ModifierFlags = $ModifierFlags -bor $ModifierFlagMap[$key]
    }
    else {
        Write-Warning "Unrecognized modifier '$part' in `$Modifiers - ignoring it. Valid options: Ctrl, Alt, Shift, Win."
    }
}

if ($ModifierFlags -eq 0) {
    throw "No valid modifiers were parsed from `$Modifiers = '$Modifiers'. Fix the setting at the top of the script and try again."
}

Add-Type @"
using System;
using System.Runtime.InteropServices;
using System.Windows.Forms;

public class HotkeyForm : Form
{
    [DllImport("user32.dll")]
    private static extern bool RegisterHotKey(IntPtr hWnd, int id, uint fsModifiers, uint vk);
    [DllImport("user32.dll")]
    private static extern bool UnregisterHotKey(IntPtr hWnd, int id);
    [DllImport("user32.dll")]
    private static extern void keybd_event(byte bVk, byte bScan, uint dwFlags, UIntPtr dwExtraInfo);

    const int WM_HOTKEY = 0x0312;
    const uint KEYEVENTF_KEYUP = 0x0002;

    // Set from PowerShell before Application.Run() is called - see bottom of script.
    public uint Modifiers = 0x0002; // fallback default: Ctrl
    public string ModifiersLabel = "Ctrl";

    // Trigger keys: VK_F1 (0x70) through VK_F12 (0x7B) - fixed, not user-configurable
    private int[] triggerKeys = new int[] {
        0x70,0x71,0x72,0x73,0x74,0x75,0x76,0x77,0x78,0x79,0x7A,0x7B
    };
    private string[] triggerLabels = new string[] {
        "F1","F2","F3","F4","F5","F6","F7","F8","F9","F10","F11","F12"
    };

    // Target keys: VK_F13 (0x7C) through VK_F24 (0x87)
    private int[] targetKeys = new int[] {
        0x7C,0x7D,0x7E,0x7F,0x80,0x81,0x82,0x83,0x84,0x85,0x86,0x87
    };
    private string[] targetLabels = new string[] {
        "F13","F14","F15","F16","F17","F18","F19","F20","F21","F22","F23","F24"
    };

    public HotkeyForm()
    {
        this.ShowInTaskbar = false;
        this.WindowState = FormWindowState.Minimized;
        this.Opacity = 0;
        this.Load += (s, e) =>
        {
            this.Hide();
            RegisterHotkeys();
        };
    }

    private void RegisterHotkeys()
    {
        for (int i = 0; i < triggerKeys.Length; i++)
        {
            bool ok = RegisterHotKey(this.Handle, i, Modifiers, (uint)triggerKeys[i]);
            if (ok)
            {
                Console.WriteLine(string.Format("[ready]   {0}+{1} -> {2}", ModifiersLabel, triggerLabels[i], targetLabels[i]));
            }
            else
            {
                Console.WriteLine(string.Format("[FAILED]  {0}+{1} -> {2}  (already in use by another app, skipped)", ModifiersLabel, triggerLabels[i], targetLabels[i]));
            }
        }
        Console.WriteLine("----------------------------------------------------------------");
        Console.WriteLine("Waiting for key presses...");
    }

    protected override void WndProc(ref Message m)
    {
        if (m.Msg == WM_HOTKEY)
        {
            int id = m.WParam.ToInt32();
            if (id >= 0 && id < targetKeys.Length)
            {
                byte vk = (byte)targetKeys[id];
                keybd_event(vk, 0, 0, UIntPtr.Zero);            // key down
                keybd_event(vk, 0, KEYEVENTF_KEYUP, UIntPtr.Zero); // key up
                Console.WriteLine(string.Format("[{0}] {1}+{2} pressed -> sent {3}",
                    DateTime.Now.ToString("HH:mm:ss"), ModifiersLabel, triggerLabels[id], targetLabels[id]));
            }
        }
        base.WndProc(ref m);
    }

    protected override void OnFormClosing(FormClosingEventArgs e)
    {
        for (int i = 0; i < triggerKeys.Length; i++)
        {
            UnregisterHotKey(this.Handle, i);
        }
        base.OnFormClosing(e);
    }
}
"@ -ReferencedAssemblies System.Windows.Forms

$hotkeyForm = New-Object HotkeyForm
$hotkeyForm.Modifiers = [uint32]$ModifierFlags   # apply the $Modifiers setting from the top of the script
$hotkeyForm.ModifiersLabel = $Modifiers

[System.Windows.Forms.Application]::Run($hotkeyForm)

Write-Host "----------------------------------------------------------------"
Write-Host "Remapper stopped."

}
catch {
    "$(Get-Date -Format s)  ERROR: $($_.Exception.Message)`n$($_.ScriptStackTrace)" | Out-File $LogFile -Append
    Write-Host "F13-F24 remapper hit an error and stopped:"
    Write-Host $_.Exception.Message
    Write-Host "Details were also saved to: $LogFile"
    Read-Host "Press Enter to close"
}
finally {
    Remove-Item $LockFile -ErrorAction SilentlyContinue
}
