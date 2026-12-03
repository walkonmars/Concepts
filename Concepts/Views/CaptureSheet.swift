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

    @State private var term: String = ""
    @State private var context: String = ""

    private var cleanedTerm: String {
        term.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var cleanedContext: String {
        Concept.cleanContext(context)
    }

    // Contexts already used, alphabetized, filtered by what's typed.
    private var suggestions: [String] {
        let used = Set(allConcepts.map(\.context))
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
                }

                Section {
                    TextField("Context (e.g. Physics)", text: $context)
                        .textInputAutocapitalization(.words)

                    if !suggestions.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack {
                                ForEach(suggestions, id: \.self) { suggestion in
                                    Button(suggestion) { context = suggestion }
                                        .buttonStyle(.bordered)
                                }
                            }
                        }
                    }
                } footer: {
                    Text("Saved as \"\(cleanedContext)\". Leave blank for General.")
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
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { saveConcept() }
                        .disabled(cleanedTerm.isEmpty || isDuplicate)
                }
            }
        }
    }

    private func saveConcept() {
        let newConcept = Concept(term: cleanedTerm, context: cleanedContext)
        modelContext.insert(newConcept)
        do {
            try modelContext.save()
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
