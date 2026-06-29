import Foundation
import UserNotifications

@MainActor
final class NotificationService: NSObject, ObservableObject {
    static let shared = NotificationService()

    @Published var authorizationStatus: UNAuthorizationStatus = .notDetermined

    override init() {
        super.init()
        UNUserNotificationCenter.current().delegate = self
    }

    // MARK: — Permission

    func requestAuthorization() async -> Bool {
        do {
            let granted = try await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .sound, .badge])
            await refreshStatus()
            return granted
        } catch {
            return false
        }
    }

    func refreshStatus() async {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        authorizationStatus = settings.authorizationStatus
    }

    // MARK: — Scheduling

    /// Clears all pending walk reminders and schedules the next one.
    func scheduleNextReminder(intervalMinutes: Int, activeStart: Int, activeEnd: Int) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(
            withIdentifiers: [AppConstants.walkReminderNotificationID]
        )

        guard isWithinActiveHours(start: activeStart, end: activeEnd) else { return }

        let content = UNMutableNotificationContent()
        content.title = AppConstants.appName
        content.body = "Time for your 5-minute walk! Your body will thank you."
        content.sound = .default
        content.categoryIdentifier = AppConstants.walkReminderCategoryID

        let trigger = UNTimeIntervalNotificationTrigger(
            timeInterval: TimeInterval(intervalMinutes * 60),
            repeats: false
        )

        let request = UNNotificationRequest(
            identifier: AppConstants.walkReminderNotificationID,
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request)
    }

    func cancelAllReminders() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }

    // MARK: — Action categories

    func registerNotificationCategories() {
        let startAction = UNNotificationAction(
            identifier: AppConstants.actionStartWalk,
            title: "Start Walk",
            options: .foreground
        )
        let snoozeAction = UNNotificationAction(
            identifier: AppConstants.actionSnooze,
            title: "Snooze 10 min"
        )
        let skipAction = UNNotificationAction(
            identifier: AppConstants.actionSkip,
            title: "Skip",
            options: .destructive
        )

        let category = UNNotificationCategory(
            identifier: AppConstants.walkReminderCategoryID,
            actions: [startAction, snoozeAction, skipAction],
            intentIdentifiers: []
        )

        UNUserNotificationCenter.current().setNotificationCategories([category])
    }

    // MARK: — Helpers

    private func isWithinActiveHours(start: Int, end: Int) -> Bool {
        let hour = Calendar.current.component(.hour, from: .now)
        return hour >= start && hour < end
    }
}

// MARK: — UNUserNotificationCenterDelegate

extension NotificationService: UNUserNotificationCenterDelegate {
    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .sound]
    }

    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse
    ) async {
        switch response.actionIdentifier {
        case AppConstants.actionSnooze:
            await MainActor.run {
                NotificationService.shared.scheduleNextReminder(
                    intervalMinutes: 10,
                    activeStart: AppConstants.defaultActiveHoursStart,
                    activeEnd: AppConstants.defaultActiveHoursEnd
                )
            }
        default:
            break
        }
    }
}
