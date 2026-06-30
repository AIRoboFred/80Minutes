import SwiftUI

enum AppTheme {

    // MARK: — Per-state arc color

    static func arcColor(for state: WalkState, intervalSeconds: Int, walkDurationSeconds: Int) -> Color {
        switch state {
        case .dormant:
            return .gray.opacity(0.4)

        case .countdown(let remaining):
            // Green family: light mint (just reset) → deep forest green (about to expire)
            let progress = 1.0 - (Double(remaining) / Double(max(1, intervalSeconds)))
            return greenShade(intensity: progress)

        case .snoozed:
            // Muted slate blue — calm holding state
            return Color(hue: 0.62, saturation: 0.30, brightness: 0.72)

        case .overdue(let elapsed):
            // Red family: soft rose → deep crimson, caps out at 10 min
            let maxUrgencySeconds = 10 * 60
            let progress = min(Double(elapsed) / Double(maxUrgencySeconds), 1.0)
            return redShade(intensity: progress)

        case .walking(let elapsed):
            // Blue family: steady mid-blue, nudges slightly deeper as walk progresses
            let progress = min(Double(elapsed) / Double(max(1, walkDurationSeconds)), 1.0)
            return blueShade(intensity: progress)
        }
    }

    // MARK: — Arc progress (0…1 trim value)

    static func arcProgress(for state: WalkState, intervalSeconds: Int, walkDurationSeconds: Int) -> Double {
        switch state {
        case .dormant:
            return 0
        case .countdown(let remaining):
            // Drains from 1.0 → 0.0
            return Double(remaining) / Double(max(1, intervalSeconds))
        case .snoozed(let remaining):
            // Treat snooze as its own short countdown — drains from 1.0
            // We don't have total snooze seconds here so keep it gentle
            return Double(remaining) / Double(max(1, remaining + 1)) // always nearly full
        case .overdue(let elapsed):
            // Fills 0 → 1 over 10 min
            return min(Double(elapsed) / Double(10 * 60), 1.0)
        case .walking(let elapsed):
            // Fills 0 → 1 over target duration
            return min(Double(elapsed) / Double(max(1, walkDurationSeconds)), 1.0)
        }
    }

    // MARK: — State label text

    static func label(for state: WalkState) -> String {
        switch state {
        case .dormant:     return "Dormant"
        case .countdown:   return "Next Walk In"
        case .snoozed:     return "Snoozed"
        case .overdue:     return "Walk Overdue"
        case .walking:     return "Walking"
        }
    }

    // MARK: — Tap hint text (shown below time)

    static func tapHint(for state: WalkState) -> String {
        switch state {
        case .dormant:     return "Tap to walk early"
        case .countdown:   return "Tap to walk early"
        case .snoozed:     return "Tap to start walk"
        case .overdue:     return "Tap to start walk"
        case .walking:     return "Tap to finish"
        }
    }

    // MARK: — Private color builders

    private static func greenShade(intensity: Double) -> Color {
        // 0.0 → light mint  (H:0.42 S:0.28 B:0.92)
        // 1.0 → forest green (H:0.38 S:0.82 B:0.40)
        let h = lerp(0.42, 0.38, t: intensity)
        let s = lerp(0.28, 0.82, t: intensity)
        let b = lerp(0.92, 0.40, t: intensity)
        return Color(hue: h, saturation: s, brightness: b)
    }

    private static func redShade(intensity: Double) -> Color {
        // 0.0 → soft rose   (H:0.00 S:0.30 B:0.95)
        // 1.0 → deep crimson (H:0.00 S:0.88 B:0.52)
        let s = lerp(0.30, 0.88, t: intensity)
        let b = lerp(0.95, 0.52, t: intensity)
        return Color(hue: 0.00, saturation: s, brightness: b)
    }

    private static func blueShade(intensity: Double) -> Color {
        // 0.0 → sky blue    (H:0.60 S:0.55 B:0.82)
        // 1.0 → ocean blue  (H:0.60 S:0.80 B:0.58)
        let s = lerp(0.55, 0.80, t: intensity)
        let b = lerp(0.82, 0.58, t: intensity)
        return Color(hue: 0.60, saturation: s, brightness: b)
    }

    private static func lerp(_ a: Double, _ b: Double, t: Double) -> Double {
        a + (b - a) * max(0, min(1, t))
    }
}
