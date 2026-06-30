import SwiftUI
import SwiftData

@main
struct EightyMinutesApp: App {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @StateObject private var manager = WalkSessionManager()

    var body: some Scene {
        WindowGroup {
            if hasCompletedOnboarding {
                MainTabView()
                    .environmentObject(manager)
            } else {
                OnboardingView()
                    .environmentObject(manager)
            }
        }
        .modelContainer(for: [WalkSession.self, DailyRecord.self, AppSettings.self])
    }
}
