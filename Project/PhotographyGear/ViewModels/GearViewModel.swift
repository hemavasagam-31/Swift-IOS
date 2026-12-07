import Foundation
import Combine
import SwiftData
import FirebaseAuth

@MainActor
final class GearViewModel: ObservableObject {

    @Published var search = ""
    @Published var category: GearCategory? = nil
    @Published var status: GearStatus? = nil
    @Published var error = ""
    @Published var busy = false
    @Published var cloudGears: [CloudGearItem] = []

    func filtered(_ items: [GearItem]) -> [GearItem] {

        let term = search.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard let uid = Auth.auth().currentUser?.uid else {
            return []
        }

        return items.filter { item in

            let matchesOwner = item.ownerUID == uid

            let matchesSearch =
                term.isEmpty ||
                item.name.localizedCaseInsensitiveContains(term) ||
                item.notes.localizedCaseInsensitiveContains(term) ||
                item.brand.localizedCaseInsensitiveContains(term) ||
                item.modelName.localizedCaseInsensitiveContains(term) ||
                item.serialNumber.localizedCaseInsensitiveContains(term)

            let matchesCategory =
                category == nil || item.category == category

            let matchesStatus =
                status == nil || item.status == status

            return matchesOwner &&
                   matchesSearch &&
                   matchesCategory &&
                   matchesStatus
        }
    }

    func fetchGears(context: ModelContext) async {

    guard !busy else { return }

    busy = true
    error = ""

    defer {
        busy = false
    }

    do {

        let syncService = CloudSyncService()

        try await syncService.syncGears(
            context: context
        )

    } catch {

        self.error = error.localizedDescription
    }
}

    func toggleFavorite(
        _ item: GearItem,
        context: ModelContext
    ) async {

        guard !busy else { return }

        busy = true
        error = ""

        defer { busy = false }

        let previousValue = item.favorite

        item.favorite.toggle()

        do {
            let repository = GearRepository(context: context)

            try await repository.updateInCloud(item)

            Feedback.success()

        } catch {
            item.favorite = previousValue
            self.error = error.localizedDescription
        }
    }

    func delete(
        _ item: GearItem,
        context: ModelContext
    ) async -> Bool {

        guard !busy else { return false }

        busy = true
        error = ""

        defer { busy = false }

        do {
            let id = item.reminderID

            let repository = GearRepository(context: context)

            try await repository.deleteFromCloud(item)

            ReminderService.cancel(id)

            Feedback.success()

            return true

        } catch {
            self.error = error.localizedDescription

            return false
        }
    }
}