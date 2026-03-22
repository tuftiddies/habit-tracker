import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var currentPage = 0
    @State private var navigateToSignUp = false
    @State private var navigateToSignIn = false

    private let pages: [(emoji: String, title: String, description: String)] = [
        ("🌱", "Build Better Habits", "Track your daily habits and build streaks that keep you motivated."),
        ("📊", "See Your Progress", "Visualize your consistency with beautiful charts and insights."),
        ("🔔", "Stay on Track", "Set personalized reminders so you never miss a habit."),
    ]

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                TabView(selection: $currentPage) {
                    ForEach(pages.indices, id: \.self) { i in
                        OnboardingPageView(page: pages[i]).tag(i)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .always))
                .indexViewStyle(.page(backgroundDisplayMode: .always))

                VStack(spacing: 12) {
                    Button {
                        authViewModel.completeOnboarding()
                        navigateToSignUp = true
                    } label: {
                        Text("Get Started")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.accentColor)
                            .foregroundColor(.white)
                            .cornerRadius(14)
                    }

                    Button {
                        authViewModel.completeOnboarding()
                        navigateToSignIn = true
                    } label: {
                        Text("I already have an account")
                            .font(.subheadline)
                            .foregroundColor(.accentColor)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
            }
            .navigationDestination(isPresented: $navigateToSignUp) { SignUpView() }
            .navigationDestination(isPresented: $navigateToSignIn) { SignInView() }
        }
    }
}

private struct OnboardingPageView: View {
    let page: (emoji: String, title: String, description: String)

    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            Text(page.emoji).font(.system(size: 80))
            Text(page.title).font(.largeTitle.bold()).multilineTextAlignment(.center)
            Text(page.description)
                .font(.body).foregroundColor(.secondary)
                .multilineTextAlignment(.center).padding(.horizontal, 32)
            Spacer()
            Spacer()
        }
    }
}
