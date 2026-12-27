<h1 align="center"><img src="docs/wordmark.webp" alt="Graft" width="720"></h1>
<p align="center">Your next line, grown from what you write. For any prompt or message on Windows.</p>
<p align="center"><a href="https://github.com/Orkhyd/graft/actions/workflows/build.yml"><img src="https://github.com/Orkhyd/graft/actions/workflows/build.yml/badge.svg" alt="build"></a> · <a href="https://orkhyd.github.io/graft/">See it move</a></p>

Written in [Blood](https://github.com/anomalyco/blood) 0.0.25, without a C file. It began as [Cue](https://github.com/Orkhyd/cue), in C#.

- **Right Ctrl** in a prompt, a chat or a web page: Claude Code writes the rest in grey, right after your text. Tap again for another one.
- **Tab Tab** adds it. **Enter** adds and sends it. **Esc**, a click or typing on drops it.
- Write *the page about SQLite I saw yesterday* in a prompt: Graft offers its link. **↓** and **↑** choose another.

Where the text cannot go inside the box, as in a terminal, a small label shows it.

## Run

[Download Graft](https://github.com/Orkhyd/graft/releases/latest), extract it and start `graft.exe`. Windows warns once, because it is not signed: **More info**, then **Run anyway**. If the older Cue runs, exit it first. Keep the `fonts` folder next to it. Graft lives in the tray: pause, start with Windows, settings, forget everything, exit.

Its settings are in `%LOCALAPPDATA%\Graft\settings.json`, and its memory is in `memory.graft` there.

| Command | |
| --- | --- |
| `graft mcp` | lets an agent search your memory: `claude mcp add graft -- C:\path\to\graft.exe mcp` |
| `graft search <words>`, `graft offer <prompt>`, `graft stats` | look in the memory |
| `graft import`, `graft clear --yes` | while Graft is not running |
| `graft read` | what Graft sees of the text box in front: sizes and font, never the text |

Graft is a window program, so a console shows these answers only through a pipe: `graft stats | more`.

## What it keeps, and what leaves the PC

The pages and windows you look at, your browsers' history and your prompts stay on this PC for 90 days, in one file encrypted with a key that only your Windows user can open. Private windows, banks and the apps you exclude are left out.

On right Ctrl only, the app's name and title, the text on the screen and your draft go to Claude through your own login. What looks like a password, a key or a card number is hidden first, by patterns that can miss one.

## Build

    blood pkg lock
    blood check && blood lint && blood test --engine native --skip-tag search && blood test --engine vm --tag search
    blood build graft.main -o graft.exe

The build needs Clang, the Visual C++ tools and the Windows SDK. GitHub Actions has them: each push builds `graft.exe` there and presses the real keys in a chat window, in Edge and in the tray menu (`scripts/try-keys.ps1`). `graft draw <folder>` draws every look to files.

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

## Credits and licence

[MIT](LICENSE). The ideas and part of the privacy patterns come from [Athren Recall](https://github.com/LucasDuys/athren-recall) for macOS, under the MIT licence in [docs/licences.txt](docs/licences.txt). Inter, in `fonts`, is under the SIL Open Font License. The wet red look is borrowed from [Blood](https://blood-lang.org); Graft is not affiliated with it.
