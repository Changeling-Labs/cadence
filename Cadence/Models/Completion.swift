import Foundation
import SwiftData

@Model
final class Completion {
    var date: Date
    /// Short, timestamped note. Thinking tweet, not diary.
    var note: String?
    var item: CadenceItem?

    init(date: Date = .now, note: String? = nil) {
        self.date = date
        self.note = note
    }
}
