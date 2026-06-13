import SwiftData
import SwiftUI

@main
struct StreaklyApp: App {
    private let container = SharedStore.makeContainer()

    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .modelContainer(container)
    }
}
