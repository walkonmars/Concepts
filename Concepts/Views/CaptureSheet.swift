//
//  CaptureSheet.swift
//  Concepts
//

import SwiftUI
import SwiftData

struct CaptureSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    // All concepts, including archived ones, for suggestions and duplicate checks.
    @Query private var allConcepts: [Concept]
    // Every context object, for suggestions.
    @Query(sort: \ConceptContext.name) private var allContexts: [ConceptContext]

    @State private var term: String = ""
    let onCreated: ((Concept) -> Void)?
    @State private var context: String

    init(initialContext: String = "", onCreated: ((Concept) -> Void)? = nil) {
        self.onCreated = onCreated
        _context = State(initialValue: initialContext)
    }
    @State private var definitionText: String = ""
    @State private var makeStable: Bool = true

    // Which field has the keyboard, so Return can move you forward.
    private enum Field: Hashable { case term, context, definition }
    @FocusState private var focusedField: Field?

    private var cleanedTerm: String {
        term.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var cleanedContext: String {
        Concept.cleanContext(context)
    }

    private var cleanedDefinition: String {
        definitionText.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    // Contexts already used, alphabetized, filtered by what's typed.
    private var suggestions: [String] {
        let used = Set(allContexts.map(\.name))
        let typed = context.trimmingCharacters(in: .whitespaces).lowercased()
        return used
            .filter { typed.isEmpty || $0.lowercased().hasPrefix(typed) }
            .filter { $0 != cleanedContext || context.isEmpty }
            .sorted()
    }

    private var isDuplicate: Bool {
        allConcepts.contains {
            $0.normalizedTerm == cleanedTerm.lowercased() &&
            $0.normalizedContext == cleanedContext.lowercased()
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Term", text: $term)
                        .textInputAutocapitalization(.never)
                        .focused($focusedField, equals: .term)
                        .submitLabel(.next)
                        .onSubmit { focusedField = .context }
                }

                Section {
                    TextField("Context (e.g. Physics)", text: $context)
                        .textInputAutocapitalization(.words)
                        .focused($focusedField, equals: .context)
                        .submitLabel(.next)
                        .onSubmit { focusedField = .definition }

                    if !suggestions.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack {
                                ForEach(suggestions, id: \.self) { suggestion in
                                    Button(suggestion) {
                                        context = suggestion
                                        focusedField = .definition
                                    }
                                    .buttonStyle(.bordered)
                                }
                            }
                        }
                    }
                } footer: {
                    Text("Saved as \"\(cleanedContext)\". Leave blank for General.")
                }

                Section {
                    TextField("Definition (optional)", text: $definitionText, axis: .vertical)
                        .lineLimit(3...8)
                        .focused($focusedField, equals: .definition)

                    if !cleanedDefinition.isEmpty {
                        Toggle("Use as stable definition", isOn: $makeStable)
                    }
                } footer: {
                    Text("You can add or refine definitions later.")
                }

                if isDuplicate {
                    Section {
                        Label("\"\(cleanedTerm)\" already exists in \(cleanedContext).",
                              systemImage: "exclamationmark.triangle")
                            .foregroundStyle(.orange)
                    }
                }
            }
            .navigationTitle("New Concept")
            .onAppear { focusedField = .term }
            .toolbar {
                // The system draws these as an X and a tinted checkmark.
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .close) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(role: .confirm) { saveConcept() }
                        .disabled(cleanedTerm.isEmpty || isDuplicate)
                }
            }
        }
    }

    private func saveConcept() {
        let newConcept = Concept(term: cleanedTerm)
        modelContext.insert(newConcept)
        newConcept.moveToContext(named: cleanedContext, in: modelContext)

        // Only create a Definition if something was typed.
        if !cleanedDefinition.isEmpty {
            newConcept.addDefinition(cleanedDefinition, makeStable: makeStable, in: modelContext)
        }

        do {
            try modelContext.save()
            onCreated?(newConcept)
            dismiss()
        } catch {
            print("Failed to save concept: \(error)")
        }
    }
}

#Preview {
    CaptureSheet()
        .modelContainer(for: [Concept.self, Definition.self, Example.self, ConceptExample.self], inMemory: true)
}
