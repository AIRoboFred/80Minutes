import SwiftUI
import UIKit

struct SettingsView: View {
    @EnvironmentObject var manager: WalkSessionManager

    @AppStorage("reminderIntervalMinutes") private var reminderInterval = AppConstants.defaultReminderIntervalMinutes
    @AppStorage("walkDurationMinutes") private var walkDuration = AppConstants.defaultWalkDurationMinutes
    @AppStorage("activeHoursStart") private var activeHoursStart = AppConstants.defaultActiveHoursStart
    @AppStorage("activeHoursEnd") private var activeHoursEnd = AppConstants.defaultActiveHoursEnd
    @AppStorage("snoozeDurationMinutes") private var snoozeDuration = AppConstants.defaultSnoozeDurationMinutes
    @AppStorage("audioEnabled") private var audioEnabled = true
    @AppStorage("hapticsEnabled") private var hapticsEnabled = true
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = true

    @StateObject private var notifications = NotificationService.shared

    var body: some View {
        NavigationStack {
            Form {
                walkSection
                scheduleSection
                alertSection
                permissionsSection
                aboutSection
                dangerSection
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
            .onAppear {
                Task { await notifications.refreshStatus() }
            }
        }
    }

    // MARK: — Walk settings

    private var walkSection: some View {
        Section("Walk") {
            Picker("Remind me every", selection: $reminderInterval) {
                Text("15 min").tag(15)
                Text("20 min").tag(20)
                Text("30 min").tag(30)
                Text("45 min").tag(45)
                Text("60 min").tag(60)
            }
            .onChange(of: reminderInterval) { sync() }

            Picker("Walk duration", selection: $walkDuration) {
                Text("3 min").tag(3)
                Text("5 min").tag(5)
                Text("10 min").tag(10)
            }
            .onChange(of: walkDuration) { sync() }

            Picker("Snooze duration", selection: $snoozeDuration) {
                Text("5 min").tag(5)
                Text("10 min").tag(10)
                Text("15 min").tag(15)
                Text("20 min").tag(20)
            }
            .onChange(of: snoozeDuration) { sync() }

            LabeledContent("Daily goal") {
                Text("\(computedDailyGoal) sessions")
                    .foregroundStyle(.secondary)
            }
        }
    }

    // MARK: — Schedule

    private var scheduleSection: some View {
        Section("Active Hours") {
            Picker("Start", selection: $activeHoursStart) {
                ForEach(0..<24, id: \.self) { h in
                    Text(hourLabel(h)).tag(h)
                }
            }
            .onChange(of: activeHoursStart) { sync() }

            Picker("End", selection: $activeHoursEnd) {
                ForEach(1..<25, id: \.self) { h in
                    Text(hourLabel(h % 24)).tag(h % 24)
                }
            }
            .onChange(of: activeHoursEnd) { sync() }
        }
    }

    // MARK: — Alerts

    private var alertSection: some View {
        Section("Alerts") {
            Toggle("Audio alerts", isOn: $audioEnabled)
                .onChange(of: audioEnabled) { sync() }
            Toggle("Haptic feedback", isOn: $hapticsEnabled)
                .onChange(of: hapticsEnabled) { sync() }
        }
    }

    // MARK: — Permissions

    private var permissionsSection: some View {
        Section("Permissions") {
            HStack {
                Text("Notifications")
                Spacer()
                switch notifications.authorizationStatus {
                case .authorized:
                    Label("Granted", systemImage: "checkmark.circle.fill").foregroundStyle(.green)
                case .denied:
                    Button("Open Settings") { openSettings() }
                default:
                    Button("Request") {
                        Task { await notifications.requestAuthorization() }
                    }
                }
            }

            HStack {
                Text("HealthKit")
                Spacer()
                if HealthKitService.shared.isAuthorized {
                    Label("Granted", systemImage: "checkmark.circle.fill").foregroundStyle(.green)
                } else {
                    Button("Request") {
                        Task { await HealthKitService.shared.requestAuthorization() }
                    }
                }
            }
        }
    }

    // MARK: — About

    private var aboutSection: some View {
        Section("About") {
            LabeledContent("App", value: AppConstants.appName)
            LabeledContent("Version", value: Bundle.main.shortVersion)
        }
    }

    // MARK: — Danger zone

    private var dangerSection: some View {
        Section {
            Button("Reset Onboarding", role: .destructive) {
                hasCompletedOnboarding = false
            }
        }
    }

    // MARK: — Helpers

    private var computedDailyGoal: Int {
        let hours = max(0, activeHoursEnd - activeHoursStart)
        return max(1, (hours * 60) / max(1, reminderInterval))
    }

    private func sync() {
        manager.intervalMinutes = reminderInterval
        manager.walkDurationMinutes = walkDuration
        manager.activeHoursStart = activeHoursStart
        manager.activeHoursEnd = activeHoursEnd
        manager.snoozeDurationMinutes = snoozeDuration
        manager.audioEnabled = audioEnabled
        manager.hapticsEnabled = hapticsEnabled
        manager.settingsDidChange()
    }

    private func hourLabel(_ h: Int) -> String {
        let date = Calendar.current.date(bySettingHour: h, minute: 0, second: 0, of: .now)!
        return date.formatted(date: .omitted, time: .shortened)
    }

    private func openSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }
}

extension Bundle {
    var shortVersion: String {
        infoDictionary?["CFBundleShortVersionString"] as? String ?? "—"
    }
}
