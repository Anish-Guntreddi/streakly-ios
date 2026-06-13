import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            Tab("Today", systemImage: "checklist") {
                TodayView()
            }
            Tab("Review", systemImage: "sparkles.rectangle.stack") {
                DailyReviewView()
            }
            Tab("Stats", systemImage: "chart.bar.xaxis") {
                StatsView()
            }
            Tab("Settings", systemImage: "gearshape.fill") {
                SettingsView()
            }
        }
    }
}

#Preview {
    let container = SharedStore.makeInMemoryContainer()
    SeedData.seed(context: container.mainContext)
    return ContentView()
        .modelContainer(container)
}
