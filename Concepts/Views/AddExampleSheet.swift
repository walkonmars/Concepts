//
//  AddExampleSheet.swift
//  Concepts
//
//  Created by Marshall Walker on 11/20/26.
//

import SwiftUI
import SwiftData

struct AddExampleSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let concept: Concept

    @State private var descriptionText: String = ""
    @State private var selectedKind: Kind = .text
    @State private var bodyText: String = ""
    @State private var imageName: String = ""

    enum Kind: String, CaseIterable, Identifiable {
        case text = "Text"
        case code = "Code"
        case image = "Image"
        var id: String { rawValue }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Description") {
                    TextField("What does this example show?", text: $descriptionText)
                }

                Section("Kind") {
                    Picker("Kind", selection: $selectedKind) {
                        ForEach(Kind.allCases) { kind in
                            Text(kind.rawValue).tag(kind)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section("Content") {
                    switch selectedKind {
                    case .text, .code:
                        TextField(
                            selectedKind == .text ? "Example text" : "Swift code",
                            text: $bodyText,
                            axis: .vertical
                        )
                        .lineLimit(5...12)
                        .font(selectedKind == .code ? .system(.body, design: .monospaced) : .body)
                    case .image:
                        TextField("Asset name", text: $imageName)
                    }
                }
            }
            .navigationTitle("New Example")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        save()
                    }
                    .disabled(!canSave)
                }
            }
        }
    }

    private var canSave: Bool {
        guard !descriptionText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return false
        }
        switch selectedKind {
        case .text, .code:
            return !bodyText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        case .image:
            return !imageName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
    }

    private func save() {
        let content: ExampleContent
        switch selectedKind {
        case .text:
            content = .text(body: bodyText)
        case .code:
            content = .code(body: bodyText)
        case .image:
            content = .image(imageName: imageName)
        }

        let example = Example(descriptionText: descriptionText, content: content)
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
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: Concept.self, Example.self, ConceptExample.self, configurations: config)
    let context = container.mainContext
    let concept = Concept(term: "VStack", context: "SwiftUI")
    context.insert(concept)

    return AddExampleSheet(concept: concept)
        .modelContainer(container)
}
