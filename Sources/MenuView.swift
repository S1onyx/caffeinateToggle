import SwiftUI

struct MenuView: View {
    @Bindable var state: AppState

    enum TimerMode: String, CaseIterable {
        case duration = "Dauer"
        case fixed = "Uhrzeit"
    }

    @State private var timerMode: TimerMode = .duration
    @State private var timerHours: Int = 1
    @State private var timerMinutes: Int = 0
    @State private var timerFixedTime: Date = {
        let cal = Calendar.current
        var comp = cal.dateComponents([.year, .month, .day], from: .now)
        comp.hour = 18
        comp.minute = 0
        return cal.date(from: comp) ?? .now
    }()

    private let pad: CGFloat = 14

    var body: some View {
        VStack(spacing: 0) {
            featureToggles
                .padding(.top, 6)

            divider

            timerSection

            if state.shutdownDate != nil {
                divider
                timerStatus
            }

            divider

            quitButton
                .padding(.bottom, 6)
        }
        .frame(width: 240)
    }

    // MARK: - Toggles

    private var featureToggles: some View {
        VStack(spacing: 0) {
            featureRow("Caffeinate", icon: Symbol.caff, isOn: caffeinateBinding)
            featureRow("Mouse Jiggle", icon: Symbol.jiggle, isOn: jiggleBinding)
            featureRow("Auto-Approve", icon: Symbol.approve, isOn: approveBinding)
        }
    }

    private func featureRow(_ title: String, icon: String, isOn: Binding<Bool>) -> some View {
        HStack {
            Image(systemName: icon)
                .frame(width: 18)
                .foregroundStyle(isOn.wrappedValue ? .primary : .tertiary)
            Text(title)
                .font(.system(.body, design: .default))
            Spacer()
            Toggle("", isOn: isOn)
                .labelsHidden()
                .toggleStyle(.switch)
                .controlSize(.mini)
        }
        .padding(.horizontal, pad)
        .padding(.vertical, 4)
    }

    // MARK: - Timer

    private var timerSection: some View {
        VStack(spacing: 10) {
            Picker("", selection: $timerMode) {
                ForEach(TimerMode.allCases, id: \.self) { Text($0.rawValue).tag($0) }
            }
            .pickerStyle(.segmented)

            // Input
            switch timerMode {
            case .duration: durationInput
            case .fixed:    fixedInput
            }

            // Presets
            HStack(spacing: 6) {
                switch timerMode {
                case .duration:
                    ForEach([1, 2, 4, 8], id: \.self) { h in
                        presetButton("\(h)h") {
                            timerHours = h
                            timerMinutes = 0
                        }
                    }
                case .fixed:
                    ForEach([17, 18, 20, 22], id: \.self) { h in
                        presetButton("\(h):00") {
                            var comp = Calendar.current.dateComponents([.year, .month, .day], from: .now)
                            comp.hour = h
                            comp.minute = 0
                            if let d = Calendar.current.date(from: comp) {
                                timerFixedTime = d
                            }
                        }
                    }
                }
            }

            // Starten
            Button { startTimer() } label: {
                Text("Starten")
                    .frame(maxWidth: .infinity)
            }
            .controlSize(.regular)
            .buttonStyle(.borderedProminent)
            .disabled(timerMode == .duration && timerHours == 0 && timerMinutes == 0)
        }
        .padding(.horizontal, pad)
        .padding(.vertical, 6)
    }

    private var durationInput: some View {
        HStack {
            Spacer()
            DatePicker("", selection: durationBinding, displayedComponents: .hourAndMinute)
                .labelsHidden()
            Spacer()
        }
    }

    private var durationBinding: Binding<Date> {
        Binding(
            get: {
                Calendar.current.date(
                    from: DateComponents(hour: timerHours, minute: timerMinutes)
                ) ?? Date.distantPast
            },
            set: { newValue in
                let comps = Calendar.current.dateComponents([.hour, .minute], from: newValue)
                timerHours = comps.hour ?? 0
                timerMinutes = comps.minute ?? 0
            }
        )
    }

    private var fixedInput: some View {
        HStack {
            Spacer()
            DatePicker("", selection: $timerFixedTime, displayedComponents: .hourAndMinute)
                .labelsHidden()
            Spacer()
        }
    }

    private func presetButton(_ label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(label)
                .font(.caption)
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.bordered)
        .controlSize(.small)
    }

    private func startTimer() {
        switch timerMode {
        case .duration:
            state.scheduleShutdown(at: TimerPreset.relative(hours: timerHours, minutes: timerMinutes))
        case .fixed:
            let cal = Calendar.current
            let c = cal.dateComponents([.hour, .minute], from: timerFixedTime)
            if let d = TimerPreset.fixedHour(c.hour ?? 18, minute: c.minute ?? 0) {
                state.scheduleShutdown(at: d)
            }
        }
    }

    // MARK: - Timer Status

    private var timerStatus: some View {
        HStack {
            if let time = state.formattedShutdownTime,
               let remaining = state.formattedRemainingTime {
                Image(systemName: Symbol.timer)
                    .foregroundStyle(.orange)
                VStack(alignment: .leading, spacing: 1) {
                    Text("Aus um \(time)")
                        .font(.caption.weight(.medium))
                    Text("noch \(remaining)")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Button("Stopp") { state.cancelShutdown() }
                    .buttonStyle(.bordered)
                    .controlSize(.mini)
            }
        }
        .padding(.horizontal, pad)
        .padding(.vertical, 4)
    }

    // MARK: - Quit

    private var quitButton: some View {
        HStack {
            Button { NSApplication.shared.terminate(nil) } label: {
                Label("Beenden", systemImage: "power")
                    .foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)
            Spacer()
        }
        .padding(.horizontal, pad)
        .padding(.vertical, 4)
    }

    // MARK: - Helpers

    private var divider: some View {
        Divider().padding(.vertical, 4)
    }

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
