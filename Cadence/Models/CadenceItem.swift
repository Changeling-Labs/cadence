import Foundation
import SwiftData

@Model
final class CadenceItem {
    var name: String
    var cadenceDays: Int
    var lastDone: Date
    /// 1 = nice to keep up, 2 = matters, 3 = important. Visual only, never affects sorting.
    var importance: Int
    var tags: [String]
    var isPaused: Bool
    var snoozedUntil: Date?
    var createdAt: Date

    @Relationship(deleteRule: .cascade, inverse: \Completion.item)
    var completions: [Completion] = []

    init(
        name: String,
        cadenceDays: Int,
        lastDone: Date = .now,
        importance: Int = 1,
        tags: [String] = [],
        isPaused: Bool = false,
        snoozedUntil: Date? = nil,
        createdAt: Date = .now
    ) {
        self.name = name
        self.cadenceDays = max(1, cadenceDays)
        self.lastDone = lastDone
        self.importance = min(max(importance, 1), 3)
        self.tags = tags
        self.isPaused = isPaused
        self.snoozedUntil = snoozedUntil
        self.createdAt = createdAt
    }
}

/// The three levels of `CadenceItem.importance`, with the words the UI uses
/// for them. Importance is a visual marker only: it never affects sorting,
/// due dates or completions.
enum ImportanceLevel: Int, CaseIterable, Identifiable {
    case nice = 1
    case matters = 2
    case important = 3

    var id: Int { rawValue }

    /// Short label for the segmented picker.
    var label: String {
        switch self {
        case .nice: "Nice"
        case .matters: "Matters"
        case .important: "Important"
        }
    }

    /// One-line meaning shown under the picker for the selected level.
    var meaning: String {
        switch self {
        case .nice: "good to keep up; no harm if it slips"
        case .matters: "you notice when it slips"
        case .important: "worth protecting time for"
        }
    }
}

extension CadenceItem {
    var importanceLevel: ImportanceLevel {
        ImportanceLevel(rawValue: importance) ?? .nice
    }
}

// MARK: - Scheduling

extension CadenceItem {
    private var calendar: Calendar { .current }

    /// The date this would naturally fall due, ignoring any snooze.
    var dueDate: Date {
        calendar.date(byAdding: .day, value: cadenceDays, to: lastDone) ?? lastDone
    }

    /// Where the item actually sits after a snooze pushes it out.
    var nextDue: Date {
        guard let snoozedUntil, snoozedUntil > dueDate else { return dueDate }
        return snoozedUntil
    }

    /// Whole days between today and the next due date.
    /// Negative means overdue, matching the way the list is written down.
    var gap: Int {
        let today = calendar.startOfDay(for: .now)
        let due = calendar.startOfDay(for: nextDue)
        return calendar.dateComponents([.day], from: today, to: due).day ?? 0
    }

    var isOverdue: Bool { gap < 0 }

    var elapsedDays: Int {
        let from = calendar.startOfDay(for: lastDone)
        let to = calendar.startOfDay(for: .now)
        return max(0, calendar.dateComponents([.day], from: from, to: to).day ?? 0)
    }

    /// 1.0 means exactly on cadence. 1.38 means 38% past the rhythm.
    var neglect: Double {
        Double(elapsedDays) / Double(max(cadenceDays, 1))
    }

    var neglectPercent: Int { Int((neglect * 100).rounded()) }

    /// The interval the user actually keeps, based on real completion history.
    /// Median rather than mean so one holiday or illness doesn't skew it.
    var medianActualInterval: Int? {
        let dates = (completions.map(\.date) + [lastDone]).sorted()
        guard dates.count >= 3 else { return nil }
        var intervals: [Int] = []
        for (earlier, later) in zip(dates, dates.dropFirst()) {
            let days = calendar.dateComponents([.day], from: earlier, to: later).day ?? 0
            if days > 0 { intervals.append(days) }
        }
        guard !intervals.isEmpty else { return nil }
        let sorted = intervals.sorted()
        let mid = sorted.count / 2
        return sorted.count.isMultiple(of: 2)
            ? (sorted[mid - 1] + sorted[mid]) / 2
            : sorted[mid]
    }

    func markDone(at date: Date = .now, note: String?, in context: ModelContext) {
        let trimmed = note?.trimmingCharacters(in: .whitespacesAndNewlines)
        let entry = Completion(date: date, note: (trimmed?.isEmpty ?? true) ? nil : trimmed)
        entry.item = self
        context.insert(entry)
        lastDone = date
        snoozedUntil = nil
    }

    func snooze(byDays days: Int) {
        let base = max(nextDue, .now)
        snoozedUntil = calendar.date(byAdding: .day, value: max(1, days), to: base)
    }
}
