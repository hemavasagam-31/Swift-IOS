import UIKit

@MainActor enum Feedback {
    static func success() { UINotificationFeedbackGenerator().notificationOccurred(.success) }
}
