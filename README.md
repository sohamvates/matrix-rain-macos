# Matrix Rain for macOS

![Matrix Rain Demo](assets/demo.png)

> Terminal screensaver with the Matrix Rain effect — lightweight, no dependencies, runs natively on macOS.

**By [@sohamvates](https://github.com/sohamvates)**

---

## What it does

- Renders the classic **Matrix digital rain** effect directly in your Terminal
- Starts **automatically when your Mac sleeps** (via LaunchAgent)
- Stops **automatically when you wake your Mac**
- Uses only Python 3 standard library — **zero external dependencies**
- Works on **macOS 10.15 Catalina and newer**

---

## Requirements

| Requirement | Version |
|---|---|
| macOS | 10.15 Catalina or newer |
| Python 3 | 3.6 or newer (usually pre-installed) |

> **Check if Python 3 is available:**
> ```bash
> python3 --version
> ```
> If not found, install it: `xcode-select --install`

---

## Installation

```bash
# 1. Clone the repository
git clone https://github.com/sohamvates/matrix-rain-macos.git
cd matrix-rain-macos

# 2. Run the installer
bash install.sh
```

That's it. The installer will:
- Copy the scripts to your home directory
- Generate and load the LaunchAgent (auto-start on sleep)
- Verify your Python 3 installation

---

## Test it right now

```bash
python3 ~/.matrix_rain.py
```

Press `Ctrl+C` to stop.

---

## Uninstall

```bash
bash uninstall.sh
```

Removes all scripts, the LaunchAgent, and optionally config/log files.

---

## Customization

Create a file `~/.matrix_config` to override defaults:

```
speed=0.05        # animation speed (lower = faster)
density=100       # number of columns (drops)
min_length=5      # minimum drop length
max_length=20     # maximum drop length
```

---

## Compatibility

| macOS Version | Compatible | Notes |
|---|---|---|
| Sequoia 15 | ✅ | Full support |
| Sonoma 14 | ✅ | Full support |
| Ventura 13 | ✅ | Full support |
| Monterey 12 | ✅ | Full support |
| Big Sur 11 | ✅ | Full support |
| Catalina 10.15 | ✅ | Full support |
| Mojave 10.14 | ⚠️ | Install Python 3 via [Homebrew](https://brew.sh) first |

---

## How it works

```
install.sh
  └── copies matrix_rain.py     → ~/.matrix_rain.py
  └── copies matrix_watcher.sh  → ~/.matrix_watcher.sh
  └── generates plist           → ~/Library/LaunchAgents/com.matrix.watcher.plist
  └── loads LaunchAgent         → runs watcher on login

LaunchAgent (com.matrix.watcher)
  └── starts matrix_watcher.sh in daemon mode
  └── watcher detects sleep/wake events
      ├── on sleep → opens Terminal and runs matrix_rain.py
      └── on wake  → kills the Matrix process after 10 seconds
```

---

## License

MIT — free to use, modify, and distribute.

---

*Made with ❤️ by [@sohamvates](https://github.com/sohamvates)*
