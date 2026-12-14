import Foundation
import SwiftData

/// Fills an empty library with the example list, so a fresh install
/// shows a real table instead of an empty state.
enum SeedData {
    struct Seed {
        let name: String
        let cadence: Int
        let daysAgo: Int
        let importance: Int
        let tags: [String]
    }

    static let seeds: [Seed] = [
        .init(name: "Haircut", cadence: 21, daysAgo: 29, importance: 2, tags: ["self"]),
        .init(name: "Call family", cadence: 21, daysAgo: 24, importance: 3, tags: ["family"]),
        .init(name: "Dinner w/ Alex", cadence: 14, daysAgo: 12, importance: 2, tags: ["friends"]),
        .init(name: "Coffee w/ Sam", cadence: 14, daysAgo: 9, importance: 2, tags: ["friends"]),
        .init(name: "Update portfolio site", cadence: 7, daysAgo: 1, importance: 2, tags: ["work"]),
        .init(name: "Call Jordan", cadence: 14, daysAgo: 2, importance: 2, tags: ["friends"]),
        .init(name: "Oil change", cadence: 180, daysAgo: 1, importance: 3, tags: ["car"]),
    ]

    static func insertIfNeeded(into context: ModelContext) {
        let existing = (try? context.fetchCount(FetchDescriptor<CadenceItem>())) ?? 0
        guard existing == 0 else { return }

        for seed in seeds {
            let last = Calendar.current.date(byAdding: .day, value: -seed.daysAgo, to: .now) ?? .now
            context.insert(
                CadenceItem(
                    name: seed.name,
                    cadenceDays: seed.cadence,
                    lastDone: last,
                    importance: seed.importance,
                    tags: seed.tags
                )
            )
        }
        try? context.save()
    }
}
