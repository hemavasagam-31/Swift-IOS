import Foundation
import Combine
import SwiftData

@MainActor final class GearViewModel: ObservableObject {
    @Published var search = ""
    @Published var category: GearCategory? = nil
    @Published var status: GearStatus? = nil
    @Published var error = ""
    func filtered(_ items: [GearItem]) -> [GearItem] {
        let term = search.trimmingCharacters(in: .whitespacesAndNewlines)
        return items.filter { item in
            (term.isEmpty || item.name.localizedCaseInsensitiveContains(term) || item.notes.localizedCaseInsensitiveContains(term) || item.brand.localizedCaseInsensitiveContains(term) || item.modelName.localizedCaseInsensitiveContains(term) || item.serialNumber.localizedCaseInsensitiveContains(term)) && (category == nil || item.category == category) && (status == nil || item.status == status)
        }
    }
    func toggleFavorite(_ item: GearItem, context: ModelContext) {
        item.favorite.toggle()
        do { try GearRepository(context: context).save(); Feedback.success() }
        catch { self.error = error.localizedDescription }
    }
    func delete(_ item: GearItem, context: ModelContext) -> Bool {
        do { let id = item.reminderID; try GearRepository(context: context).delete(item); ReminderService.cancel(id); Feedback.success(); return true }
        catch { self.error = error.localizedDescription; return false }
    }
}
