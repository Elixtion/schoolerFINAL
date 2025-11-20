import SwiftUI

@main
struct SchoolerApp: App {
    @AppStorage("isLoggedIn") var isLoggedIn: Bool = false

    var body: some Scene {
        WindowGroup {
            if isLoggedIn {
                DashboardView()
            } else {
                NavigationStack {
                    ContentView()
                }
            }
        }
    }
}
