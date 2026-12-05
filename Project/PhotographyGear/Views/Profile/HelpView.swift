import SwiftUI

struct HelpView: View {
    var body: some View {
        List {
            Section("About") {
                Label("Photography Gear Inventory", systemImage: "camera.aperture")
                LabeledContent("Version", value: "3.0")
                Text("Wipro iOS Development • Project 37\nSwiftUI, MVVM and local SwiftData storage.")
            }
            Section("Frequently Asked Questions") {
                DisclosureGroup("How do I add equipment?") { Text("Open Add, fill the required fields and select Save Gear.") }
                DisclosureGroup("How do I set a reminder?") { Text("Open Gear Details, select Maintenance History & Reminder, and choose a future date.") }
                DisclosureGroup("How do I export my inventory?") { Text("Open More > Export Inventory, generate PDF or CSV, then use Share.") }
                DisclosureGroup("Where is my information stored?") { Text("Inventory and photos are stored on this device. Login credentials use Keychain. There is no cloud sync.") }
                DisclosureGroup("What if Face ID fails?") { Text("Use manual login with your configured email and password.") }
            }
        }.navigationTitle("Help & About")
    }
}
