# CaffeinateToggle

A lightweight macOS menu bar utility that prevents your Mac from sleeping — built for developers running long-lived processes like AI agents, CI pipelines, or overnight builds.

![macOS 15+](https://img.shields.io/badge/macOS-15%2B-blue)
![Swift 6](https://img.shields.io/badge/Swift-6-orange)
![SwiftUI](https://img.shields.io/badge/UI-SwiftUI-purple)
![License: MIT](https://img.shields.io/badge/License-MIT-green)

## Features

| Feature | Description |
|---------|-------------|
| **Caffeinate** | Prevents system sleep, idle sleep, and display sleep while on AC power (`caffeinate -disu`) |
| **Mouse Jiggle** | Moves the cursor by a small random offset (2–5 px) every 2 minutes and leaves it there (drift is capped near your last position) — keeps apps like Microsoft Teams showing you as "Available" |
| **Auto-Approve** | Presses Enter every 5 seconds, but **only** when a terminal app is focused — useful for auto-confirming AI agent tool approval prompts |
| **Shutdown Timer** | Schedule an automatic shutdown of all features at a fixed time (17:00, 18:00, ...) or after a relative duration (1h, 2h, ...) |

## Menu Bar

The status bar displays native SF Symbols — no text, no emoji. Icons are composited dynamically based on which features are active:

| State | Icon |
|-------|------|
| Everything off | `moon.zzz` |
| Caffeinate on | `cup.and.saucer.fill` |
| + Mouse Jiggle | `cup.and.saucer.fill` `cursorarrow.motionlines` |
| + Auto-Approve | `cup.and.saucer.fill` `cursorarrow.motionlines` `checkmark.circle.fill` |
| + Timer | all of the above + `timer` |

Clicking the icon opens a dropdown menu with toggles for each feature, a timer submenu, and a quit option.

## Requirements

- macOS 15.0 or later
- Accessibility permission (System Settings > Privacy & Security > Accessibility) — required for Mouse Jiggle and Auto-Approve

## Installation

### Homebrew (recommended)

```bash
brew tap S1onyx/tap
brew trust --cask S1onyx/tap/caffeinate-toggle
brew install --cask caffeinate-toggle
```

### Download

Download `CaffeinateToggle.zip` from the [latest release](https://github.com/S1onyx/caffeinateToggle/releases/latest), unzip, and move `CaffeinateToggle.app` to `~/Applications/`.

> **"App is damaged and can't be opened"** — macOS quarantines unsigned apps downloaded from the internet. Remove the quarantine flag before first launch:
> ```bash
> xattr -cr ~/Applications/CaffeinateToggle.app
> ```

### Build from source

```bash
git clone https://github.com/S1onyx/caffeinateToggle.git
cd caffeinateToggle
./install.sh
```

This builds the app, generates the icon, creates the app bundle in `~/Applications/`, and installs the Launch Agent.

**Alternative:** `make install` does the same thing.

### Accessibility Permission

Mouse Jiggle and Auto-Approve require Accessibility permission to simulate input events (CGEvent).

1. Open **System Settings > Privacy & Security > Accessibility**
2. Click **+** and add `CaffeinateToggle.app`
3. Make sure the toggle is **enabled**

> **Important:** macOS ties this permission to the app's code signature and path. After rebuilding or moving the app, you must **remove and re-add** it in the Accessibility list, then restart the app.

### Uninstall

```bash
./uninstall.sh
```

Or if installed via Homebrew: `brew uninstall caffeinate-toggle`

## Supported Terminal Apps

Auto-Approve only sends Enter when one of these apps is focused:

- Terminal.app
- iTerm2
- Warp
- Ghostty
- Hyper
- Kitty
- WezTerm
- Alacritty

## Project Structure

```
caffeinateToggle/
├── Package.swift              # Swift Package Manager config (Swift 6, macOS 15+)
├── Makefile                   # build / install / uninstall / release / clean
├── install.sh                 # One-command install (build + bundle + LaunchAgent)
├── uninstall.sh               # Remove app, LaunchAgent, stop caffeinate
├── generate_icon.swift        # Generates AppIcon.icns from SF Symbols
├── scripts/
│   └── update-tap.sh          # Update Homebrew tap after a release
├── .github/workflows/
│   └── release.yml            # CI: build + zip + GitHub Release on tag push
├── Sources/
│   ├── CaffeinateToggleApp.swift   # @main entry point, MenuBarExtra
│   ├── AppState.swift              # @Observable state + business logic
│   ├── MenuView.swift              # SwiftUI menu content
│   ├── Constants.swift             # Symbols, timing, terminal bundle IDs
│   ├── StatusIcon.swift            # SF Symbol compositing for status bar
│   ├── InputSimulator.swift        # CGEvent mouse/keyboard simulation
│   ├── Shell.swift                 # Process execution wrapper
│   └── TimerPreset.swift           # Timer date calculations
```

## Tech Stack

- **SwiftUI** `MenuBarExtra` — native menu bar integration, no AppKit/Cocoa delegates
- **Swift 6** strict concurrency — `@MainActor`, `@Observable`, `@Sendable`-safe
- **SF Symbols** — native template images, auto dark/light mode
- **CGEvent** — low-level input simulation via HID event tap
- **Swift Package Manager** — zero dependencies

## License

[MIT](LICENSE)
