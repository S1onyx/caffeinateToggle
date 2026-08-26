import AppKit

@MainActor @Observable
final class AppState {
    private(set) var caffeinateOn = false
    private(set) var jiggleOn = false
    private(set) var autoApproveOn = false
    private(set) var shutdownDate: Date?

    private var pollTimer: Timer?
    private var jiggleTimer: Timer?
    private var autoApproveTimer: Timer?
    private var shutdownTimer: Timer?
    private var caffeinateTransitioning = false

    // MARK: Lifecycle

    init() {
        caffeinateOn = Shell.isCaffeinateRunning
        startPolling()
    }

    // MARK: Status Icon

    var activeSymbolNames: [String] {
        var active: [String] = []
        if caffeinateOn  { active.append(Symbol.caff) }
        if jiggleOn      { active.append(Symbol.jiggle) }
        if autoApproveOn { active.append(Symbol.approve) }
        if shutdownDate != nil { active.append(Symbol.timer) }
        return active
    }

    // MARK: Caffeinate

    func setCaffeinate(_ on: Bool) {
        caffeinateOn = on
        caffeinateTransitioning = true
        on ? Shell.loadLaunchAgent() : Shell.unloadLaunchAgent()
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
            MainActor.assumeIsolated {
                guard let self else { return }
                self.caffeinateOn = Shell.isCaffeinateRunning
                self.caffeinateTransitioning = false
            }
        }
    }

    // MARK: Mouse Jiggle

    func setJiggle(_ on: Bool) {
        if on { InputSimulator.checkAccessibility(prompt: true) }
        jiggleOn = on
        jiggleTimer?.invalidate()
        jiggleTimer = nil

        guard on else { return }
        InputSimulator.jiggleMouse()
        jiggleTimer = .scheduledTimer(withTimeInterval: Timing.jiggle, repeats: true) { _ in
            MainActor.assumeIsolated {
                InputSimulator.jiggleMouse()
            }
        }
    }

    // MARK: Auto-Approve

    func setAutoApprove(_ on: Bool) {
        if on { InputSimulator.checkAccessibility(prompt: true) }
        autoApproveOn = on
        autoApproveTimer?.invalidate()
        autoApproveTimer = nil

        guard on else { return }
        autoApproveTimer = .scheduledTimer(withTimeInterval: Timing.autoApprove, repeats: true) { _ in
            guard InputSimulator.isTerminalFocused else { return }
            InputSimulator.pressReturn()
        }
    }

    // MARK: Timer

    func scheduleShutdown(at date: Date) {
        cancelShutdown()
        shutdownDate = date

        let interval = date.timeIntervalSinceNow
        guard interval > 0 else { return }

        shutdownTimer = .scheduledTimer(withTimeInterval: interval, repeats: false) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.shutdownAll()
            }
        }
    }

    func cancelShutdown() {
        shutdownTimer?.invalidate()
        shutdownTimer = nil
        shutdownDate = nil
    }

    var formattedShutdownTime: String? {
        guard let shutdownDate else { return nil }
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: shutdownDate)
    }

    var formattedRemainingTime: String? {
        guard let shutdownDate else { return nil }
        let remaining = shutdownDate.timeIntervalSinceNow
        guard remaining > 0 else { return nil }

        let totalMinutes = Int(remaining) / 60
        let hours = totalMinutes / 60
        let minutes = totalMinutes % 60

        if hours > 0 {
            return "\(hours)h \(minutes)min"
        }
        return "\(minutes) min"
    }

    // MARK: Private

    private func startPolling() {
        pollTimer = .scheduledTimer(withTimeInterval: Timing.poll, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self else { return }
                if !self.caffeinateTransitioning {
                    let running = Shell.isCaffeinateRunning
                    if running != self.caffeinateOn {
                        self.caffeinateOn = running
                    }
                }
            }
        }
    }

    private func shutdownAll() {
        if caffeinateOn  { Shell.unloadLaunchAgent(); caffeinateOn = false }
        if jiggleOn      { setJiggle(false) }
        if autoApproveOn { setAutoApprove(false) }
        cancelShutdown()
    }
}
