import SwiftUI

@main
struct GamesOnAPlaneAppApp: App {
    @AppStorage("useDarkMode") private var useDarkMode = false

    var body: some Scene {
        WindowGroup {
            HomeView()
                .preferredColorScheme(useDarkMode ? .dark : .light)
        }
    }
}
