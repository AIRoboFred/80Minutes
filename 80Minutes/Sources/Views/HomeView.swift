import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var vm = HomeViewModel()
    @StateObject private var timer = TimerService.shared
    @State private var showingTimer = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 32) {
                    progressRing
                    statsRow
                    nextWalkCard
                    startWalkButton
                }
                .padding()
            }
            .navigationTitle(AppConstants.appName)
            .navigationBarTitleDisplayMode(.large)
            .onAppear { vm.onAppear(modelContext: modelContext) }
            .onDisappear { vm.onDisappear() }
            .sheet(isPresented: $showingTimer) {
                WalkTimerView()
            }
        }
    }

    // MARK: — Subviews

    private var progressRing: some View {
        ZStack {
            Circle()
                .stroke(Color.secondary.opacity(0.2), lineWidth: 20)

            Circle()
                .trim(from: 0, to: ringProgress)
                .stroke(
                    LinearGradient(
                        colors: [.green, .mint],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    style: StrokeStyle(lineWidth: 20, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 0.5), value: ringProgress)

            VStack(spacing: 4) {
                Text("\(vm.todayRecord?.completedWalks ?? 0)")
                    .font(.system(size: 52, weight: .bold, design: .rounded))
                Text("of \(AppConstants.defaultDailyWalkGoal) walks")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(width: 220, height: 220)
        .padding(.top)
    }

    private var ringProgress: Double {
        let completed = vm.todayRecord?.completedWalks ?? 0
        return min(Double(completed) / Double(AppConstants.defaultDailyWalkGoal), 1.0)
    }

    private var statsRow: some View {
        HStack(spacing: 16) {
            StatCard(
                icon: "flame.fill",
                value: "\(vm.currentStreak)",
                label: "day streak",
                color: .orange
            )
            StatCard(
                icon: "figure.walk",
                value: "\(vm.todayRecord?.totalWalkMinutes ?? 0)",
                label: "min walked",
                color: .green
            )
        }
    }

    private var nextWalkCard: some View {
        VStack(spacing: 8) {
            Text("Next walk in")
                .font(.caption)
                .foregroundStyle(.secondary)
                .textCase(.uppercase)
                .tracking(1)
            Text(vm.nextWalkIn)
                .font(.system(size: 36, weight: .semibold, design: .rounded))
                .monospacedDigit()
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
    }

    private var startWalkButton: some View {
        Button {
            HapticService.shared.impact(.medium)
            showingTimer = true
        } label: {
            Label("Start a Walk Now", systemImage: "figure.walk.circle.fill")
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.green)
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 14))
        }
    }
}

// MARK: — StatCard

private struct StatCard: View {
    let icon: String
    let value: String
    let label: String
    let color: Color

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)
            Text(value)
                .font(.system(size: 28, weight: .bold, design: .rounded))
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
    }
}
