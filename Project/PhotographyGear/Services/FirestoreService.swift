import Foundation
import FirebaseAuth
import FirebaseFirestore

@MainActor
final class FirestoreService {

    private var db: Firestore {
        Firestore.firestore()
    }

    private func gearCollection() throws -> CollectionReference {

        guard let uid = Auth.auth().currentUser?.uid else {
            throw RepositoryError.notAuthenticated
        }

        return db.collection("users")
            .document(uid)
            .collection("gears")
    }

    func addGear(_ gear: CloudGearItem) async throws {

        let collection = try gearCollection()

        let data = try Firestore.Encoder().encode(gear)

        try await collection
            .document(gear.id)
            .setData(data)
    }

    func fetchGears(
        serverOnly: Bool = false
    ) async throws -> [CloudGearItem] {

        let collection = try gearCollection()

        let snapshot = try await collection.getDocuments(
            source: serverOnly ? .server : .default
        )

        if serverOnly {

            guard !snapshot.metadata.isFromCache,
                  !snapshot.metadata.hasPendingWrites else {

                throw NSError(
                    domain: "FirestoreService",
                    code: 409,
                    userInfo: [
                        NSLocalizedDescriptionKey:
                            "Inventory synchronization is not ready. Please retry."
                    ]
                )
            }
        }

        return try snapshot.documents.map { document in

            var data = document.data()

            data["id"] = document.documentID

            return try Firestore.Decoder().decode(
                CloudGearItem.self,
                from: data
            )
        }
    }

    func updateGear(_ gear: CloudGearItem) async throws {

        let collection = try gearCollection()

        var data = try Firestore.Encoder().encode(gear)

        if let reminderDate = gear.reminderDate {

            data["reminderDate"] = Timestamp(
                date: reminderDate
            )

        } else {

            data["reminderDate"] = FieldValue.delete()
        }

        try await collection
            .document(gear.id)
            .updateData(data)
    }

    func deleteGear(id: String) async throws {

        let collection = try gearCollection()

        try await collection
            .document(id)
            .delete()
    }
}