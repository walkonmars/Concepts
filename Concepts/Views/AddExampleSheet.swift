//
//  AddExampleSheet.swift
//  Concepts
//

import SwiftUI
import SwiftData

struct AddExampleSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let concept: Concept

    @State private var title: String = ""
    @State private var kind: ExampleKind = .code
    @State private var bodyText: String = ""
    @State private var language: String = "Swift"
    @State private var note: String = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Title") {
                    TextField("What does this example show?", text: $title)
                }

                Section("Kind") {
                    Picker("Kind", selection: $kind) {
                        ForEach(ExampleKind.allCases) { kind in
                            Text(kind.label).tag(kind)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                switch kind {
                case .code:
                    Section("Code") {
                        TextField("Swift code", text: $bodyText, axis: .vertical)
                            .lineLimit(5...15)
                            .font(.system(.body, design: .monospaced))
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                    }
                    Section("Language") {
                        TextField("Language", text: $language)
                    }
                case .text:
                    Section {
                        TextField("Example text", text: $bodyText, axis: .vertical)
                            .lineLimit(5...15)
                    } header: {
                        Text("Text")
                    } footer: {
                        Text(verbatim: "Formatting: **bold**, *italic*, - list item")
                    }
                case .image:
                    Section("Image") {
                        Text("Image examples come in a later step.")
                            .foregroundStyle(.secondary)
                    }
                }

                Section("Note (optional)") {
                    TextField("What should you notice?", text: $note, axis: .vertical)
                        .lineLimit(2...5)
                }
            }
            .navigationTitle("New Example")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(!canSave)
                }
            }
        }
    }

    private func trimmed(_ s: String) -> String {
        s.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var canSave: Bool {
        guard !trimmed(title).isEmpty else { return false }
        switch kind {
        case .code, .text:
            return !trimmed(bodyText).isEmpty
        case .image:
            return false // turned on in step 3
        }
    }

    private func save() {
        let cleanLanguage = trimmed(language)
        let example = Example(
            title: trimmed(title),
            kind: kind,
            bodyText: bodyText,
            language: cleanLanguage.isEmpty ? "Swift" : cleanLanguage,
            note: trimmed(note)
        )
        modelContext.insert(example)

        let nextOrder = (concept.conceptExamples?.map(\.order).max() ?? -1) + 1
        let link = ConceptExample(concept: concept, example: example, order: nextOrder)
        modelContext.insert(link)

        do {
            try modelContext.save()
            dismiss()
        } catch {
            print("Failed to save example: \(error.localizedDescription)")
        }
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true, cloudKitDatabase: .none)
    let container = try! ModelContainer(
        for: Concept.self, Definition.self, Example.self, ConceptExample.self,
        configurations: config
    )
    let concept = Concept(term: "VStack", context: "SwiftUI")
    container.mainContext.insert(concept)

    return AddExampleSheet(concept: concept)
        .modelContainer(container)
}
