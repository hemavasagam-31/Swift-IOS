import Foundation
import Combine
import SwiftData

@MainActor
final class GearFormViewModel: ObservableObject {

    @Published var brand = ""
    @Published var modelName = ""
    @Published var serialNumber = ""
    @Published var imageData: Data?
    @Published var name = ""
    @Published var category: GearCategory = .camera
    @Published var location = ""
    @Published var purchaseDate = Date()
    @Published var status: GearStatus = .ready
    @Published var notes = ""
    @Published var error = ""
    @Published var busy = false

    private let item: GearItem?
    private var pendingItem: GearItem?

    init(item: GearItem? = nil) {

        self.item = item

        if let item {
            name = item.name
            category = item.category
            location = item.location
            purchaseDate = item.purchaseDate
            status = item.status
            notes = item.notes
            brand = item.brand
            modelName = item.modelName
            serialNumber = item.serialNumber
            imageData = item.imageData
        }
    }

    private func applyExtras(_ item: GearItem) {

        item.brand = brand
        item.modelName = modelName
        item.serialNumber = serialNumber
        item.imageData = imageData
    }

    func save(context: ModelContext) async -> Bool {

        guard !busy else {
            return false
        }

        error = ""

        let n = name.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        let l = location.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !n.isEmpty,
              !l.isEmpty,
              purchaseDate <= Date() else {

            error = "Enter a name, location and valid purchase date."

            return false
        }

        busy = true

        defer {
            busy = false
        }

        let repository = GearRepository(context: context)

        do {

            if let item {

                item.name = n
                item.categoryRaw = category.rawValue
                item.location = l
                item.purchaseDate = purchaseDate
                item.statusRaw = status.rawValue
                item.notes = notes

                applyExtras(item)

                try await repository.updateInCloud(item)

            } else {

                let newItem = pendingItem ?? GearItem(
                    name: n,
                    category: category,
                    location: l,
                    purchaseDate: purchaseDate,
                    status: status,
                    notes: notes
                )

                pendingItem = newItem

                newItem.name = n
                newItem.categoryRaw = category.rawValue
                newItem.location = l
                newItem.purchaseDate = purchaseDate
                newItem.statusRaw = status.rawValue
                newItem.notes = notes

                applyExtras(newItem)

                try await repository.addToCloud(newItem)

                pendingItem = nil
            }

            return true

        } catch {

            context.rollback()

            self.error = error.localizedDescription

            return false
        }
    }
}