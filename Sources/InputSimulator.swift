import AppKit

enum InputSimulator {
    static var isTerminalFocused: Bool {
        guard let bundleID = NSWorkspace.shared.frontmostApplication?.bundleIdentifier else {
            return false
        }
        return TerminalApp.bundleIDs.contains(bundleID)
    }

    static func jiggleMouse() {
        let pos = NSEvent.mouseLocation
        guard let screenHeight = NSScreen.main?.frame.height else { return }
        let cgY = screenHeight - pos.y

        postMouseMove(to: CGPoint(x: pos.x + 1, y: cgY))
        DispatchQueue.main.asyncAfter(deadline: .now() + Timing.jiggleReturn) {
            postMouseMove(to: CGPoint(x: pos.x, y: cgY))
        }
    }

    static func pressReturn() {
        postKey(code: VirtualKey.return, keyDown: true)
        postKey(code: VirtualKey.return, keyDown: false)
    }

    // MARK: Private

    private static func postMouseMove(to point: CGPoint) {
        CGEvent(
            mouseEventSource: nil,
            mouseType: .mouseMoved,
            mouseCursorPosition: point,
            mouseButton: .left
        )?.post(tap: .cghidEventTap)
    }

    private static func postKey(code: CGKeyCode, keyDown: Bool) {
        CGEvent(
            keyboardEventSource: nil,
            virtualKey: code,
            keyDown: keyDown
        )?.post(tap: .cghidEventTap)
    }
}
