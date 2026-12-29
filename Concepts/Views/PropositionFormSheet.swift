//
//  PropositionFormSheet.swift
//  Concepts
//

import SwiftUI
import SwiftData

// Add a new proposition, or edit one. A proposition is just its statement;
// the concepts it mentions are found automatically.
struct PropositionFormSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(filter: #Predicate<Concept> { $0.archivedAt == nil }, sort: \Concept.term)
    private var concepts: [Concept]

    let editing: Proposition?
    private let subjectConceptID: UUID?

    @State private var statement: String

    // Pass a proposition to edit it. Leave it out to add a new one.
    // subjectConceptID keeps a new proposition on the concept page it was added from
    // until the page finds propositions by their wording (step 15d).
    init(editing: Proposition? = nil, subjectConceptID: UUID? = nil) {
        self.editing = editing
        self.subjectConceptID = editing?.subjectConceptID ?? subjectConceptID
        _statement = State(initialValue: editing?.statement ?? "")
    }

    private var cleanedStatement: String {
        statement.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        let linked = ConceptMatcher.concepts(mentionedIn: cleanedStatement, from: concepts)

        NavigationStack {
            Form {
                Section("Statement") {
                    TextField("All men are mortal.", text: $statement, axis: .vertical)
                        .lineLimit(2...6)
                }

                Section {
                    if linked.isEmpty {
                        Text("No concepts mentioned yet")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(linked) { concept in
                            Label(concept.term, systemImage: "link")
                        }
                    }
                } header: {
                    Text("Linked Concepts")
                } footer: {
                    Text("Concepts link automatically when the statement uses their term. To change a link, change the wording.")
                }
            }
            .navigationTitle(editing == nil ? "New Proposition" : "Edit Proposition")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .close) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(role: .confirm) { save() }
                        .disabled(cleanedStatement.isEmpty)
                }
            }
        }
    }

    private func save() {
        let proposition = editing ?? Proposition(statement: "")
        proposition.statement = cleanedStatement
        proposition.subjectConceptID = subjectConceptID
        proposition.modifiedAt = .now
        if editing == nil {
            modelContext.insert(proposition)
        }
        do {
            try modelContext.save()
            dismiss()
        } catch {
            print("Failed to save proposition: \(error.localizedDescription)")
        }
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true, cloudKitDatabase: .none)
    let container = try! ModelContainer(
        for: Schema(versionedSchema: ConceptsSchemaV2.self),
        configurations: config
    )
    container.mainContext.insert(Concept(term: "Man"))
    container.mainContext.insert(Concept(term: "Mortal"))

    return PropositionFormSheet()
        .modelContainer(container)
}
