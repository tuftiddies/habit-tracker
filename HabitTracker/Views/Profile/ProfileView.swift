import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @EnvironmentObject var habitsViewModel: HabitsViewModel
    @State private var showSignOutConfirmation = false

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack(spacing: 16) {
                        Image(systemName: "person.circle.fill")
                            .font(.system(size: 56)).foregroundColor(.accentColor)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(authViewModel.currentUser?.name ?? "").font(.title3.bold())
                            Text(authViewModel.currentUser?.email ?? "")
                                .font(.subheadline).foregroundColor(.secondary)
                        }
                    }
                    .padding(.vertical, 8)
                }

                Section("Stats") {
                    LabeledContent("Total habits", value: "\(habitsViewModel.habits.count)")
                    LabeledContent("Best streak", value: "🔥 \(habitsViewModel.bestStreak) days")
                    if let date = authViewModel.currentUser?.memberSince {
                        LabeledContent("Member since", value: date.formatted(.dateTime.month().year()))
                    }
                }

                Section("Settings") {
                    NavigationLink { NotificationsSettingsView() } label: {
                        Label("Notifications", systemImage: "bell")
                    }
                    NavigationLink { AppearanceSettingsView() } label: {
                        Label("Appearance", systemImage: "paintbrush")
                    }
                    Button { } label: {
                        Label("Export data", systemImage: "square.and.arrow.up")
                    }
                }

                Section {
                    Button(role: .destructive) { showSignOutConfirmation = true } label: {
                        HStack { Spacer(); Text("Sign Out"); Spacer() }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Profile")
            .confirmationDialog("Sign out?", isPresented: $showSignOutConfirmation, titleVisibility: .visible) {
                Button("Sign Out", role: .destructive) { authViewModel.signOut() }
            }
        }
    }
}

struct NotificationsSettingsView: View {
    @EnvironmentObject var habitsViewModel: HabitsViewModel
    var body: some View {
        List {
            ForEach($habitsViewModel.habits) { $habit in
                Toggle(isOn: $habit.reminderEnabled) {
                    HStack { Text(habit.emoji); Text(habit.name) }
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Notifications").navigationBarTitleDisplayMode(.inline)
    }
}

struct AppearanceSettingsView: View {
    @AppStorage("colorSchemePreference") private var colorScheme = "system"
    var body: some View {
        List {
            Picker("Theme", selection: $colorScheme) {
                Text("System").tag("system")
                Text("Light").tag("light")
                Text("Dark").tag("dark")
            }
            .pickerStyle(.inline)
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Appearance").navigationBarTitleDisplayMode(.inline)
    }
}
