//
//  HabitTrackerApp.swift
//  HabitTracker
//
//  Created by Tate Smith on 3/22/26.
//

import SwiftUI

@main
struct HabitTrackerApp: App {
    @StateObject private var authViewModel = AuthViewModel()
    @StateObject private var habitsViewModel = HabitsViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authViewModel)
                .environmentObject(habitsViewModel)
        }
    }
}
