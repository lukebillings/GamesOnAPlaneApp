import SwiftUI

@main
struct GamesOnAPlaneAppApp: App {
    /// When true, force dark. When false, follow system (so dark mode works with system setting).
    @AppStorage("useDarkMode") private var useDarkMode = false

    var body: some Scene {
        WindowGroup {
            HomeView()
                .preferredColorScheme(useDarkMode ? .dark : nil)
        }
    }
}
