import Foundation
import SwiftData

@Model
final class WalkSession {
    var id: UUID
    var startedAt: Date
    var completedAt: Date?
    var durationSeconds: Int
    var wasSkipped: Bool
    var healthKitWorkoutID: UUID?

    init(startedAt: Date = .now, durationSeconds: Int = AppConstants.defaultWalkDurationMinutes * 60) {
        self.id = UUID()
        self.startedAt = startedAt
        self.completedAt = nil
        self.durationSeconds = durationSeconds
        self.wasSkipped = false
    }

    var isCompleted: Bool { completedAt != nil }

    var actualDurationSeconds: Int? {
        guard let completedAt else { return nil }
        return Int(completedAt.timeIntervalSince(startedAt))
    }
}
