//
//  PropositionDetailView.swift
//  Concepts
//

import SwiftUI
import SwiftData

// One proposition: its statement and the concepts it mentions.
struct PropositionDetailView: View {
    @Environment(\.newConcept) private var newConcept
    @Query(filter: #Predicate<Concept> { $0.archivedAt == nil }, sort: \Concept.term)
    private var concepts: [Concept]

    let proposition: Proposition

    @State private var showingEditor = false

    var body: some View {
        let linked = ConceptMatcher.concepts(mentionedIn: proposition.statement, from: concepts)

        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                Text(proposition.statement)
                    .font(.title2.bold())
                    .fixedSize(horizontal: false, vertical: true)
                    .textSelection(.enabled)

                VStack(alignment: .leading, spacing: 8) {
                    SectionHeader("Linked Concepts")
                    SectionCard {
                        if linked.isEmpty {
                            Text("This statement doesn't mention any of your concepts yet.")
                                .foregroundStyle(.secondary)
                        } else {
                            ForEach(linked) { concept in
                                conceptRow(concept)
                                if concept.id != linked.last?.id {
                                    Divider()
                                }
                            }
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
        }
        .navigationTitle("Proposition")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Edit") {
                    showingEditor = true
                }
            }
        }
        .sheet(isPresented: $showingEditor) {
            PropositionFormSheet(editing: proposition)
        }
    }

    // A row that opens the concept's page.
    private func conceptRow(_ concept: Concept) -> some View {
        NavigationLink {
            ConceptMainView(concept: concept)
                .environment(\.newConcept, newConcept)
        } label: {
            HStack {
                Text(concept.term)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .accessibilityHidden(true)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
