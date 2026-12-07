import SwiftUI
import UIKit
import SwiftData
import FirebaseAuth

struct MoreView: View {

    @EnvironmentObject var auth: AuthenticationViewModel
    @EnvironmentObject var router: AppRouter

    @StateObject private var profileVM = ProfileViewModel()

    @AppStorage("biometricsEnabled")
    private var biometricsEnabled = true

    @Query private var items: [GearItem]

    @State private var confirmLogout = false

    private var userItems: [GearItem] {

        guard let uid = Auth.auth().currentUser?.uid else {
            return []
        }

        return items.filter {
            $0.ownerUID == uid
        }
    }

    var body: some View {

        List {

            Section {

                NavigationLink {

                    ProfileView()

                } label: {

                    HStack(spacing: 14) {

                        if let photoData = profileVM.photoData,
                           let image = UIImage(data: photoData) {

                            Image(uiImage: image)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 52, height: 52)
                                .clipShape(Circle())

                        } else {

                            Image(systemName: "person.crop.circle.fill")
                                .font(.system(size: 52))
                                .foregroundStyle(.purple)
                        }

                        VStack(alignment: .leading) {

                            Text(profileVM.name)
                                .font(.headline)

                            Text(Auth.auth().currentUser?.email ?? "")
                                .font(.caption)
                                .foregroundStyle(.secondary)

                            Text("View & Edit Profile")
                                .font(.caption)
                                .foregroundStyle(.purple)
                        }
                    }
                    .padding(.vertical, 8)
                }
            }

            Section("Account & Security") {

                Toggle(isOn: $biometricsEnabled) {

                    Label(
                        "Biometric Login",
                        systemImage: "faceid"
                    )
                }

                NavigationLink {

                    ProfileView()

                } label: {

                    Label("Profile", systemImage: "person")
                }
            }

            Section("Inventory") {

                NavigationLink {

                    FavoritesView()

                } label: {

                    Label(
                        "Favourite Gear",
                        systemImage: "heart"
                    )
                }

                NavigationLink {

                    ScrollView {

                        AnalyticsView(items: userItems)
                            .padding()
                    }
                    .navigationTitle("Inventory Analytics")

                } label: {

                    Label(
                        "Inventory Analytics",
                        systemImage: "chart.pie"
                    )
                }

                NavigationLink {

                    ReminderListView()

                } label: {

                    Label(
                        "Maintenance Reminders",
                        systemImage: "calendar"
                    )
                }

                NavigationLink {

                    ExportView()

                } label: {

                    Label(
                        "Export Inventory",
                        systemImage: "square.and.arrow.up"
                    )
                }
            }

            Section("Preferences") {

                NavigationLink {

                    AppearanceView()

                } label: {

                    Label("Appearance", systemImage: "moon")
                }

                NavigationLink {

                    NotificationSettingsView()

                } label: {

                    Label("Notifications", systemImage: "bell")
                }
            }

            Section("About") {

                NavigationLink {

                    HelpView()

                } label: {

                    Label(
                        "Help & About",
                        systemImage: "questionmark.circle"
                    )
                }

                LabeledContent("Version", value: "4.0")

                Label(
                    "Photography Gear Inventory",
                    systemImage: "camera"
                )
            }

            Section {

                Button(role: .destructive) {

                    confirmLogout = true

                } label: {

                    Label(
                        "Logout",
                        systemImage: "rectangle.portrait.and.arrow.right"
                    )
                }
            }
        }
        .navigationTitle("More")
        .onAppear {

            Task {
                await profileVM.loadProfile()
            }
        }
        .refreshable {

            await profileVM.loadProfile()
        }
        .confirmationDialog(
            "Logout?",
            isPresented: $confirmLogout,
            titleVisibility: .visible
        ) {

            Button("Logout", role: .destructive) {

                auth.logout()

                if Auth.auth().currentUser == nil {

                    router.navigate(to: .login)
                }
            }

            Button("Cancel", role: .cancel) {}
        }
    }
}
