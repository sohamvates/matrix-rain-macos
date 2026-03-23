# Matrix Rain for macOS

![Matrix Rain Demo](assets/demo.png)

> Matrix Rain screensaver for macOS — Terminal version and native System screensaver, lightweight, no external dependencies.

**By [@sohamvates](https://github.com/sohamvates)**

---

## Two versions included

| Version | How it works | Requirements |
|---|---|---|
| **Terminal** | Runs in any Terminal window | Python 3 |
| **System Screensaver** | Appears in System Settings → Screen Saver | Swift (Xcode CLT) |

---

## Requirements

| Version | Requirement | How to install |
|---|---|---|
| Terminal | Python 3.6+ | `xcode-select --install` |
| System Screensaver | Swift (Xcode CLT) | `xcode-select --install` |
| Both | macOS 11.0+ | — |

---

## Installation

```bash
# 1. Clone the repository
git clone https://github.com/sohamvates/matrix-rain-macos.git
cd matrix-rain-macos

# 2. Run the installer
bash install.sh
```

The installer asks which version you want:

```
  Choose installation type:

  1) Terminal screensaver   — run manually in any Terminal window
  2) System screensaver     — appears in System Settings → Screen Saver
  3) Both
```

---

## Terminal version — usage

```bash
python3 ~/.matrix_rain.py
```

Press `Ctrl+C` to stop.

### Customize

Create `~/.matrix_config` to override defaults:

```
speed=0.05
density=100
min_length=5
max_length=20
```

---

## System Screensaver — activation

After installing option 2 or 3:

1. Open **System Settings → Screen Saver**
2. Select **Matrix Rain** from the list
3. If macOS shows a security warning:
   - Go to `~/Library/Screen Savers/`
   - Right-click `Matrix-Rain.saver` → **Open**
   - Or: **System Settings → Privacy & Security → Allow**

> This screensaver is signed ad-hoc (not with an Apple Developer certificate).
> The security prompt appears only once on first run.

---

## Uninstall

```bash
bash uninstall.sh
```

Removes all installed files cleanly:
- Terminal scripts (`~/.matrix_rain.py`, `~/.matrix_watcher.sh`)
- LaunchAgent
- System screensaver (`~/Library/Screen Savers/Matrix-Rain.saver`)
- Optionally: config and log files

---

## Compatibility

| macOS | Terminal | System Screensaver |
|---|---|---|
| Sequoia 15 | ✅ | ✅ |
| Sonoma 14 | ✅ | ✅ |
| Ventura 13 | ✅ | ✅ |
| Monterey 12 | ✅ | ✅ |
| Big Sur 11 | ✅ | ✅ |
| Catalina 10.15 | ✅ | ⚠️ Untested |

---

## Project structure

```
matrix-rain-macos/
├── install.sh            ← interactive installer (terminal + screensaver)
├── uninstall.sh          ← clean removal of all components
├── matrix_rain.py        ← terminal screensaver (Python 3)
├── matrix_watcher.sh     ← sleep/wake watcher (auto-start on sleep)
├── assets/
│   └── demo.png          ← demo screenshot
└── saver/
    ├── MatrixRainView.swift  ← screensaver source (Swift)
    ├── Info.plist            ← bundle configuration
    ├── build.sh              ← compiles the .saver bundle
    └── install_saver.sh      ← installs the .saver only
```

---

## License

MIT — free to use, modify, and distribute.

---

*Made by [@sohamvates](https://github.com/sohamvates)*
