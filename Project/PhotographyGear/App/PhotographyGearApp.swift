import SwiftUI
import SwiftData

@main
struct PhotographyGearApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self)
    var delegate

    @StateObject private var router = AppRouter()
    @StateObject private var auth = AuthenticationViewModel()
    @AppStorage("appearance") private var appearance = "System"
    var body: some Scene {
        WindowGroup {
            RootView().environmentObject(router).environmentObject(auth).preferredColorScheme(appearance == "Dark" ? .dark : appearance == "Light" ? .light : nil)
        }
        .modelContainer(for: GearItem.self)
    }
}
