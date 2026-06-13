import SwiftData
import SwiftUI

struct RootView: View {
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        ContentView()
            .task {
                SeedData.seedIfNeeded(context: modelContext)
                await HabitReminders.requestAuthorizationIfNeeded()
            }
    }
}

#Preview {
    RootView()
        .modelContainer(SharedStore.makeInMemoryContainer())
}
