import Foundation

enum Shell {
    @discardableResult
    static func run(_ arguments: String...) -> Int32 {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/env")
        process.arguments = Array(arguments)
        process.standardOutput = FileHandle.nullDevice
        process.standardError = FileHandle.nullDevice
        try? process.run()
        process.waitUntilExit()
        return process.terminationStatus
    }

    static var isCaffeinateRunning: Bool {
        run("pgrep", "-f", "caffeinate -disu") == 0
    }

    static func loadLaunchAgent() {
        run("launchctl", "load", LaunchAgent.path)
    }

    static func unloadLaunchAgent() {
        run("launchctl", "unload", LaunchAgent.path)
    }
}
