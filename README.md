# Cue in Blood

[Cue](https://github.com/Orkhyd/cue) for Windows, rewritten in [Blood](https://github.com/anomalyco/blood) 0.0.24, without a C file.

- **Right Ctrl** in a prompt, a chat or a web page: Claude Code writes the rest in grey, right after your text. Tap again for another one.
- **Tab Tab** adds it. **Enter** adds and sends it. **Esc**, a click or typing on drops it.
- Write *the page about SQLite I saw yesterday* in a prompt: Cue offers its link. **↓** and **↑** choose another.

Where the text cannot go inside the box, as in a terminal, a small label shows it.

## Run

Exit the C# Cue from its tray icon first, then start `cue.exe`. Keep the `fonts` folder next to it. Cue lives in the tray: pause, start with Windows, settings, forget everything, exit.

It reads the same `%LOCALAPPDATA%\Cue\settings.json` as the C# version, and keeps its own memory in `memory.cue` there.

| Command | |
| --- | --- |
| `cue mcp` | lets an agent search your memory: `claude mcp add cue -- C:\path\to\cue.exe mcp` |
| `cue search <words>`, `cue offer <prompt>`, `cue stats` | look in the memory |
| `cue import`, `cue clear --yes` | while Cue is not running |
| `cue read` | what Cue sees of the text box in front: sizes and font, never the text |

Cue is a window program, so a console shows these answers only through a pipe: `cue stats | more`.

## What it keeps, and what leaves the PC

The pages and windows you look at, your browsers' history and your prompts stay on this PC for 90 days, in one file encrypted with a key that only your Windows user can open. Private windows, banks and the apps you exclude are left out.

On right Ctrl only, the app's name and title, the text on the screen and your draft go to Claude through your own login. What looks like a password, a key or a card number is hidden first, by patterns that can miss one.

## Build

    blood pkg lock
    blood check && blood lint && blood test --engine native --skip-tag search && blood test --engine vm --tag search
    blood build cue.main -o cue.exe

The build needs Clang, the Visual C++ tools and the Windows SDK. GitHub Actions has them: each push builds `cue.exe` there and presses the real keys in a chat window, in Edge and in the tray menu (`scripts/try-keys.ps1`). `cue draw <folder>` draws every look to files.

| File | What it does |
| --- | --- |
| `keys`, `keyboard` | what each key means, and the hooks that read them |
| `automation`, `screen`, `caret` | the text box in front: its text, its page, its cursor and font |
| `canvas`, `letters` | Direct2D and DirectWrite, called from Blood |
| `ghost`, `label`, `motion`, `view` | the grey text, the label, and how they move |
| `ask`, `prompt`, `privacy` | what Claude gets, and what is hidden from it |
| `worker`, `memory`, `importers`, `store`, `vault` | what is remembered, and its encryption |
| `query`, `search`, `mcp`, `commands` | finding it again |
| `app`, `tray`, `note`, `win`, `com` | the window, the tray icon, and Windows itself |

Inter, in `fonts`, is under the SIL Open Font License.
