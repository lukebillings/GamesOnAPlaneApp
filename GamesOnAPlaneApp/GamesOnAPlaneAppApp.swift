import SwiftUI

@main
struct GamesOnAPlaneAppApp: App {
    @AppStorage("useSystemAppearance") private var useSystemAppearance = true
    @AppStorage("useDarkMode") private var useDarkMode = false

    var body: some Scene {
        WindowGroup {
            HomeView()
                .preferredColorScheme(useSystemAppearance ? nil : (useDarkMode ? .dark : .light))
        }
    }
}
