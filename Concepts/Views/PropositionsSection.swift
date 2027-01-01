//
//  PropositionsSection.swift
//  Concepts
//

import SwiftUI
import SwiftData

// Every proposition whose statement mentions this concept, on its page.
struct PropositionsSection: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.newConcept) private var newConcept
    @Query(sort: \Proposition.createdAt) private var allPropositions: [Proposition]

    let concept: Concept
    @State private var showingNewProposition = false
    @State private var editingProposition: Proposition?

    // The propositions that use this concept's term, matched by dictionary form,
    // so "All men are mortal." appears on the page for Man.
    private var propositions: [Proposition] {
        allPropositions.filter { proposition in
            !ConceptMatcher.concepts(mentionedIn: proposition.statement, from: [concept]).isEmpty
        }
    }

    var body: some View {
        let propositions = propositions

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
                    Text("No propositions mention \(concept.term) yet")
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
            PropositionFormSheet()
        }
        .sheet(item: $editingProposition) { proposition in
            PropositionFormSheet(editing: proposition)
        }
    }

    // The proposition's statement. Tap for its details, long-press for more.
    private func row(for proposition: Proposition) -> some View {
        NavigationLink {
            PropositionDetailView(proposition: proposition)
                .environment(\.newConcept, newConcept)
        } label: {
            Text(proposition.statement)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button("Copy Proposition", systemImage: "doc.on.doc") {
                UIPasteboard.general.string = proposition.statement
            }
            
            Button("Edit", systemImage: "pencil") {
                editingProposition = proposition
            }
            Button("Delete Proposition", systemImage: "trash", role: .destructive) {
                delete(proposition)
            }
        }
    }

    // Deletes the proposition only. Its concepts stay.
    private func delete(_ proposition: Proposition) {
        withAnimation {
            modelContext.delete(proposition)
        }
    }
}
