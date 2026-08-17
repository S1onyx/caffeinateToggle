import CoreGraphics
import Foundation

enum Symbol {
    static let sleep   = "moon.zzz"
    static let caff    = "cup.and.saucer.fill"
    static let jiggle  = "cursorarrow.motionlines"
    static let approve = "checkmark.circle.fill"
    static let timer   = "timer"
}

enum Timing {
    static let poll: TimeInterval       = 3
    static let jiggle: TimeInterval     = 120
    static let autoApprove: TimeInterval = 5
    static let jiggleReturn: TimeInterval = 0.1
}

enum VirtualKey {
    static let `return`: CGKeyCode = 0x24
}

enum TerminalApp {
    static let bundleIDs: Set<String> = [
        "com.apple.Terminal",
        "com.googlecode.iterm2",
        "dev.warp.Warp-Stable",
        "dev.warp.Warp",
        "com.mitchellh.ghostty",
        "co.zeit.hyper",
        "net.kovidgoyal.kitty",
        "com.github.wez.wezterm",
        "io.alacritty"
    ]
}

enum LaunchAgent {
    static let path: String = {
        FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/LaunchAgents/com.riedisi.caffeinate-on-ac.plist")
            .path
    }()
}

// MARK: Timer Options

struct DurationOption: Identifiable {
    let hours: Int
    let minutes: Int
    var id: Int { hours * 60 + minutes }
    var label: String {
        switch (hours, minutes) {
        case (0, let m):       return "\(m) min"
        case (let h, 0):       return "\(h)h"
        case (let h, let m):   return "\(h)h \(m)min"
        }
    }

    static let all: [DurationOption] = [
        .init(hours: 0, minutes: 15),
        .init(hours: 0, minutes: 30),
        .init(hours: 0, minutes: 45),
        .init(hours: 1, minutes: 0),
        .init(hours: 1, minutes: 30),
        .init(hours: 2, minutes: 0),
        .init(hours: 2, minutes: 30),
        .init(hours: 3, minutes: 0),
        .init(hours: 4, minutes: 0),
        .init(hours: 6, minutes: 0),
        .init(hours: 8, minutes: 0),
        .init(hours: 10, minutes: 0),
        .init(hours: 12, minutes: 0),
    ]
}

struct FixedTimeOption: Identifiable {
    let hour: Int
    let minute: Int
    var id: Int { hour * 60 + minute }
    var label: String { String(format: "%d:%02d", hour, minute) }

    static let all: [FixedTimeOption] = [
        .init(hour: 16, minute: 0),
        .init(hour: 16, minute: 30),
        .init(hour: 17, minute: 0),
        .init(hour: 17, minute: 30),
        .init(hour: 18, minute: 0),
        .init(hour: 18, minute: 30),
        .init(hour: 19, minute: 0),
        .init(hour: 19, minute: 30),
        .init(hour: 20, minute: 0),
        .init(hour: 21, minute: 0),
        .init(hour: 22, minute: 0),
        .init(hour: 23, minute: 0),
        .init(hour: 0, minute: 0),
    ]
}
