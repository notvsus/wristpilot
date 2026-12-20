import SwiftUI

@main
struct WristPilotHostApp: App {
    @StateObject private var model = HostModel()

    var body: some Scene {
        WindowGroup {
            SetupView()
                .environmentObject(model)
        }
    }
}
