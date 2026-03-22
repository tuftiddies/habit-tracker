import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            TodayView()
                .tabItem { Label("Today", systemImage: "checkmark.circle.fill") }.tag(0)
            ProgressView()
                .tabItem { Label("Progress", systemImage: "chart.bar.fill") }.tag(1)
            HabitsListView()
                .tabItem { Label("Habits", systemImage: "list.bullet") }.tag(2)
            ProfileView()
                .tabItem { Label("Profile", systemImage: "person.fill") }.tag(3)
        }
    }
}
