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
            .appendingPathComponent("Library/LaunchAgents/com.caffeinatetoggle.agent.plist")
            .path
    }()
}
