import SwiftUI
import SwiftData

struct HistoryView: View {
    @Query(sort: \DailyRecord.date, order: .reverse) private var records: [DailyRecord]
    @StateObject private var healthKit = HealthKitService.shared

    var body: some View {
        NavigationStack {
            List {
                Section("This Week") {
                    weekBarChart
                }

                Section("Daily Log") {
                    if records.isEmpty {
                        ContentUnavailableView(
                            "No walks yet",
                            systemImage: "figure.walk.circle",
                            description: Text("Complete your first walk to see history here.")
                        )
                    } else {
                        ForEach(records) { record in
                            DailyRecordRow(record: record)
                        }
                    }
                }
            }
            .navigationTitle("History")
            .navigationBarTitleDisplayMode(.large)
            .onAppear {
                Task { await healthKit.fetchTodaySteps() }
            }
        }
    }

    private var weekBarChart: some View {
        HStack(alignment: .bottom, spacing: 8) {
            ForEach(lastSevenDays, id: \.self) { day in
                let record = records.first {
                    Calendar.current.isDate($0.date, inSameDayAs: day)
                }
                VStack(spacing: 4) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(barColor(for: record))
                        .frame(width: 32, height: barHeight(for: record))
                    Text(dayLabel(day))
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
    }

    private var lastSevenDays: [Date] {
        (0..<7).compactMap {
            Calendar.current.date(byAdding: .day, value: -6 + $0, to: .now)
        }
    }

    private func barColor(for record: DailyRecord?) -> Color {
        guard let record else { return Color.secondary.opacity(0.2) }
        return record.goalMet(target: dailyGoal) ? .green : .orange
    }

    private func barHeight(for record: DailyRecord?) -> CGFloat {
        let completed = record?.completedWalks ?? 0
        return Swift.max(8, CGFloat(completed) / CGFloat(dailyGoal) * 80)
    }

    // Default daily goal: 10 active hours / 30 min interval = 20
    private var dailyGoal: Int {
        let interval = UserDefaults.standard.integer(forKey: "reminderIntervalMinutes")
        let start = UserDefaults.standard.integer(forKey: "activeHoursStart")
        let end = UserDefaults.standard.integer(forKey: "activeHoursEnd")
        let resolvedInterval = interval > 0 ? interval : AppConstants.defaultReminderIntervalMinutes
        let hours = max(0, (end > 0 ? end : AppConstants.defaultActiveHoursEnd) - (start > 0 ? start : AppConstants.defaultActiveHoursStart))
        return max(1, (hours * 60) / resolvedInterval)
    }

    private func dayLabel(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return formatter.string(from: date)
    }
}

private struct DailyRecordRow: View {
    let record: DailyRecord

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(record.date, style: .date)
                    .font(.subheadline.weight(.medium))
                Text("\(record.completedWalks) walks · \(record.totalWalkMinutes) min")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
    }
}
