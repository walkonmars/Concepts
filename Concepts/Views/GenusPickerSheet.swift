//
//  GenusPickerSheet.swift
//  Concepts
//

import SwiftUI
import SwiftData

// Pick the concept this one is a kind of.
struct GenusPickerSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Query(filter: #Predicate<Concept> { $0.archivedAt == nil }, sort: \Concept.term)
    private var allConcepts: [Concept]

    let concept: Concept
    @State private var searchText = ""
    @State private var showingNewConcept = false

    // Concepts in this context or above it, matching the search.
    private var candidates: [Concept] {
        allConcepts
            .filter { concept.canLink(to: $0) }
            .filter { searchText.isEmpty || $0.term.localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        NavigationStack {
            List {
                if concept.genus != nil {
                    Section {
                        Button("Remove genus", role: .destructive) {
                            concept.setGenus(nil)
                            dismiss()
                        }
                    } footer: {
                        Text("\(concept.term) becomes the top of its own ladder.")
                    }
                }
                Section {
                    Button {
                        showingNewConcept = true
                    } label: {
                        Label("New Concept…", systemImage: "plus")
                    }
                }
                Section {
                    ForEach(candidates) { candidate in
                        row(for: candidate)
                    }
                } footer: {
                    Text("Shows concepts in \(concept.contextName) and the contexts it sits inside.")
                }
            }
            .searchable(text: $searchText, prompt: "Search concepts")
            .navigationTitle("Genus of \(concept.term)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .sheet(isPresented: $showingNewConcept) {
                CaptureSheet(initialContext: concept.contextName) { created in
                    if concept.canLink(to: created) {
                        concept.setGenus(created)
                        dismiss()
                    }
                }
            }
        }
    }

    // A tappable row, greyed out with the reason when it would make a loop.
    @ViewBuilder
    private func row(for candidate: Concept) -> some View {
        let problem = concept.genusProblem(with: candidate)
        Button {
            concept.setGenus(candidate)
            dismiss()
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(candidate.term)
                    if let problem {
                        Text(problem)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                Spacer()
                Text(candidate.contextName)
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Color(.tertiarySystemFill), in: Capsule())
                if candidate == concept.genus {
                    Image(systemName: "checkmark")
                        .foregroundStyle(.tint)
                        .accessibilityHidden(true) // NEW
                }
            }
        }
        .foregroundStyle(problem == nil ? .primary : .secondary)
        .disabled(problem != nil)
        .accessibilityAddTraits(candidate == concept.genus ? .isSelected : []) // NEW
    }
}
