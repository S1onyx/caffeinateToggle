import AppKit
import ApplicationServices

enum InputSimulator {
    /// Checks if accessibility is granted. If `prompt` is true, shows the macOS
    /// permission dialog when not yet trusted.
    @discardableResult
    static func checkAccessibility(prompt: Bool = false) -> Bool {
        if prompt {
            // "AXTrustedCheckOptionPrompt" — the value of kAXTrustedCheckOptionPrompt.
            // Referenced by string to avoid Swift 6 strict-concurrency issues with the
            // C global.
            let options = ["AXTrustedCheckOptionPrompt": true] as CFDictionary
            return AXIsProcessTrustedWithOptions(options)
        }
        return AXIsProcessTrusted()
    }

    static var isTerminalFocused: Bool {
        guard let bundleID = NSWorkspace.shared.frontmostApplication?.bundleIdentifier else {
            return false
        }
        return TerminalApp.bundleIDs.contains(bundleID)
    }

    @MainActor static func jiggleMouse() {
        guard let screenHeight = NSScreen.main?.frame.height else { return }
        let nsPos = NSEvent.mouseLocation
        let current = CGPoint(x: nsPos.x, y: screenHeight - nsPos.y)

        // Cursor wurde seit dem letzten Jiggle bewegt → User-Position als neuen Anker
        if current != lastSetPosition {
            userAnchor = current
        }
        let anchor = userAnchor ?? current

        // Neues Ziel: 2-5 px versetzt (sichtbar für Positions-Polling à la Teams),
        // max. 6 px Drift um den Anker, muss auf einem Bildschirm liegen.
        var target = current
        for _ in 0..<20 {
            let dx = Int.random(in: -5...5)
            let dy = Int.random(in: -5...5)
            guard dx * dx + dy * dy >= 4 else { continue }
            let candidate = CGPoint(x: current.x + CGFloat(dx), y: current.y + CGFloat(dy))
            guard candidate != current,
                  abs(candidate.x - anchor.x) <= 6,
                  abs(candidate.y - anchor.y) <= 6,
                  isOnAnyScreen(candidate) else { continue }
            target = candidate
            break
        }
        guard target != current else { return }

        postMouseMove(to: target)
        CGWarpMouseCursorPosition(target)
        lastSetPosition = target
    }

    static func pressReturn() {
        postKey(code: VirtualKey.return, keyDown: true)
        postKey(code: VirtualKey.return, keyDown: false)
    }

    // MARK: Private

    @MainActor private static var lastSetPosition: CGPoint?
    @MainActor private static var userAnchor: CGPoint?

    private static func postMouseMove(to point: CGPoint) {
        guard let source = CGEventSource(stateID: .hidSystemState) else { return }
        let suppression = source.localEventsSuppressionInterval
        source.localEventsSuppressionInterval = 0
        CGEvent(
            mouseEventSource: source,
            mouseType: .mouseMoved,
            mouseCursorPosition: point,
            mouseButton: .left
        )?.post(tap: .cghidEventTap)
        source.localEventsSuppressionInterval = suppression
    }

    private static func isOnAnyScreen(_ cgPoint: CGPoint) -> Bool {
        guard let mainHeight = NSScreen.main?.frame.height else { return false }
        return NSScreen.screens.contains { screen in
            let f = screen.frame
            return CGRect(x: f.origin.x, y: mainHeight - f.origin.y - f.height,
                          width: f.width, height: f.height).contains(cgPoint)
        }
    }

    private static func postKey(code: CGKeyCode, keyDown: Bool) {
        CGEvent(
            keyboardEventSource: nil,
            virtualKey: code,
            keyDown: keyDown
        )?.post(tap: .cghidEventTap)
    }
}
