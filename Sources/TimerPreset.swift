import Foundation

enum TimerPreset {
    static func fixedHour(_ hour: Int, minute: Int = 0) -> Date? {
        let calendar = Calendar.current
        var components = calendar.dateComponents([.year, .month, .day], from: .now)
        components.hour = hour
        components.minute = minute
        components.second = 0

        guard var target = calendar.date(from: components) else { return nil }
        if target <= .now {
            target = calendar.date(byAdding: .day, value: 1, to: target) ?? target
        }
        return target
    }

    static func relative(hours: Int, minutes: Int = 0) -> Date {
        .now.addingTimeInterval(TimeInterval(hours) * 3600 + TimeInterval(minutes) * 60)
    }
}
