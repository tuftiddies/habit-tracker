import SwiftUI

struct SignUpView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var name = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var errorMessage: String?
    @State private var isLoading = false

    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                VStack(spacing: 8) {
                    Text("Create account").font(.largeTitle.bold())
                    Text("Start building better habits today")
                        .font(.subheadline).foregroundColor(.secondary)
                }
                .padding(.top, 40)

                VStack(spacing: 16) {
                    TextField("Your name", text: $name)
                        .textContentType(.name).textFieldStyle(.roundedBorder)
                    TextField("Email", text: $email)
                        .textContentType(.emailAddress).keyboardType(.emailAddress)
                        .autocapitalization(.none).textFieldStyle(.roundedBorder)
                    SecureField("Password (min. 6 characters)", text: $password)
                        .textContentType(.newPassword).textFieldStyle(.roundedBorder)
                    SecureField("Confirm password", text: $confirmPassword)
                        .textContentType(.newPassword).textFieldStyle(.roundedBorder)

                    if let error = errorMessage {
                        Text(error).font(.caption).foregroundColor(.red)
                    }

                    Button { signUp() } label: {
                        Group {
                            if isLoading { ProgressView().tint(.white) }
                            else { Text("Create Account").font(.headline) }
                        }
                        .frame(maxWidth: .infinity).padding()
                        .background(Color.accentColor).foregroundColor(.white).cornerRadius(14)
                    }
                    .disabled(isLoading)
                }

                Spacer()

                HStack {
                    Text("Already have an account?").foregroundColor(.secondary)
                    NavigationLink("Sign In", destination: SignInView()).foregroundColor(.accentColor)
                }
                .font(.subheadline).padding(.bottom, 40)
            }
            .padding(.horizontal, 24)
        }
        .navigationTitle("").navigationBarTitleDisplayMode(.inline)
    }

    private func signUp() {
        guard password == confirmPassword else { errorMessage = "Passwords do not match."; return }
        errorMessage = nil; isLoading = true
        do { try authViewModel.signUp(name: name, email: email, password: password) }
        catch { errorMessage = error.localizedDescription }
        isLoading = false
    }
}
