import Foundation
import SwiftUI
import AudioToolbox
import SwiftData

@MainActor
final class WalkSessionManager: ObservableObject {

    // MARK: — Published state

    @Published var state: WalkState = .dormant
    @Published var todayCompleted: Int = 0
    @Published var todayGoal: Int = 20

    // MARK: — Settings (kept in sync from SettingsView via update())

    var intervalMinutes: Int = AppConstants.defaultReminderIntervalMinutes
    var walkDurationMinutes: Int = AppConstants.defaultWalkDurationMinutes
    var activeHoursStart: Int = AppConstants.defaultActiveHoursStart
    var activeHoursEnd: Int = AppConstants.defaultActiveHoursEnd
    var snoozeDurationMinutes: Int = AppConstants.defaultSnoozeDurationMinutes
    var audioEnabled: Bool = true
    var hapticsEnabled: Bool = true

    // Injected by the root view on first appear
    var modelContext: ModelContext?

    // MARK: — Private

    private var timer: Timer?
    private var sessionStart: Date?
    private let overdueBeepIntervalSeconds = 60

    // MARK: — Lifecycle

    func start() {
        recalculateGoal()
        loadTodayRecord()
        state = computeInitialState()
        startTimer()
    }

    func stop() {
        timer?.invalidate()
        timer = nil
    }

    // Called from SettingsView whenever a setting changes
    func settingsDidChange() {
        recalculateGoal()
        // If currently in countdown, reset it to the new interval
        if case .countdown = state {
            state = .countdown(secondsRemaining: intervalMinutes * 60)
        }
    }

    // MARK: — User actions

    func primaryTapped() {
        switch state {
        case .dormant, .countdown, .snoozed, .overdue:
            beginWalk()
        case .walking:
            endWalk()
        }
    }

    func snooze() {
        guard case .overdue = state else { return }
        state = .snoozed(secondsRemaining: snoozeDurationMinutes * 60)
    }

    // MARK: — Walk lifecycle

    private func beginWalk() {
        sessionStart = .now
        state = .walking(secondsElapsed: 0)
        feedback(heavy: true)
    }

    private func endWalk() {
        guard case .walking(let elapsed) = state, let start = sessionStart else { return }

        let session = WalkSession(startedAt: start, durationSeconds: elapsed)
        session.completedAt = .now
        if let ctx = modelContext {
            ctx.insert(session)
            upsertTodayRecord(ctx: ctx, additionalSeconds: elapsed)
        }

        todayCompleted += 1
        feedback(heavy: false)
        sessionStart = nil

        Task { await HealthKitService.shared.logWalkWorkout(start: start, end: .now) }

        state = .countdown(secondsRemaining: intervalMinutes * 60)
    }

    // MARK: — Timer

    private func startTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.tick() }
        }
    }

    private func tick() {
        switch state {

        case .dormant:
            if isWithinActiveHours() {
                state = .countdown(secondsRemaining: intervalMinutes * 60)
            }

        case .countdown(let remaining):
            if !isWithinActiveHours() {
                state = .dormant
            } else if remaining <= 1 {
                state = .overdue(secondsElapsed: 0)
                alert()
            } else {
                state = .countdown(secondsRemaining: remaining - 1)
            }

        case .snoozed(let remaining):
            if remaining <= 1 {
                state = .overdue(secondsElapsed: 0)
                alert()
            } else {
                state = .snoozed(secondsRemaining: remaining - 1)
            }

        case .overdue(let elapsed):
            if !isWithinActiveHours() {
                state = .dormant
            } else {
                // Re-alert every minute
                if elapsed > 0 && elapsed % overdueBeepIntervalSeconds == 0 {
                    alert()
                }
                state = .overdue(secondsElapsed: elapsed + 1)
            }

        case .walking(let elapsed):
            let targetSeconds = walkDurationMinutes * 60
            if elapsed == targetSeconds {
                alert()
            }
            state = .walking(secondsElapsed: elapsed + 1)
        }
    }

    // MARK: — Helpers

    private func computeInitialState() -> WalkState {
        isWithinActiveHours() ? .countdown(secondsRemaining: intervalMinutes * 60) : .dormant
    }

    func isWithinActiveHours() -> Bool {
        let hour = Calendar.current.component(.hour, from: .now)
        return hour >= activeHoursStart && hour < activeHoursEnd
    }

    private func alert() {
        // Only beep/vibrate during active hours
        guard isWithinActiveHours() else { return }
        if audioEnabled { AudioServicesPlaySystemSound(1005) }
        if hapticsEnabled { HapticService.shared.warning() }
    }

    private func feedback(heavy: Bool) {
        guard hapticsEnabled else { return }
        heavy ? HapticService.shared.impact(.heavy) : HapticService.shared.success()
    }

    func recalculateGoal() {
        let hours = max(0, activeHoursEnd - activeHoursStart)
        todayGoal = max(1, (hours * 60) / max(1, intervalMinutes))
    }

    // MARK: — SwiftData

    private func loadTodayRecord() {
        guard let ctx = modelContext else { return }
        let today = Calendar.current.startOfDay(for: .now)
        let predicate = #Predicate<DailyRecord> { $0.date == today }
        let fetch = FetchDescriptor<DailyRecord>(predicate: predicate)
        todayCompleted = (try? ctx.fetch(fetch))?.first?.completedWalks ?? 0
    }

    private func upsertTodayRecord(ctx: ModelContext, additionalSeconds: Int) {
        let today = Calendar.current.startOfDay(for: .now)
        let predicate = #Predicate<DailyRecord> { $0.date == today }
        let fetch = FetchDescriptor<DailyRecord>(predicate: predicate)

        if let record = (try? ctx.fetch(fetch))?.first {
            record.completedWalks += 1
            record.totalWalkSeconds += additionalSeconds
        } else {
            let record = DailyRecord(date: .now)
            record.completedWalks = 1
            record.totalWalkSeconds = additionalSeconds
            ctx.insert(record)
        }
    }
}
