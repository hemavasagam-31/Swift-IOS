import Foundation
import UserNotifications

@MainActor enum ReminderService {
    static func cancel(_ id: String) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [id])
    }
    static func schedule(id: String, name: String, date: Date) async throws {
        guard date > Date() else { throw ReminderError.invalidDate }
        guard UserDefaults.standard.object(forKey: "notificationsEnabled") as? Bool ?? true else { throw ReminderError.disabled }
        let center = UNUserNotificationCenter.current()
        guard try await center.requestAuthorization(options: [.alert, .sound, .badge]) else { throw ReminderError.denied }
        let content = UNMutableNotificationContent()
        content.title = "Gear Maintenance"
        content.body = "Time to service \(name)."
        content.sound = .default
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: max(1, date.timeIntervalSinceNow), repeats: false)
        try await center.add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
    }
    enum ReminderError: LocalizedError {
        case invalidDate, disabled, denied
        var errorDescription: String? {
            switch self {
            case .invalidDate: return "Choose a future date."
            case .disabled: return "Enable reminders in More > Notifications."
            case .denied: return "Allow notifications in iPhone Settings."
            }
        }
    }
}
