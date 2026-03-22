import SwiftUI

struct SignInView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var email = ""
    @State private var password = ""
    @State private var errorMessage: String?
    @State private var isLoading = false

    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                VStack(spacing: 8) {
                    Text("Welcome back").font(.largeTitle.bold())
                    Text("Sign in to continue your streak")
                        .font(.subheadline).foregroundColor(.secondary)
                }
                .padding(.top, 40)

                VStack(spacing: 16) {
                    TextField("Email", text: $email)
                        .textContentType(.emailAddress).keyboardType(.emailAddress)
                        .autocapitalization(.none).textFieldStyle(.roundedBorder)

                    SecureField("Password", text: $password)
                        .textContentType(.password).textFieldStyle(.roundedBorder)

                    if let error = errorMessage {
                        Text(error).font(.caption).foregroundColor(.red)
                    }

                    Button { signIn() } label: {
                        Group {
                            if isLoading { ProgressView().tint(.white) }
                            else { Text("Sign In").font(.headline) }
                        }
                        .frame(maxWidth: .infinity).padding()
                        .background(Color.accentColor).foregroundColor(.white).cornerRadius(14)
                    }
                    .disabled(isLoading)
                }

                Button("Forgot password?") { }
                    .font(.subheadline).foregroundColor(.accentColor)

                Spacer()

                HStack {
                    Text("Don't have an account?").foregroundColor(.secondary)
                    NavigationLink("Sign Up", destination: SignUpView()).foregroundColor(.accentColor)
                }
                .font(.subheadline).padding(.bottom, 40)
            }
            .padding(.horizontal, 24)
        }
        .navigationTitle("").navigationBarTitleDisplayMode(.inline)
    }

    private func signIn() {
        errorMessage = nil; isLoading = true
        do { try authViewModel.signIn(email: email, password: password) }
        catch { errorMessage = error.localizedDescription }
        isLoading = false
    }
}
