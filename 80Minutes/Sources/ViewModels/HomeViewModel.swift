import Foundation
import SwiftData
import Combine

@MainActor
final class HomeViewModel: ObservableObject {
    @Published var todayRecord: DailyRecord?
    @Published var currentStreak: Int = 0
    @Published var nextWalkIn: String = ""

    private var timer: AnyCancellable?

    func onAppear(modelContext: ModelContext) {
        ensureTodayRecord(modelContext: modelContext)
        loadStreak(modelContext: modelContext)
        startCountdownTimer()
    }

    func onDisappear() {
        timer?.cancel()
    }

    // MARK: — Daily record

    private func ensureTodayRecord(modelContext: ModelContext) {
        let today = Calendar.current.startOfDay(for: .now)
        let predicate = #Predicate<DailyRecord> { $0.date == today }
        let fetch = FetchDescriptor<DailyRecord>(predicate: predicate)

        if let existing = try? modelContext.fetch(fetch), let record = existing.first {
            todayRecord = record
        } else {
            let record = DailyRecord(date: .now)
            modelContext.insert(record)
            todayRecord = record
        }
    }

    // MARK: — Streak

    private func loadStreak(modelContext: ModelContext) {
        let fetch = FetchDescriptor<DailyRecord>(
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        guard let records = try? modelContext.fetch(fetch) else { return }

        var streak = 0
        var checkDate = Calendar.current.startOfDay(for: .now)

        for record in records {
            let recordDay = Calendar.current.startOfDay(for: record.date)
            if recordDay == checkDate && record.goalMet {
                streak += 1
                checkDate = Calendar.current.date(byAdding: .day, value: -1, to: checkDate) ?? checkDate
            } else {
                break
            }
        }
        currentStreak = streak
    }

    // MARK: — Countdown

    private func startCountdownTimer() {
        timer = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.updateCountdown()
            }
        updateCountdown()
    }

    private func updateCountdown() {
        // Reads next pending notification trigger time
        UNNextFireDateProvider.shared.nextFireDate { [weak self] date in
            guard let date else {
                self?.nextWalkIn = "No reminder set"
                return
            }
            let diff = Int(date.timeIntervalSinceNow)
            if diff <= 0 {
                self?.nextWalkIn = "Now!"
            } else {
                let m = diff / 60
                let s = diff % 60
                self?.nextWalkIn = String(format: "%d:%02d", m, s)
            }
        }
    }
}

// Lightweight helper to read notification fire dates without blocking
final class UNNextFireDateProvider {
    static let shared = UNNextFireDateProvider()
    private var cached: Date?
    private var lastFetch: Date = .distantPast

    func nextFireDate(completion: @escaping (Date?) -> Void) {
        // Throttle UNUserNotificationCenter calls to once per 10 seconds
        if Date.now.timeIntervalSince(lastFetch) < 10 {
            completion(cached)
            return
        }
        lastFetch = .now
        UNUserNotificationCenter.current().getPendingNotificationRequests { requests in
            let dates = requests.compactMap { req -> Date? in
                (req.trigger as? UNTimeIntervalNotificationTrigger)?.nextTriggerDate()
            }.sorted()
            DispatchQueue.main.async {
                self.cached = dates.first
                completion(dates.first)
            }
        }
    }
}

import UserNotifications
