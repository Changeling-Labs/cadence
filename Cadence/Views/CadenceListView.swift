import SwiftUI
import SwiftData

struct CadenceListView: View {
    @Environment(\.modelContext) private var context
    @Query private var items: [CadenceItem]

    @AppStorage("sortMode") private var sortRaw: String = SortMode.gap.rawValue
    @State private var showingAdd = false
    @State private var editingItem: CadenceItem?
    @State private var lastAction: DoneAction?

    enum SortMode: String, CaseIterable, Identifiable {
        case gap = "Gap"
        case neglect = "Neglect"
        var id: String { rawValue }
    }

    private var sortMode: SortMode {
        SortMode(rawValue: sortRaw) ?? .gap
    }

    private var activeItems: [CadenceItem] {
        items.filter { !$0.isPaused }
    }

    private var pausedItems: [CadenceItem] {
        items.filter(\.isPaused)
    }

    private var sortedItems: [CadenceItem] {
        switch sortMode {
        case .gap:
            return activeItems.sorted { $0.gap < $1.gap }
        case .neglect:
            return activeItems.sorted { $0.neglect > $1.neglect }
        }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(sortedItems) { item in
                        ItemRowView(item: item) {
                            markDone(item)
                        }
                        .onLongPressGesture {
                            editingItem = item
                        }
                        .accessibilityAction(named: "Edit") {
                            editingItem = item
                        }
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            Button(role: .destructive) {
                                delete(item)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }

                            Button {
                                item.snooze(byDays: 3)
                                save()
                            } label: {
                                Label("Snooze 3d", systemImage: "clock.arrow.circlepath")
                            }
                            .tint(.orange)

                            Button {
                                markDone(item)
                            } label: {
                                Label("Done", systemImage: "checkmark")
                            }
                            .tint(.green)
                        }
                        .swipeActions(edge: .leading) {
                            Button {
                                item.isPaused.toggle()
                                save()
                            } label: {
                                Label(
                                    item.isPaused ? "Resume" : "Pause",
                                    systemImage: item.isPaused ? "play" : "pause"
                                )
                            }
                            .tint(.gray)
                        }
                    }
                } header: {
                    Picker("Sort", selection: $sortRaw) {
                        ForEach(SortMode.allCases) { mode in
                            Text(mode.rawValue).tag(mode.rawValue)
                        }
                    }
                    .pickerStyle(.segmented)
                    .textCase(nil)
                    .padding(.vertical, 4)
                }

                if !pausedItems.isEmpty {
                    Section("Paused") {
                        ForEach(pausedItems) { item in
                            ItemRowView(item: item) {
                                markDone(item)
                            }
                            .onLongPressGesture {
                                editingItem = item
                            }
                            .accessibilityAction(named: "Edit") {
                                editingItem = item
                            }
                            .opacity(0.55)
                        }
                    }
                }

                Section {
                } footer: {
                    Text("Swipe left to finish, snooze or delete · Swipe right to pause · Touch and hold to edit.")
                }
            }
            .listStyle(.plain)
            .navigationTitle("Cadence")
            .overlay {
                if activeItems.isEmpty {
                    ContentUnavailableView(
                        "Nothing in your cadence yet",
                        systemImage: "clock.arrow.circlepath",
                        description: Text("Add the things you want to keep up with.")
                    )
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAdd = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .safeAreaInset(edge: .bottom) {
                if let action = lastAction {
                    DoneToast(action: action) {
                        undoLast()
                    } onAddNote: {
                        noteTarget = action
                    } onDismiss: {
                        withAnimation { lastAction = nil }
                    }
                }
            }
            .sheet(isPresented: $showingAdd) {
                ItemEditorView()
            }
            .sheet(item: $editingItem) { item in
                ItemEditorView(item: item)
            }
            .alert("Add a note", isPresented: noteAlertBinding) {
                TextField("What happened?", text: $noteDraft, axis: .vertical)
                Button("Save") { saveNote() }
                Button("Cancel", role: .cancel) { noteTarget = nil; noteDraft = "" }
            } message: {
                Text("Attached to this completion. Optional.")
            }
        }
    }

    // MARK: - Actions

    @State private var noteTarget: DoneAction?
    @State private var noteDraft: String = ""

    private var noteAlertBinding: Binding<Bool> {
        Binding(
            get: { noteTarget != nil },
            set: { if !$0 { noteTarget = nil } }
        )
    }

    private func markDone(_ item: CadenceItem) {
        let previousLastDone = item.lastDone
        let previousSnooze = item.snoozedUntil

        let completion = Completion(date: .now, note: nil)
        completion.item = item
        context.insert(completion)
        item.lastDone = .now
        item.snoozedUntil = nil
        save()

        let action = DoneAction(
            item: item,
            completion: completion,
            previousLastDone: previousLastDone,
            previousSnooze: previousSnooze
        )
        withAnimation {
            lastAction = action
        }
    }

    private func undoLast() {
        guard let action = lastAction else { return }
        context.delete(action.completion)
        action.item.lastDone = action.previousLastDone
        action.item.snoozedUntil = action.previousSnooze
        save()
        withAnimation {
            lastAction = nil
        }
    }

    private func saveNote() {
        let text = noteDraft.trimmingCharacters(in: .whitespacesAndNewlines)
        if let target = noteTarget, !text.isEmpty {
            target.completion.note = text
            save()
        }
        noteTarget = nil
        noteDraft = ""
    }

    private func delete(_ item: CadenceItem) {
        context.delete(item)
        save()
    }

    private func save() {
        try? context.save()
    }
}

// MARK: - Toast

private struct DoneToast: View {
    let action: DoneAction
    let onUndo: () -> Void
    let onAddNote: () -> Void
    let onDismiss: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(.green)

            Text("\(action.item.name) done")
                .font(.subheadline.weight(.medium))
                .lineLimit(1)

            Spacer(minLength: 4)

            Button("Note", action: onAddNote)
                .font(.subheadline.weight(.semibold))

            Button("Undo", action: onUndo)
                .font(.subheadline.weight(.semibold))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(.thinMaterial, in: Capsule())
        .overlay(Capsule().strokeBorder(.quaternary))
        .padding(.horizontal, 16)
        .padding(.bottom, 8)
        .transition(.move(edge: .bottom).combined(with: .opacity))
        .onTapGesture(perform: onDismiss)
        .task(id: action.id) {
            try? await Task.sleep(for: .seconds(4))
            guard !Task.isCancelled else { return }
            onDismiss()
        }
    }
}

struct DoneAction: Identifiable {
    let id = UUID()
    let item: CadenceItem
    let completion: Completion
    let previousLastDone: Date
    let previousSnooze: Date?
}
