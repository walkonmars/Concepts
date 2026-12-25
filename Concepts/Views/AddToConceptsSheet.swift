//
//  AddToConceptsSheet.swift
//  Concepts
//

import SwiftUI
import SwiftData

// Put one example in more concepts, or take it out of them.
// The concept it was opened from stays checked, since the example lives there.
struct AddToConceptsSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(filter: #Predicate<Concept> { $0.archivedAt == nil }, sort: \Concept.term)
    private var concepts: [Concept]

    let example: Example
    let currentConcept: Concept

    @State private var searchText = ""

    // Concepts whose term matches the search, or all of them when it's empty.
    private var matches: [Concept] {
        guard !searchText.isEmpty else { return concepts }
        return concepts.filter { $0.term.localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        NavigationStack {
            List(matches) { concept in
                Button {
                    toggle(concept)
                } label: {
                    HStack {
                        Text(concept.term)
                        Spacer()
                        if link(to: concept) != nil {
                            Image(systemName: "checkmark")
                                .foregroundStyle(.tint)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .foregroundStyle(.primary)
                .disabled(concept === currentConcept)
            }
            .searchable(text: $searchText, prompt: "Search concepts")
            .navigationTitle("Add to Concepts")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(role: .confirm) { dismiss() }
                }
            }
        }
    }

    // The link between this example and a concept, if there is one.
    private func link(to concept: Concept) -> ConceptExample? {
        (example.conceptLinks ?? []).first { $0.concept === concept }
    }

    // Links the example to the concept at the bottom of its examples,
    // or unlinks it if it's already there.
    private func toggle(_ concept: Concept) {
        if let existing = link(to: concept) {
            modelContext.delete(existing)
        } else {
            let nextOrder = (concept.conceptExamples?.map(\.order).max() ?? -1) + 1
            modelContext.insert(ConceptExample(concept: concept, example: example, order: nextOrder))
        }
        try? modelContext.save()
    }
}
