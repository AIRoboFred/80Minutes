import SwiftUI

struct SettingsView: View {
    @AppStorage("reminderIntervalMinutes") private var reminderInterval = AppConstants.defaultReminderIntervalMinutes
    @AppStorage("walkDurationMinutes") private var walkDuration = AppConstants.defaultWalkDurationMinutes
    @AppStorage("activeHoursStart") private var activeHoursStart = AppConstants.defaultActiveHoursStart
    @AppStorage("activeHoursEnd") private var activeHoursEnd = AppConstants.defaultActiveHoursEnd
    @AppStorage("hapticsEnabled") private var hapticsEnabled = true
    @AppStorage("weekendsEnabled") private var weekendsEnabled = true
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = true

    @StateObject private var notifications = NotificationService.shared
    @StateObject private var healthKit = HealthKitService.shared

    var body: some View {
        NavigationStack {
            Form {
                reminderSection
                scheduleSection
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

    // MARK: — Sections

    private var reminderSection: some View {
        Section("Walk Reminders") {
            Picker("Remind me every", selection: $reminderInterval) {
                Text("15 minutes").tag(15)
                Text("30 minutes").tag(30)
                Text("45 minutes").tag(45)
                Text("60 minutes").tag(60)
            }
            .onChange(of: reminderInterval) { reschedule() }

            Picker("Walk duration", selection: $walkDuration) {
                Text("3 minutes").tag(3)
                Text("5 minutes").tag(5)
                Text("10 minutes").tag(10)
            }

            Toggle("Haptic feedback", isOn: $hapticsEnabled)
        }
    }

    private var scheduleSection: some View {
        Section("Active Hours") {
            Picker("Start", selection: $activeHoursStart) {
                ForEach(0..<24) { h in
                    Text(hourLabel(h)).tag(h)
                }
            }
            Picker("End", selection: $activeHoursEnd) {
                ForEach(1..<25) { h in
                    Text(hourLabel(h % 24)).tag(h % 24)
                }
            }
            Toggle("Include weekends", isOn: $weekendsEnabled)
        }
    }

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
                if healthKit.isAuthorized {
                    Label("Granted", systemImage: "checkmark.circle.fill").foregroundStyle(.green)
                } else {
                    Button("Request") {
                        Task { await healthKit.requestAuthorization() }
                    }
                }
            }
        }
    }

    private var aboutSection: some View {
        Section("About") {
            LabeledContent("App", value: AppConstants.appName)
            LabeledContent("Version", value: Bundle.main.shortVersion)
        }
    }

    private var dangerSection: some View {
        Section {
            Button("Reset Onboarding", role: .destructive) {
                hasCompletedOnboarding = false
            }
        }
    }

    // MARK: — Helpers

    private func reschedule() {
        NotificationService.shared.scheduleNextReminder(
            intervalMinutes: reminderInterval,
            activeStart: activeHoursStart,
            activeEnd: activeHoursEnd
        )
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

import UIKit

extension Bundle {
    var shortVersion: String {
        infoDictionary?["CFBundleShortVersionString"] as? String ?? "—"
    }
}
