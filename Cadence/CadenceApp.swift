import SwiftUI
import SwiftData

@main
struct CadenceApp: App {
    let container: ModelContainer

    init() {
        do {
            container = try ModelContainer(for: CadenceItem.self, Completion.self)
        } catch {
            fatalError("Could not create the model container: \(error)")
        }
        SeedData.insertIfNeeded(into: container.mainContext)
    }

    var body: some Scene {
        WindowGroup {
            CadenceListView()
        }
        .modelContainer(container)
    }
}
