import Foundation
import HealthKit

final class HealthKitService: ObservableObject {
    static let shared = HealthKitService()

    private let store = HKHealthStore()

    @Published var isAuthorized = false
    @Published var todayStepCount: Int = 0

    private let walkingType = HKObjectType.workoutType()
    private let stepType = HKQuantityType(.stepCount)

    // MARK: — Authorization

    func requestAuthorization() async -> Bool {
        guard HKHealthStore.isHealthDataAvailable() else { return false }

        let typesToShare: Set<HKSampleType> = [HKObjectType.workoutType()]
        let typesToRead: Set<HKObjectType> = [
            HKObjectType.workoutType(),
            HKQuantityType(.stepCount)
        ]

        do {
            try await store.requestAuthorization(toShare: typesToShare, read: typesToRead)
            await MainActor.run { self.isAuthorized = true }
            await fetchTodaySteps()
            return true
        } catch {
            return false
        }
    }

    // MARK: — Write workout

    func logWalkWorkout(start: Date, end: Date) async {
        let workout = HKWorkout(
            activityType: .walking,
            start: start,
            end: end
        )
        do {
            try await store.save(workout)
        } catch {
            // Silently fail — HealthKit write is best-effort
        }
    }

    // MARK: — Read steps

    func fetchTodaySteps() async {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: .now)
        let predicate = HKQuery.predicateForSamples(withStart: startOfDay, end: .now)

        let descriptor = HKStatisticsQueryDescriptor(
            predicate: HKSamplePredicate.quantitySample(type: stepType, predicate: predicate),
            options: .cumulativeSum
        )

        do {
            let result = try await descriptor.result(for: store)
            let steps = result?.sumQuantity()?.doubleValue(for: .count()) ?? 0
            await MainActor.run { self.todayStepCount = Int(steps) }
        } catch {
            // Ignore — steps are a nice-to-have display
        }
    }
}
