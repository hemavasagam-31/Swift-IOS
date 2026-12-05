import SwiftUI
import SwiftData
import UserNotifications
import UIKit

struct NotificationSettingsView: View {
    @AppStorage("notificationsEnabled") private var enabled = true
    @Query private var items: [GearItem]
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @State private var message = ""
    var body: some View {
        Form {
            Toggle("Maintenance Reminders", isOn: $enabled)
            Text("Turning reminders off cancels scheduled reminders. You can schedule them again from Gear Details.").font(.footnote)
            Button("Request Notification Permission") {
                Task {
                    do { let granted = try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]); message = granted ? "Notifications allowed." : "Permission denied. Open Settings." }
                    catch { message = error.localizedDescription }
                }
            }.disabled(!enabled)
            Button("Open iPhone Settings") { if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) } }
        }.navigationTitle("Notifications")
            .onChange(of: enabled) { _, value in
                if !value {
                    for item in items { ReminderService.cancel(item.reminderID); item.reminderDate = nil }
                    do { try GearRepository(context: context).save() } catch { message = error.localizedDescription }
                }
            }
            .alert(message, isPresented: Binding(get: { !message.isEmpty }, set: { if !$0 { message = "" } })) { Button("OK") { message = "" } }
    }
}
