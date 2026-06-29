import SwiftUI
import SwiftData

struct WalkTimerView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @StateObject private var timer = TimerService.shared
    @State private var sessionStart: Date = .now
    @AppStorage("walkDurationMinutes") private var walkDurationMinutes = AppConstants.defaultWalkDurationMinutes

    var body: some View {
        ZStack {
            Color(.systemBackground).ignoresSafeArea()

            if timer.sessionCompleted {
                completionView
            } else {
                timerView
            }
        }
        .onAppear {
            sessionStart = .now
            timer.start(durationMinutes: walkDurationMinutes)
        }
        .onDisappear {
            timer.stop()
        }
    }

    // MARK: — Timer view

    private var timerView: some View {
        VStack(spacing: 48) {
            Spacer()

            timerRing

            Text("Keep walking!")
                .font(.title2)
                .foregroundStyle(.secondary)

            Spacer()

            Button("Stop Early") {
                timer.stop()
                dismiss()
            }
            .foregroundStyle(.secondary)
            .padding(.bottom, 32)
        }
    }

    private var timerRing: some View {
        ZStack {
            Circle()
                .stroke(Color.secondary.opacity(0.15), lineWidth: 16)

            Circle()
                .trim(from: 0, to: timer.progress)
                .stroke(Color.green, style: StrokeStyle(lineWidth: 16, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.linear(duration: 1), value: timer.progress)

            VStack(spacing: 8) {
                Image(systemName: "figure.walk")
                    .font(.largeTitle)
                    .foregroundStyle(.green)

                Text(timeString(from: timer.secondsRemaining))
                    .font(.system(size: 54, weight: .bold, design: .rounded))
                    .monospacedDigit()
            }
        }
        .frame(width: 240, height: 240)
    }

    // MARK: — Completion view

    private var completionView: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 80))
                .foregroundStyle(.green)
                .scaleEffect(1.0)
                .animation(.spring(duration: 0.5), value: timer.sessionCompleted)

            Text("Walk Complete!")
                .font(.largeTitle.bold())

            Text("Great job — you just moved for \(walkDurationMinutes) minutes.")
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            Spacer()

            Button("Done") {
                recordCompletion()
                dismiss()
            }
            .font(.headline)
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.green)
            .foregroundStyle(.white)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .padding(.horizontal)
            .padding(.bottom, 32)
        }
    }

    // MARK: — Helpers

    private func timeString(from seconds: Int) -> String {
        String(format: "%d:%02d", seconds / 60, seconds % 60)
    }

    private func recordCompletion() {
        let endDate = Date.now
        let session = WalkSession(startedAt: sessionStart, durationSeconds: walkDurationMinutes * 60)
        session.completedAt = endDate
        modelContext.insert(session)

        // Update today's record
        let today = Calendar.current.startOfDay(for: .now)
        let predicate = #Predicate<DailyRecord> { $0.date == today }
        let fetch = FetchDescriptor<DailyRecord>(predicate: predicate)
        if let record = (try? modelContext.fetch(fetch))?.first {
            record.completedWalks += 1
            record.totalWalkSeconds += walkDurationMinutes * 60
        }

        // Log to HealthKit (fire and forget)
        Task {
            await HealthKitService.shared.logWalkWorkout(start: sessionStart, end: endDate)
        }

        // Schedule next reminder
        NotificationService.shared.scheduleNextReminder(
            intervalMinutes: AppConstants.defaultReminderIntervalMinutes,
            activeStart: AppConstants.defaultActiveHoursStart,
            activeEnd: AppConstants.defaultActiveHoursEnd
        )
    }
}
