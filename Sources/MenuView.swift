import SwiftUI

struct MenuView: View {
    @Bindable var state: AppState

    var body: some View {
        featureToggles
        Divider()
        timerMenu
        shutdownStatus
        Divider()
        quitButton
    }

    // MARK: Feature Toggles

    @ViewBuilder
    private var featureToggles: some View {
        Toggle(isOn: caffeinateBinding) {
            Label("Caffeinate", systemImage: Symbol.caff)
        }
        .keyboardShortcut("s")

        Toggle(isOn: jiggleBinding) {
            Label("Mouse Jiggle", systemImage: Symbol.jiggle)
        }
        .keyboardShortcut("j")

        Toggle(isOn: approveBinding) {
            Label("Auto-Approve", systemImage: Symbol.approve)
        }
        .keyboardShortcut("a")
    }

    // MARK: Timer

    @ViewBuilder
    private var timerMenu: some View {
        Menu {
            Section("Feste Uhrzeit") {
                ForEach([17, 18, 20, 22], id: \.self) { hour in
                    Button("Bis \(hour):00") {
                        guard let date = TimerPreset.fixedHour(hour) else { return }
                        state.scheduleShutdown(at: date)
                    }
                }
            }
            Section("Relative Dauer") {
                ForEach([1, 2, 4, 8], id: \.self) { hours in
                    Button("\(hours)h ab jetzt") {
                        state.scheduleShutdown(at: TimerPreset.relative(hours: hours))
                    }
                }
            }
            Divider()
            Button("Timer aus") {
                state.cancelShutdown()
            }
            .disabled(state.shutdownDate == nil)
        } label: {
            Label("Timer", systemImage: Symbol.timer)
        }
    }

    @ViewBuilder
    private var shutdownStatus: some View {
        if let time = state.formattedShutdownTime {
            Label("Aus um \(time)", systemImage: Symbol.timer)
        }
    }

    // MARK: Quit

    private var quitButton: some View {
        Button("Beenden") {
            NSApplication.shared.terminate(nil)
        }
        .keyboardShortcut("q")
    }

    // MARK: Bindings

    private var caffeinateBinding: Binding<Bool> {
        Binding(get: { state.caffeinateOn }, set: { state.setCaffeinate($0) })
    }

    private var jiggleBinding: Binding<Bool> {
        Binding(get: { state.jiggleOn }, set: { state.setJiggle($0) })
    }

    private var approveBinding: Binding<Bool> {
        Binding(get: { state.autoApproveOn }, set: { state.setAutoApprove($0) })
    }
}
