import SwiftUI
import SwiftData

@main
struct EightyMinutesApp: App {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false

    var body: some Scene {
        WindowGroup {
            if hasCompletedOnboarding {
                MainTabView()
            } else {
                OnboardingView()
            }
        }
        .modelContainer(for: [WalkSession.self, DailyRecord.self, AppSettings.self])
    }
}
