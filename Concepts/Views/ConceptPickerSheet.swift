//
//  ConceptPickerSheet.swift
//  Concepts
//

import SwiftUI
import SwiftData

// Pick the concept a proposition's subject or predicate is about.
// Stores only the concept's id, so Concept itself needs nothing new.
struct ConceptPickerSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Query(filter: #Predicate<Concept> { $0.archivedAt == nil }, sort: \Concept.term)
    private var allConcepts: [Concept]

    let title: String
    @Binding var selectedID: UUID?
    @State private var searchText = ""

    // Non-archived concepts matching the search.
    private var candidates: [Concept] {
        allConcepts.filter {
            searchText.isEmpty || $0.term.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        NavigationStack {
            List {
                if selectedID != nil {
                    Section {
                        Button("Clear", role: .destructive) {
                            selectedID = nil
                            dismiss()
                        }
                    } footer: {
                        Text("The term you typed stays. Only the link to a concept is removed.")
                    }
                }
                Section {
                    ForEach(candidates) { candidate in
                        row(for: candidate)
                    }
                }
            }
            .searchable(text: $searchText, prompt: "Search concepts")
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .close) { dismiss() }
                }
            }
        }
    }

    // A tappable row with the concept's context and a checkmark on the current choice.
    private func row(for candidate: Concept) -> some View {
        let isSelected = candidate.id == selectedID
        return Button {
            selectedID = candidate.id
            dismiss()
        } label: {
            HStack {
                Text(candidate.term)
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
        .foregroundStyle(.primary)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
