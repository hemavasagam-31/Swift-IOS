import Foundation
import SwiftData
import FirebaseAuth

@MainActor
struct GearRepository {

    let context: ModelContext

    private let firestore = FirestoreService()

    private func currentUID() throws -> String {

        guard let uid = Auth.auth().currentUser?.uid else {
            throw RepositoryError.notAuthenticated
        }

        return uid
    }

    private func validateOwner(_ item: GearItem) throws {

        let uid = try currentUID()

        guard item.ownerUID == uid else {
            throw RepositoryError.invalidOwner
        }
    }

    func add(_ item: GearItem) throws {

        context.insert(item)
        try save()
    }

    func delete(_ item: GearItem) throws {

        context.delete(item)
        try save()
    }

    func save() throws {

        do {
            try context.save()
        } catch {
            context.rollback()
            throw error
        }
    }

    func addToCloud(_ item: GearItem) async throws {

        let uid = try currentUID()

        guard item.ownerUID.isEmpty ||
              item.ownerUID == uid else {
            throw RepositoryError.invalidOwner
        }

        item.ownerUID = uid

        let cloudGear = CloudGearItem(
            gear: item,
            id: item.cloudID
        )

        try await firestore.addGear(cloudGear)

        try add(item)
    }

    func fetchFromCloud() async throws -> [CloudGearItem] {

        _ = try currentUID()

        return try await firestore.fetchGears()
    }

    func updateInCloud(_ item: GearItem) async throws {

        try validateOwner(item)

        let cloudGear = CloudGearItem(
            gear: item,
            id: item.cloudID
        )

        try await firestore.updateGear(cloudGear)

        try save()
    }

    func deleteFromCloud(_ item: GearItem) async throws {

        try validateOwner(item)

        try await firestore.deleteGear(
            id: item.cloudID
        )

        try delete(item)
    }
}

enum RepositoryError: LocalizedError {

    case notAuthenticated
    case invalidOwner

    var errorDescription: String? {

        switch self {

        case .notAuthenticated:
            return "Please log in to continue."

        case .invalidOwner:
            return "This equipment belongs to another account."
        }
    }
}