import SwiftUI

struct LoginView: View {

    @EnvironmentObject var router: AppRouter
    @EnvironmentObject var auth: AuthenticationViewModel

    @State private var email = ""
    @State private var password = ""
    @State private var isRegistering = false

    var body: some View {

        ScrollView {
            VStack(spacing: 22) {

                Image(systemName: "camera")
                    .font(.system(size: 60))
                    .foregroundStyle(.purple)

                Text(isRegistering ? "Create Account" : "Login")
                    .font(.largeTitle.bold())

                Text(isRegistering
                     ? "Create your Photography Gear account"
                     : "Sign in to continue")
                    .foregroundStyle(.secondary)

                TextField("Email", text: $email)
                    .keyboardType(.emailAddress)
                    .textContentType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .textFieldStyle(.roundedBorder)

                SecureField("Password", text: $password)
                    .textFieldStyle(.roundedBorder)

                if !auth.error.isEmpty {
                    Text(auth.error)
                        .foregroundStyle(.red)
                        .font(.footnote)
                }

                Button {
                    Task {

                        let success: Bool

                        if isRegistering {
                            success = await auth.register(
                                email: email,
                                password: password
                            )
                        } else {
                            success = await auth.login(
                                email: email,
                                password: password
                            )
                        }

                        if success {
                            router.navigate(to: .dashboard)
                        }
                    }

                } label: {

                    if auth.busy {
                        ProgressView()
                            .tint(.white)
                            .frame(maxWidth: .infinity)
                    } else {
                        Text(isRegistering
                             ? "Create Account"
                             : "Login")
                            .frame(maxWidth: .infinity)
                    }
                }
                .buttonStyle(.borderedProminent)
                .tint(.purple)
                .disabled(auth.busy)

                Button(isRegistering
                       ? "Already have an account? Login"
                       : "New user? Create Account") {

                    isRegistering.toggle()
                    auth.error = ""
                }
                .foregroundStyle(.purple)
                .disabled(auth.busy)

                if auth.canUseBiometrics && !isRegistering {

                    Button("Use Biometrics") {
                        router.navigate(to: .faceID)
                    }
                    .disabled(auth.busy)
                }
            }
            .padding(28)
            .padding(.top, 60)
        }
    }
}