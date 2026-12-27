# Cue in Blood

An experiment: [Cue](https://github.com/Orkhyd/cue) rewritten in [Blood](https://github.com/anomalyco/blood) 0.0.24, for Windows, without a C file.

Tap **right Ctrl** in a prompt or a chat: Claude Code suggests the rest above the text box. **Tab Tab** adds it, **Enter** adds and sends it, **Esc** or typing on drops it, right Ctrl again asks for another.

## Run

Exit the C# Cue from its tray icon first, then start `cue.exe`. Close its window to stop it.

- `cue read` tells which app and how much text it can see, never the text itself.
- `cue ask "Thanks for the draft, I'll"` tests the Claude account.

It uses the Claude account set in `%LOCALAPPDATA%\Cue\settings.json`, if there is one.

## What leaves the PC

On right Ctrl only: the app's name, the end of the text on screen and your draft go to Claude through your own login. What looks like a password or a key is hidden first, by simple patterns that can miss one. It stores nothing.

## Not there

Links from your history, grey text inside the text box (a label shows it instead), browsers, a tray icon, and the other settings.

## Build

    blood check && blood lint && blood test --engine vm
    blood build cue.main -o cue.exe

The build needs Clang, the Visual C++ tools and the Windows SDK. GitHub Actions has them: each push builds `cue.exe` there and presses the real keys against a small chat window (`scripts/try-keys.ps1`).

| File | What it does |
| --- | --- |
| `keys.blood` | what each key means |
| `prompt.blood` | finds the draft in a terminal, joins draft and answer |
| `com.blood`, `screen.blood` | reads the text box through UI Automation |
| `ask.blood` | hides secrets, asks Claude Code |
| `win.blood`, `app.blood` | keyboard hook, label, typing |
