//
//  PropositionsSection.swift
//  Concepts
//

import SwiftUI
import SwiftData

// The propositions this concept is the subject or predicate of, on its page.
struct PropositionsSection: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.newConcept) private var newConcept
    @Query private var propositions: [Proposition]

    let conceptID: UUID
    @State private var showingNewProposition = false
    @State private var editingProposition: Proposition?

    init(conceptID: UUID) {
        self.conceptID = conceptID
        let id: UUID? = conceptID
        _propositions = Query(
            filter: #Predicate<Proposition> {
                $0.subjectConceptID == id || $0.predicateConceptID == id
            },
            sort: \Proposition.createdAt
        )
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionHeader("Propositions") {
                Button("Add Proposition", systemImage: "plus") {
                    showingNewProposition = true
                }
                .labelStyle(.iconOnly)
                .font(.subheadline)
            }

            SectionCard {
                if propositions.isEmpty {
                    Text("No propositions yet")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(propositions) { proposition in
                        if proposition !== propositions.first {
                            Divider()
                        }
                        row(for: proposition)
                    }
                }
            }
        }
        .sheet(isPresented: $showingNewProposition) {
            PropositionFormSheet(subjectConceptID: conceptID)
        }
        .sheet(item: $editingProposition) { proposition in
            PropositionFormSheet(editing: proposition)
        }
    }

    // The proposition's wording with its kind underneath. Tap for its details, long-press for more.
    private func row(for proposition: Proposition) -> some View {
        NavigationLink {
            PropositionDetailView(proposition: proposition)
                .environment(\.newConcept, newConcept)
        } label: {
            VStack(alignment: .leading, spacing: 2) {
                Text(proposition.displayText)
                    .fixedSize(horizontal: false, vertical: true)
                Text(kindLine(for: proposition))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button("Edit", systemImage: "pencil") {
                editingProposition = proposition
            }
            Button("Delete Proposition", systemImage: "trash", role: .destructive) {
                delete(proposition)
            }
        }
    }

    // "Rule · Requirement" for rules, otherwise just the kind.
    private func kindLine(for proposition: Proposition) -> String {
        if let form = proposition.ruleForm {
            return "\(proposition.kind.label) · \(form)"
        }
        return proposition.kind.label
    }

    // Deletes the proposition only. Its concepts stay.
    private func delete(_ proposition: Proposition) {
        withAnimation {
            modelContext.delete(proposition)
        }
    }
}
