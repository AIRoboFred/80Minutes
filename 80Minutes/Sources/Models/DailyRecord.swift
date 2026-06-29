import Foundation
import SwiftData

@Model
final class DailyRecord {
    var id: UUID
    var date: Date          // normalized to start-of-day
    var completedWalks: Int
    var skippedWalks: Int
    var totalWalkSeconds: Int
    var stepCount: Int

    init(date: Date = .now) {
        self.id = UUID()
        self.date = Calendar.current.startOfDay(for: date)
        self.completedWalks = 0
        self.skippedWalks = 0
        self.totalWalkSeconds = 0
        self.stepCount = 0
    }

    var goalMet: Bool { completedWalks >= AppConstants.defaultDailyWalkGoal }
    var totalWalkMinutes: Int { totalWalkSeconds / 60 }
}
