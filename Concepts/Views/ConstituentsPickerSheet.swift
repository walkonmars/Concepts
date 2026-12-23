//
//  ConstituentsPickerSheet.swift
//  Concepts
//

import SwiftUI
import SwiftData

// Pick the concepts this one is composed of.
struct ConstituentsPickerSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Query(filter: #Predicate<Concept> { $0.archivedAt == nil }, sort: \Concept.term)
    private var allConcepts: [Concept]

    let concept: Concept
    @State private var searchText = ""
    @State private var showingNewConcept = false

    private var candidates: [Concept] {
        allConcepts
            .filter { concept.canLink(to: $0) }
            .filter { searchText.isEmpty || $0.term.localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        NavigationStack {
            List {
                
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
            .navigationTitle("\(concept.term) is composed of")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(role: .confirm) { dismiss() }
                }
            }
            .sheet(isPresented: $showingNewConcept) {
                CaptureSheet(initialContext: concept.contextName) { created in
                    if concept.canLink(to: created) {
                        concept.toggleConstituent(created)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func row(for candidate: Concept) -> some View {
        let isSelected = (concept.constituents ?? []).contains(candidate)
        let problem = isSelected ? nil : concept.constituentProblem(with: candidate)

        Button {
            concept.toggleConstituent(candidate)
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
                if isSelected {
                    Image(systemName: "checkmark")
                        .foregroundStyle(.tint)
                        .accessibilityHidden(true)
                }
            }
        }
        .foregroundStyle(problem == nil ? .primary : .secondary)
        .disabled(problem != nil)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
