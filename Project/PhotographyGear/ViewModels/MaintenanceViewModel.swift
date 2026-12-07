import Foundation
import Combine
import SwiftData

@MainActor final class MaintenanceViewModel: ObservableObject {
    @Published var date = Date().addingTimeInterval(86400)
    @Published var note = ""
    @Published var message = ""
    @Published var busy = false
    func addRecord(_ item: GearItem, context: ModelContext) {
        let clean = note.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty else { message = "Enter maintenance details."; return }
        item.maintenanceLog = "\(Date().formatted(date: .abbreviated, time: .omitted)): \(clean)\n" + item.maintenanceLog
        do { try GearRepository(context: context).save(); note = ""; Feedback.success() }
        catch { message = error.localizedDescription }
    }
    func schedule(_ item: GearItem, context: ModelContext) async {
        busy = true; defer { busy = false }
        let oldDate = item.reminderDate
        do {
            try await ReminderService.schedule(id: item.reminderID, name: item.name, date: date)
            item.reminderDate = date
            do { try GearRepository(context: context).save() }
            catch {
                ReminderService.cancel(item.reminderID)
                if let oldDate, oldDate > Date() { try? await ReminderService.schedule(id: item.reminderID, name: item.name, date: oldDate) }
                throw error
            }
            message = "Reminder scheduled."; Feedback.success()
        } catch { message = error.localizedDescription }
    }
    func cancel(_ item: GearItem, context: ModelContext) {
        item.reminderDate = nil
        do { try GearRepository(context: context).save(); ReminderService.cancel(item.reminderID); message = "Reminder removed." }
        catch { message = error.localizedDescription }
    }
}
