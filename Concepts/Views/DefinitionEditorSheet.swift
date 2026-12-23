//
//  DefinitionEditorSheet.swift
//  Concepts
//

import SwiftUI
import SwiftData

struct DefinitionEditorSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let concept: Concept
    let revising: Definition?

    @State private var text: String
    @State private var justification: String
    @State private var makeStable: Bool

    // Pass a definition to revise it. Leave it out to write a new one.
    init(concept: Concept, revising: Definition? = nil) {
        self.concept = concept
        self.revising = revising
        _text = State(initialValue: revising?.text ?? "")
        _justification = State(initialValue: "")
        _makeStable = State(initialValue: revising != nil || concept.stableDefinition == nil)
    }

    private var cleanedText: String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var cleanedJustification: String {
        justification.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    // A revision must change the wording and say why.
    private var canSave: Bool {
        guard !cleanedText.isEmpty, cleanedText != revising?.text else { return false }
        return revising == nil || !cleanedJustification.isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextEditor(text: $text)
                        .frame(minHeight: 160)
                } header: {
                    Text("Definition")
                } footer: {
                    if revising != nil {
                        Text("Saving creates a new version. The original stays in the history.")
                    }
                }

                Section {
                    TextEditor(text: $justification)
                        .frame(minHeight: 100)
                } header: {
                    Text(revising == nil ? "Why this wording?" : "Why this change?")
                } footer: {
                    if revising == nil {
                        Text("Optional. What makes this definition a good one.")
                    } else {
                        Text("Required. What changed, and why the new wording is better.")
                    }
                }

                Section {
                    Toggle("Make this the stable definition", isOn: $makeStable)
                }
            }
            .navigationTitle(revising == nil ? "New Definition" : "Revise Definition")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .close) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(role: .confirm) { save() }
                        .disabled(!canSave)
                }
            }
        }
    }

    private func save() {
        concept.addDefinition(cleanedText, makeStable: makeStable,
                              justification: cleanedJustification,
                              revisedFrom: revising, in: modelContext)
        do {
            try modelContext.save()
            dismiss()
        } catch {
            print("Failed to save definition: \(error.localizedDescription)")
        }
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true, cloudKitDatabase: .none)
    let container = try! ModelContainer(
        for: Concept.self, Definition.self, Example.self, ConceptExample.self, ConceptContext.self,
        configurations: config
    )
    let concept = Concept(term: "Token")
    container.mainContext.insert(concept)

    return DefinitionEditorSheet(concept: concept)
        .modelContainer(container)
}
