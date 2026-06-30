import Foundation

enum AppConstants {
    // MARK: — Branding (change here to rebrand)
    static let appName = "80 Minutes"
    static let appTagline = "Walk more. Sit less."

    // MARK: — Defaults
    static let defaultReminderIntervalMinutes: Int = 30
    static let defaultWalkDurationMinutes: Int = 5
    static let defaultActiveHoursStart: Int = 8    // 08:00
    static let defaultActiveHoursEnd: Int = 18     // 18:00
    static let defaultSnoozeDurationMinutes: Int = 10
    // Daily goal is calculated dynamically: (endHour - startHour) * 60 / intervalMinutes

    // MARK: — Notification identifiers
    static let walkReminderCategoryID = "WALK_REMINDER"
    static let walkReminderNotificationID = "walk.reminder"
    static let weeklySummaryNotificationID = "walk.weekly_summary"

    // MARK: — Notification action identifiers
    static let actionStartWalk = "ACTION_START_WALK"
    static let actionSnooze = "ACTION_SNOOZE"
    static let actionSkip = "ACTION_SKIP"
}
