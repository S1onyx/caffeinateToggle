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
- Swift 6.0+
- Accessibility permission (System Settings > Privacy & Security > Accessibility) — required for Mouse Jiggle and Auto-Approve

## Installation

### Build from source

```bash
git clone https://github.com/<your-username>/caffeinateToggle.git
cd caffeinateToggle
swift build -c release
```

### Create the app bundle

```bash
mkdir -p CaffeinateToggle.app/Contents/MacOS
mkdir -p CaffeinateToggle.app/Contents/Resources

cp .build/release/CaffeinateToggle CaffeinateToggle.app/Contents/MacOS/
```

Generate the app icon (optional):

```bash
swift generate_icon.swift
```

Create `CaffeinateToggle.app/Contents/Info.plist`:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN"
  "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>CaffeinateToggle</string>
    <key>CFBundleIdentifier</key>
    <string>com.caffeinatetoggle.app</string>
    <key>CFBundleName</key>
    <string>CaffeinateToggle</string>
    <key>CFBundleVersion</key>
    <string>2.0</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>LSUIElement</key>
    <true/>
</dict>
</plist>
```

### Launch Agent (required)

CaffeinateToggle controls `caffeinate` through a Launch Agent. Create `~/Library/LaunchAgents/com.caffeinatetoggle.agent.plist`:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN"
  "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>com.caffeinatetoggle.agent</string>
    <key>ProgramArguments</key>
    <array>
        <string>/usr/bin/caffeinate</string>
        <string>-disu</string>
    </array>
    <key>RunAtLoad</key>
    <true/>
    <key>KeepAlive</key>
    <true/>
</dict>
</plist>
```

### Run

```bash
open CaffeinateToggle.app
```

### Accessibility Permission

Mouse Jiggle and Auto-Approve require Accessibility permission to simulate input events (CGEvent).

1. Open **System Settings > Privacy & Security > Accessibility**
2. Click **+** and add `CaffeinateToggle.app`
3. Make sure the toggle is **enabled**

> **Important:** macOS ties this permission to the app's code signature and path. After rebuilding (`swift build`) or moving the app, you must **remove and re-add** it in the Accessibility list, then restart the app.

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
├── generate_icon.swift        # Generates AppIcon.icns from SF Symbols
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
