import SwiftUI

@main
struct MiroSpelApp: App {
    @StateObject private var progress = PlayerProgress()

    var body: some Scene {
        WindowGroup {
            HomeView()
                .environmentObject(progress)
        }
    }
}
