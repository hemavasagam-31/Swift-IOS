import SwiftUI
import UIKit
import SwiftData

struct MoreView: View {
    @EnvironmentObject var auth: AuthenticationViewModel
    @EnvironmentObject var router: AppRouter
    @AppStorage("profile.name") private var name = "Photographer"
    @AppStorage("biometricsEnabled") private var biometricsEnabled = true
    @Query private var items: [GearItem]
    @AppStorage("profile.photo") private var photoData: Data?
    @State private var confirmLogout = false
    var body: some View {
        List {
            Section {
                NavigationLink { ProfileView() } label: {
                    HStack(spacing: 14) {
                        if let photoData, let image = UIImage(data: photoData) { Image(uiImage: image).resizable().scaledToFill().frame(width: 52, height: 52).clipShape(Circle()) } else { Image(systemName: "person.crop.circle.fill").font(.system(size: 52)).foregroundStyle(.purple) }
                        VStack(alignment: .leading) {
                            Text(name).font(.headline)
                            Text(KeychainService().accountEmail() ?? "").font(.caption).foregroundStyle(.secondary)
                            Text("View & Edit Profile").font(.caption).foregroundStyle(.purple)
                        }
                    }.padding(.vertical, 8)
                }
            }
            Section("Account & Security") {
                Toggle(isOn: $biometricsEnabled) { Label("Biometric Login", systemImage: "faceid") }
                NavigationLink { ProfileView() } label: { Label("Profile", systemImage: "person") }
            }
            Section("Inventory") {
                NavigationLink { FavoritesView() } label: { Label("Favourite Gear", systemImage: "heart") }
                NavigationLink { AnalyticsView(items: items).padding() } label: { Label("Inventory Analytics", systemImage: "chart.pie") }
                NavigationLink { ReminderListView() } label: { Label("Maintenance Reminders", systemImage: "calendar") }
                NavigationLink { ExportView() } label: { Label("Export Inventory", systemImage: "square.and.arrow.up") }
            }
            Section("Preferences") {
                NavigationLink { AppearanceView() } label: { Label("Appearance", systemImage: "moon") }
                NavigationLink { NotificationSettingsView() } label: { Label("Notifications", systemImage: "bell") }
            }
            Section("About") {
                NavigationLink { HelpView() } label: { Label("Help & About", systemImage: "questionmark.circle") }
                LabeledContent("Version", value: "3.0")
                Label("Photography Gear Inventory", systemImage: "camera")
            }
            Section { Button(role: .destructive) { confirmLogout = true } label: { Label("Logout", systemImage: "rectangle.portrait.and.arrow.right") } }
        }.navigationTitle("More")
        .confirmationDialog("Logout?", isPresented: $confirmLogout, titleVisibility: .visible) {
            Button("Logout", role: .destructive) { auth.logout(); router.navigate(to: .login) }
            Button("Cancel", role: .cancel) {}
        }
    }
}
