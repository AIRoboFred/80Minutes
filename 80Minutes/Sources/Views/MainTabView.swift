import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var manager: WalkSessionManager

    var body: some View {
        TabView {
            HomeView()
                .tabItem { Label("Today", systemImage: "figure.walk") }

            HistoryView()
                .tabItem { Label("Stats", systemImage: "chart.bar.fill") }

            SettingsView()
                .tabItem { Label("Settings", systemImage: "gearshape.fill") }
        }
    }
}
