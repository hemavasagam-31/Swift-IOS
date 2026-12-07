import SwiftUI

struct RootView: View {

    @EnvironmentObject var router: AppRouter
    @EnvironmentObject var auth: AuthenticationViewModel

    @State private var sessionRestored = false

    var body: some View {

        Group {

            if !sessionRestored {

                ProgressView("Initializing...")
                    .tint(.purple)

            } else {

                switch router.currentScreen {

                case .splash:

                    SplashView()

                case .faceID:

                    if auth.canUseBiometrics {
                        FaceIDView()
                    } else {
                        LoginView()
                    }

                case .login:

                    LoginView()

                case .dashboard:

                    if auth.authenticated {
                        MainTabView()
                    } else {
                        LoginView()
                    }
                }
            }
        }
        .tint(.purple)
        .animation(
            .easeInOut(duration: 0.22),
            value: router.currentScreen
        )
        .task {

            if !sessionRestored {

                await auth.restoreSession()

                sessionRestored = true
            }
        }
    }
}