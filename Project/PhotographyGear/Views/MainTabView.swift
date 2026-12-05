import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var router: AppRouter
    @EnvironmentObject var auth: AuthenticationViewModel
    @State private var tab = 0
    @Environment(\.modelContext) private var context
    @State private var seedError = ""
    var body: some View {
        TabView(selection: $tab) {
            NavigationStack { DashboardView(showGear: { tab = 1 }) }.tabItem { Label("Dashboard", systemImage: "house") }.tag(0)
            NavigationStack { GearListView() }.tabItem { Label("Gear", systemImage: "camera") }.tag(1)
            NavigationStack { AddGearView(onSaved: { tab = 1 }) }.tabItem { Label("Add", systemImage: "plus.circle.fill") }.tag(2)
            NavigationStack { SearchFilterView() }.tabItem { Label("Search", systemImage: "magnifyingglass") }.tag(3)
            NavigationStack { MoreView() }.tabItem { Label("More", systemImage: "line.3.horizontal") }.tag(4)
        }
        .task {
            do { try SampleGearService.seedIfNeeded(context: context) }
            catch { seedError = error.localizedDescription }
        }
        .alert("Unable to load sample gear", isPresented: Binding(get: { !seedError.isEmpty }, set: { if !$0 { seedError = "" } })) { Button("OK") { seedError = "" } } message: { Text(seedError) }
    }
}
