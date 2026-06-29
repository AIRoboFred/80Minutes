import Foundation
import Combine
import UIKit

@MainActor
final class TimerService: ObservableObject {
    static let shared = TimerService()

    @Published var isRunning = false
    @Published var secondsRemaining: Int = 0
    @Published var sessionCompleted = false

    private var timer: Timer?
    private var backgroundTask: UIBackgroundTaskIdentifier = .invalid
    private var totalDuration: Int = 0

    var progress: Double {
        guard totalDuration > 0 else { return 0 }
        return Double(totalDuration - secondsRemaining) / Double(totalDuration)
    }

    func start(durationMinutes: Int) {
        totalDuration = durationMinutes * 60
        secondsRemaining = totalDuration
        isRunning = true
        sessionCompleted = false

        beginBackgroundTask()

        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.tick()
            }
        }
    }

    func stop() {
        timer?.invalidate()
        timer = nil
        isRunning = false
        endBackgroundTask()
    }

    private func tick() {
        guard secondsRemaining > 0 else {
            complete()
            return
        }
        secondsRemaining -= 1
    }

    private func complete() {
        stop()
        sessionCompleted = true
        HapticService.shared.success()
    }

    // MARK: — Background task support

    private func beginBackgroundTask() {
        backgroundTask = UIApplication.shared.beginBackgroundTask { [weak self] in
            self?.endBackgroundTask()
        }
    }

    private func endBackgroundTask() {
        guard backgroundTask != .invalid else { return }
        UIApplication.shared.endBackgroundTask(backgroundTask)
        backgroundTask = .invalid
    }
}
