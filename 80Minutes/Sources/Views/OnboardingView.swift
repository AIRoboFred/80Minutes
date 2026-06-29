import SwiftUI

struct OnboardingView: View {
    @State private var page = 0
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @StateObject private var notifications = NotificationService.shared
    @StateObject private var healthKit = HealthKitService.shared

    var body: some View {
        TabView(selection: $page) {
            conceptPage.tag(0)
            permissionsPage.tag(1)
            schedulePage.tag(2)
        }
        .tabViewStyle(.page(indexDisplayMode: .always))
        .indexViewStyle(.page(backgroundDisplayMode: .always))
        .onAppear {
            notifications.registerNotificationCategories()
        }
    }

    // MARK: — Page 1: Concept

    private var conceptPage: some View {
        VStack(spacing: 32) {
            Spacer()

            Image(systemName: "figure.walk.circle.fill")
                .font(.system(size: 100))
                .foregroundStyle(.green)

            VStack(spacing: 12) {
                Text(AppConstants.appName)
                    .font(.largeTitle.bold())

                Text(AppConstants.appTagline)
                    .font(.title3)
                    .foregroundStyle(.secondary)

                Text("Walk for just 5 minutes every half hour.\nThat adds up to over an hour a day — and a healthier you.")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }

            Spacer()

            nextButton("Get Started")
        }
        .padding()
    }

    // MARK: — Page 2: Permissions

    private var permissionsPage: some View {
        VStack(spacing: 32) {
            Spacer()

            Image(systemName: "bell.badge.fill")
                .font(.system(size: 80))
                .foregroundStyle(.orange)

            VStack(spacing: 12) {
                Text("Stay on Track")
                    .font(.largeTitle.bold())

                Text("We'll nudge you every 30 minutes so you never forget to move.")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }

            VStack(spacing: 12) {
                Button {
                    Task {
                        await notifications.requestAuthorization()
                        await healthKit.requestAuthorization()
                    }
                } label: {
                    Label("Allow Notifications & Health", systemImage: "checkmark.shield.fill")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.orange)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }

                Text("You can change these later in Settings.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            nextButton("Continue")
        }
        .padding()
    }

    // MARK: — Page 3: Schedule

    @AppStorage("activeHoursStart") private var activeHoursStart = AppConstants.defaultActiveHoursStart
    @AppStorage("activeHoursEnd") private var activeHoursEnd = AppConstants.defaultActiveHoursEnd

    private var schedulePage: some View {
        VStack(spacing: 32) {
            Spacer()

            Image(systemName: "clock.fill")
                .font(.system(size: 80))
                .foregroundStyle(.blue)

            VStack(spacing: 12) {
                Text("Set Your Hours")
                    .font(.largeTitle.bold())

                Text("We'll only remind you during your active hours.")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }

            VStack(spacing: 16) {
                Picker("From", selection: $activeHoursStart) {
                    ForEach(0..<24) { h in
                        Text(hourLabel(h)).tag(h)
                    }
                }
                .pickerStyle(.wheel)

                Picker("To", selection: $activeHoursEnd) {
                    ForEach(1..<25) { h in
                        Text(hourLabel(h % 24)).tag(h % 24)
                    }
                }
                .pickerStyle(.wheel)
            }
            .frame(height: 200)

            Spacer()

            Button("Let's Go!") {
                NotificationService.shared.scheduleNextReminder(
                    intervalMinutes: AppConstants.defaultReminderIntervalMinutes,
                    activeStart: activeHoursStart,
                    activeEnd: activeHoursEnd
                )
                hasCompletedOnboarding = true
            }
            .font(.headline)
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.green)
            .foregroundStyle(.white)
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
        .padding()
    }

    // MARK: — Helpers

    private func nextButton(_ title: String) -> some View {
        Button(title) { page += 1 }
            .font(.headline)
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.accentColor)
            .foregroundStyle(.white)
            .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private func hourLabel(_ h: Int) -> String {
        let date = Calendar.current.date(bySettingHour: h, minute: 0, second: 0, of: .now)!
        return date.formatted(date: .omitted, time: .shortened)
    }
}
