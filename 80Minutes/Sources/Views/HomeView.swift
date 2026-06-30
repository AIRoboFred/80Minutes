import SwiftUI
import SwiftData

struct HomeView: View {
    @EnvironmentObject var manager: WalkSessionManager
    @Environment(\.modelContext) private var modelContext

    @State private var isPulsing = false

    private var intervalSeconds: Int { manager.intervalMinutes * 60 }
    private var walkDurationSeconds: Int { manager.walkDurationMinutes * 60 }

    private var arcColor: Color {
        AppTheme.arcColor(for: manager.state, intervalSeconds: intervalSeconds, walkDurationSeconds: walkDurationSeconds)
    }
    private var arcProgress: Double {
        AppTheme.arcProgress(for: manager.state, intervalSeconds: intervalSeconds, walkDurationSeconds: walkDurationSeconds)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Spacer()
                greetingSection
                Spacer()
                circleSection
                Spacer()
                goalSection
                Spacer(minLength: 16)
                snoozeSection
                Spacer(minLength: 24)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text(AppConstants.appName)
                        .font(.headline)
                }
            }
        }
        .onAppear {
            manager.modelContext = modelContext
            manager.start()
        }
        .onDisappear {
            manager.stop()
        }
        .onChange(of: manager.state.isOverdue) { _, overdue in
            withAnimation(overdue
                ? .easeInOut(duration: 0.75).repeatForever(autoreverses: true)
                : .default
            ) {
                isPulsing = overdue
            }
        }
    }

    // MARK: — Greeting

    private var greetingSection: some View {
        VStack(spacing: 4) {
            Text(greetingText)
                .font(.title3.weight(.semibold))
            Text(motivationalText)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal)
    }

    private var greetingText: String {
        let hour = Calendar.current.component(.hour, from: .now)
        switch hour {
        case 5..<12: return "Good morning!"
        case 12..<17: return "Good afternoon!"
        default: return "Good evening!"
        }
    }

    private var motivationalText: String {
        switch manager.state {
        case .dormant:     return "Active hours are over — great work today."
        case .countdown:   return "Stay focused. A walk is coming up."
        case .snoozed:     return "Snoozed. Your walk is on its way."
        case .overdue:     return "Time to move! Your body is waiting."
        case .walking:     return "Keep it up — every step counts."
        }
    }

    // MARK: — Circle

    private var circleSection: some View {
        ZStack {
            // Track ring
            Circle()
                .stroke(Color.secondary.opacity(0.12), lineWidth: 20)

            // Progress arc
            Circle()
                .trim(from: 0, to: arcProgress)
                .stroke(arcColor, style: StrokeStyle(lineWidth: 20, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .opacity(isPulsing ? 0.35 : 1.0)
                .animation(.easeInOut(duration: 1), value: arcProgress)

            // Outer glow ring in overdue state
            if manager.state.isOverdue {
                Circle()
                    .stroke(arcColor.opacity(isPulsing ? 0.25 : 0.0), lineWidth: 36)
                    .blur(radius: 8)
            }

            // Center content
            VStack(spacing: 6) {
                Text(AppTheme.label(for: manager.state))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .textCase(.uppercase)
                    .tracking(1.5)

                Text(timeDisplay)
                    .font(.system(size: 54, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(arcColor)
                    .contentTransition(.numericText())

                Text(AppTheme.tapHint(for: manager.state))
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
        }
        .frame(width: 270, height: 270)
        .contentShape(Circle())
        .onTapGesture {
            HapticService.shared.impact(.light)
            manager.primaryTapped()
        }
    }

    private var timeDisplay: String {
        let seconds = manager.state.timeValue
        let m = seconds / 60
        let s = seconds % 60
        return String(format: "%d:%02d", m, s)
    }

    // MARK: — Daily goal

    private var goalSection: some View {
        HStack(spacing: 24) {
            goalStat(
                value: "\(manager.todayCompleted)",
                label: "completed",
                color: arcColor
            )
            Divider().frame(height: 36)
            goalStat(
                value: "\(manager.todayGoal)",
                label: "daily goal",
                color: .secondary
            )
            Divider().frame(height: 36)
            goalStat(
                value: progressLabel,
                label: "today",
                color: progressColor
            )
        }
        .padding(.horizontal, 32)
        .padding(.vertical, 16)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal)
    }

    private var progressLabel: String {
        let pct = manager.todayGoal > 0
            ? Int((Double(manager.todayCompleted) / Double(manager.todayGoal)) * 100)
            : 0
        return "\(pct)%"
    }

    private var progressColor: Color {
        let ratio = manager.todayGoal > 0
            ? Double(manager.todayCompleted) / Double(manager.todayGoal)
            : 0
        if ratio >= 1.0 { return .green }
        if ratio >= 0.5 { return .orange }
        return .secondary
    }

    private func goalStat(value: String, label: String, color: Color) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.system(.title2, design: .rounded, weight: .bold))
                .foregroundStyle(color)
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: — Snooze

    @ViewBuilder
    private var snoozeSection: some View {
        if manager.state.isOverdue {
            Button {
                HapticService.shared.impact(.soft)
                manager.snooze()
            } label: {
                Label("Snooze \(manager.snoozeDurationMinutes) min", systemImage: "moon.zzz.fill")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 10)
                    .background(Color.secondary.opacity(0.12), in: Capsule())
            }
            .transition(.scale.combined(with: .opacity))
        }
    }
}
