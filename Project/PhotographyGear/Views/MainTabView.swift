import SwiftUI
import SwiftData
import FirebaseAuth

struct MainTabView: View {

    @EnvironmentObject var router: AppRouter
    @EnvironmentObject var auth: AuthenticationViewModel

    @Environment(\.modelContext) private var context

    @State private var tab = 0
    @State private var syncError = ""
    @State private var isLoading = true

    var body: some View {

        Group {

            if isLoading {

                VStack(spacing: 16) {

                    ProgressView()
                        .scaleEffect(1.5)
                        .tint(.purple)

                    Text("Synchronizing Inventory...")
                        .font(.headline)

                    Text("Connecting to Firebase")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

            } else {

                TabView(selection: $tab) {

                    NavigationStack {

                        DashboardView(showGear: {
                            tab = 1
                        })
                    }
                    .tabItem {
                        Label("Dashboard", systemImage: "house")
                    }
                    .tag(0)

                    NavigationStack {

                        GearListView()
                    }
                    .tabItem {
                        Label("Gear", systemImage: "camera")
                    }
                    .tag(1)

                    NavigationStack {

                        AddGearView(onSaved: {
                            tab = 1
                        })
                    }
                    .tabItem {
                        Label("Add", systemImage: "plus.circle.fill")
                    }
                    .tag(2)

                    NavigationStack {

                        SearchFilterView()
                    }
                    .tabItem {
                        Label("Search", systemImage: "magnifyingglass")
                    }
                    .tag(3)

                    NavigationStack {

                        MoreView()
                    }
                    .tabItem {
                        Label("More", systemImage: "line.3.horizontal")
                    }
                    .tag(4)
                }
            }
        }
        .task(id: auth.userID) {

            tab = 0

            await synchronizeInventory()
        }
        .alert(
            "Synchronization Failed",
            isPresented: Binding(
                get: {
                    !syncError.isEmpty
                },
                set: {
                    if !$0 {
                        syncError = ""
                    }
                }
            )
        ) {

            Button("Retry") {

                Task {
                    await synchronizeInventory()
                }
            }

            Button("OK", role: .cancel) {
                syncError = ""
            }

        } message: {

            Text(syncError)
        }
    }

    @MainActor
    private func synchronizeInventory() async {

        isLoading = true
        syncError = ""

        defer {
            isLoading = false
        }

        guard Auth.auth().currentUser != nil else {

            router.navigate(to: .login)
            return
        }

        do {

            try await CloudSyncService()
                .syncGears(context: context)

        } catch is CancellationError {

            return

        } catch {

            syncError = error.localizedDescription
        }
    }
}
