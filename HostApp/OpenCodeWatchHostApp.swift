import SwiftUI

@main
struct OpenCodeWatchHostApp: App {
    @StateObject private var model = HostModel()

    var body: some Scene {
        WindowGroup {
            SetupView()
                .environmentObject(model)
        }
    }
}
