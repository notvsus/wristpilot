import SwiftUI

@main
struct OpenCodeWatchWatchApp: App {
    @StateObject private var store = WatchStore()
    @StateObject private var link = WatchLink()

    var body: some Scene {
        WindowGroup {
            WatchRootView()
                .environmentObject(store)
                .environmentObject(link)
                .task {
                    link.onConfig = { config in
                        store.setConfig(config)
                    }
                    link.activate()
                }
        }
    }
}
