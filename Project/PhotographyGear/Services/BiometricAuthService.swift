import Foundation
import LocalAuthentication

@MainActor
struct BiometricAuthService {

    func available() -> Bool {

        let context = LAContext()

        return context.canEvaluatePolicy(
            .deviceOwnerAuthenticationWithBiometrics,
            error: nil
        )
    }

    func authenticate() async throws -> Bool {

        let context = LAContext()

        context.localizedCancelTitle = "Cancel"

        context.localizedFallbackTitle = "Login Manually"

        return try await context.evaluatePolicy(
            .deviceOwnerAuthenticationWithBiometrics,
            localizedReason: "Unlock your photography inventory"
        )
    }
}