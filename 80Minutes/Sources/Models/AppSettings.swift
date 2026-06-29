import Foundation
import SwiftData

@Model
final class AppSettings {
    var reminderIntervalMinutes: Int
    var walkDurationMinutes: Int
    var activeHoursStart: Int   // hour 0–23
    var activeHoursEnd: Int     // hour 0–23
    var weekendsEnabled: Bool
    var hapticsEnabled: Bool
    var notificationsEnabled: Bool
    var colorSchemeRaw: String  // "system" | "light" | "dark"

    init() {
        self.reminderIntervalMinutes = AppConstants.defaultReminderIntervalMinutes
        self.walkDurationMinutes = AppConstants.defaultWalkDurationMinutes
        self.activeHoursStart = AppConstants.defaultActiveHoursStart
        self.activeHoursEnd = AppConstants.defaultActiveHoursEnd
        self.weekendsEnabled = true
        self.hapticsEnabled = true
        self.notificationsEnabled = true
        self.colorSchemeRaw = "system"
    }
}
