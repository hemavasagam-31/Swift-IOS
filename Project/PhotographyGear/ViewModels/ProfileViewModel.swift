import Foundation
import Combine
import FirebaseAuth
import FirebaseFirestore

@MainActor
final class ProfileViewModel: ObservableObject {

    @Published var photoData: Data?
    @Published var name = "Photographer"
    @Published var phone = ""
    @Published var location = ""
    @Published var bio = "Photography enthusiast"
    @Published var message = ""
    @Published var busy = false

    private var loadedUID: String?

    var email: String {
        Auth.auth().currentUser?.email ?? ""
    }

    private var db: Firestore {
        Firestore.firestore()
    }

    private func photoKey(for uid: String) -> String {
        "profile.photo.\(uid)"
    }

    func loadProfile() async {

        guard !busy else { return }

        guard let user = Auth.auth().currentUser else {
            photoData = nil
            loadedUID = nil
            message = "Please log in."
            return
        }

        let uid = user.uid

        busy = true
        message = ""

        defer {
            busy = false
        }

        loadedUID = nil

        name = "Photographer"
        phone = ""
        location = ""
        bio = "Photography enthusiast"

        photoData = UserDefaults.standard.data(
            forKey: photoKey(for: uid)
        )

        do {

            let document = try await db
                .collection("users")
                .document(uid)
                .getDocument()

            guard Auth.auth().currentUser?.uid == uid else {
                return
            }

            let data = document.data() ?? [:]

            name = data["name"] as? String ?? "Photographer"
            phone = data["phone"] as? String ?? ""
            location = data["location"] as? String ?? ""
            bio = data["bio"] as? String ?? "Photography enthusiast"

            loadedUID = uid

        } catch {

            message = error.localizedDescription
        }
    }

    func save() async {

        guard !busy else { return }

        guard let user = Auth.auth().currentUser else {

            message = "Please log in."
            return
        }

        let uid = user.uid

        guard loadedUID == uid else {

            message = "Load your profile before saving."
            return
        }

        let cleanName = name.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !cleanName.isEmpty else {

            message = "Enter your name."
            return
        }

        busy = true
        message = ""

        defer {
            busy = false
        }

        let savedPhoto = photoData

        let data: [String: Any] = [

            "name": cleanName,
            "email": user.email ?? "",
            "phone": phone,
            "location": location,
            "bio": bio,
            "updatedAt": FieldValue.serverTimestamp()
        ]

        do {

            try await db
                .collection("users")
                .document(uid)
                .setData(data, merge: true)

            guard Auth.auth().currentUser?.uid == uid else {
                return
            }

            name = cleanName

            if let savedPhoto {

                UserDefaults.standard.set(
                    savedPhoto,
                    forKey: photoKey(for: uid)
                )

            } else {

                UserDefaults.standard.removeObject(
                    forKey: photoKey(for: uid)
                )
            }

            Feedback.success()

            message = "Profile saved successfully."

        } catch {

            message = error.localizedDescription
        }
    }
}
