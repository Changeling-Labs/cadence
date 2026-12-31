import SwiftUI
import SwiftData

/// One form for both jobs: creating a new cadence item and editing an existing one.
struct ItemEditorView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    /// The item being edited; `nil` means we're creating a new one.
    let item: CadenceItem?

    @State private var name: String
    @State private var cadenceDays: Int
    @State private var lastDone: Date
    @State private var importance: Int
    @State private var tagsText: String

    init(item: CadenceItem? = nil) {
        self.item = item
        _name = State(initialValue: item?.name ?? "")
        _cadenceDays = State(initialValue: item?.cadenceDays ?? 21)
        _lastDone = State(initialValue: item?.lastDone ?? .now)
        _importance = State(initialValue: item?.importance ?? 2)
        _tagsText = State(initialValue: item?.tags.joined(separator: ", ") ?? "")
    }

    private var isEditing: Bool { item != nil }

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var selectedMeaning: String {
        let level = ImportanceLevel(rawValue: importance) ?? .nice
        return "\(level.rawValue) of 3 · \(level.label) — \(level.meaning)."
    }

    private var tags: [String] {
        tagsText
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Haircut, Call family, Oil change…", text: $name)
                } footer: {
                    Text("Name it exactly as you picture it. If something needs lead time, log the thing you actually do first — \"Book oil change\" rather than \"Oil change\".")
                }

                Section("Rhythm") {
                    Stepper("Every \(cadenceDays) days", value: $cadenceDays, in: 1...365)
                    DatePicker("Last done", selection: $lastDone, displayedComponents: .date)
                }

                Section {
                    Picker("Importance", selection: $importance) {
                        ForEach(ImportanceLevel.allCases) { level in
                            Text(level.label).tag(level.rawValue)
                        }
                    }
                    .pickerStyle(.segmented)
                    .accessibilityLabel("Importance")
                } header: {
                    Text("Importance")
                } footer: {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(selectedMeaning)
                        Text("A visual marker only: it draws 1–3 dots beside the item's name. It never changes the sort order or due dates — you decide what matters on the day.")
                    }
                }

                Section("Tags") {
                    TextField("friends, family, car", text: $tagsText)
                        .textInputAutocapitalization(.never)
                }
            }
            .navigationTitle(isEditing ? "Edit item" : "New item")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(isEditing ? "Save" : "Add") { save() }
                        .disabled(trimmedName.isEmpty)
                }
            }
        }
    }

    private func save() {
        if let item {
            item.name = trimmedName
            item.cadenceDays = max(1, cadenceDays)
            item.lastDone = lastDone
            item.importance = min(max(importance, 1), 3)
            item.tags = tags
        } else {
            let item = CadenceItem(
                name: trimmedName,
                cadenceDays: cadenceDays,
                lastDone: lastDone,
                importance: importance,
                tags: tags
            )
            context.insert(item)
        }
        try? context.save()
        dismiss()
    }
}

#Preview {
    ItemEditorView()
}
