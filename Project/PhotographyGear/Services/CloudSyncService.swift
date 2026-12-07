import Foundation
import SwiftData
import FirebaseAuth

@MainActor
final class CloudSyncService {

    private static var syncing = false

    private let firestore = FirestoreService()

    func syncGears(context: ModelContext) async throws {

        guard !Self.syncing else { return }

        guard let uid = Auth.auth().currentUser?.uid else {
            throw RepositoryError.notAuthenticated
        }

        Self.syncing = true

        defer {
            Self.syncing = false
        }

        let cloudGears = try await firestore.fetchGears(
            serverOnly: true
        )

        guard Auth.auth().currentUser?.uid == uid else {
            throw RepositoryError.notAuthenticated
        }

        try Task.checkCancellation()

        let descriptor = FetchDescriptor<GearItem>()

        let localItems = try context.fetch(descriptor)

        let userItems = localItems.filter {
            $0.ownerUID == uid
        }

        let cloudIDs = Set(
            cloudGears.map { $0.id }
        )

        var existingItems: [String: GearItem] = [:]

        var cancelledReminderIDs: [String] = []

        for item in userItems {
            existingItems[item.cloudID] = item
        }

        do {

            for cloudGear in cloudGears {

                if let existing = existingItems[cloudGear.id] {

                    applyCloudData(cloudGear, to: existing)

                } else {

                    let newItem = GearItem(
                        name: cloudGear.gearName,

                        category: GearCategory(
                            rawValue: cloudGear.category
                        ) ?? .camera,

                        location: cloudGear.location,

                        purchaseDate: cloudGear.purchaseDate ?? Date(),

                        status: GearStatus(
                            rawValue: cloudGear.status
                        ) ?? .ready,

                        notes: cloudGear.notes ?? ""
                    )

                    newItem.cloudID = cloudGear.id

                    newItem.ownerUID = uid

                    applyCloudData(cloudGear, to: newItem)

                    context.insert(newItem)

                    existingItems[cloudGear.id] = newItem
                }
            }

            for item in userItems {

                if !cloudIDs.contains(item.cloudID) {

                    cancelledReminderIDs.append(
                        item.reminderID
                    )

                    context.delete(item)
                }
            }

            try context.save()

            for id in cancelledReminderIDs {

                ReminderService.cancel(id)
            }

        } catch {

            context.rollback()

            throw error
        }
    }

    private func applyCloudData(
        _ cloud: CloudGearItem,
        to item: GearItem
    ) {

        item.name = cloud.gearName
        item.categoryRaw = cloud.category
        item.location = cloud.location
        item.statusRaw = cloud.status

        item.brand = cloud.brand ?? ""
        item.modelName = cloud.modelName ?? ""
        item.serialNumber = cloud.serialNumber ?? ""

        item.notes = cloud.notes ?? ""
        item.favorite = cloud.favorite ?? false

        item.reminderDate = cloud.reminderDate

        item.maintenanceLog = cloud.maintenanceLog ?? ""

        if let purchaseDate = cloud.purchaseDate {

            item.purchaseDate = purchaseDate
        }

        if let createdAt = cloud.createdAt {

            item.createdAt = createdAt
        }

        if let reminderID = cloud.reminderID {

            item.reminderID = reminderID
        }
    }
}