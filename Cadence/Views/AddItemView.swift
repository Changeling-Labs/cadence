import SwiftUI
import SwiftData

struct AddItemView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    @State private var name: String = ""
    @State private var cadenceDays: Int = 21
    @State private var lastDone: Date = .now
    @State private var importance: Int = 2
    @State private var tagsText: String = ""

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
            .navigationTitle("New item")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") { save() }
                        .disabled(trimmedName.isEmpty)
                }
            }
        }
    }

    private func save() {
        let item = CadenceItem(
            name: trimmedName,
            cadenceDays: cadenceDays,
            lastDone: lastDone,
            importance: importance,
            tags: tags
        )
        context.insert(item)
        try? context.save()
        dismiss()
    }
}

#Preview {
    AddItemView()
}
