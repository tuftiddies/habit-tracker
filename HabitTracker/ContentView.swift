//
//  ContentView.swift
//  HabitTracker
//
//  Created by Tate Smith on 3/22/26.
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var authViewModel: AuthViewModel

    var body: some View {
        Group {
            if authViewModel.isAuthenticated {
                MainTabView()
            } else if authViewModel.hasSeenOnboarding {
                SignInView()
            } else {
                OnboardingView()
            }
        }
        .animation(.easeInOut, value: authViewModel.isAuthenticated)
    }
}
