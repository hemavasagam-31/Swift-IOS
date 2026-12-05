import Foundation
import Combine

@MainActor final class ProfileViewModel: ObservableObject {
    @Published var photoData = UserDefaults.standard.data(forKey: "profile.photo")
    @Published var name = UserDefaults.standard.string(forKey: "profile.name") ?? "Photographer"
    @Published var phone = UserDefaults.standard.string(forKey: "profile.phone") ?? ""
    @Published var location = UserDefaults.standard.string(forKey: "profile.location") ?? ""
    @Published var bio = UserDefaults.standard.string(forKey: "profile.bio") ?? "Photography enthusiast"
    @Published var message = ""
    var email: String { KeychainService().accountEmail() ?? "" }
    func save() {
        let cleanName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanName.isEmpty else { message = "Enter your name."; return }
        name = cleanName
        UserDefaults.standard.set(name, forKey: "profile.name")
        UserDefaults.standard.set(phone, forKey: "profile.phone")
        UserDefaults.standard.set(location, forKey: "profile.location")
        UserDefaults.standard.set(bio, forKey: "profile.bio")
        UserDefaults.standard.set(photoData, forKey: "profile.photo")
        Feedback.success()
        message = "Profile saved."
    }
}
