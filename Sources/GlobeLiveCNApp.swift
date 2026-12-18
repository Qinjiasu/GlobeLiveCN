import SwiftUI

@main
struct GlobeLiveCNApp: App {
    @StateObject private var player = RadioPlayer.shared
    @StateObject private var favorites = FavoritesStore()
    @StateObject private var storeManager = StoreManager.shared
    @StateObject private var appearance = AppearanceStore.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(player)
                .environmentObject(favorites)
                .environmentObject(storeManager)
                .environmentObject(appearance)
                .tint(Theme.accent)
                .preferredColorScheme(appearance.colorScheme)
        }
    }
}
