import Foundation
import SwiftData

/// SwiftData stack in an App Group container, shared by the app and the widget.
enum SharedStore {
    static let appGroupID = "group.com.anishguntreddi.streakly"

    static var schema: Schema {
        Schema([Habit.self, Completion.self])
    }

    static func makeContainer() -> ModelContainer {
        let schema = schema
        do {
            let config = ModelConfiguration(
                "Streakly",
                schema: schema,
                groupContainer: .identifier(appGroupID)
            )
            return try ModelContainer(for: schema, configurations: [config])
        } catch {
            do {
                let config = ModelConfiguration("Streakly", schema: schema)
                return try ModelContainer(for: schema, configurations: [config])
            } catch {
                let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
                return try! ModelContainer(for: schema, configurations: [config])
            }
        }
    }

    static func makeInMemoryContainer() -> ModelContainer {
        let schema = schema
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        return try! ModelContainer(for: schema, configurations: [config])
    }
}
