//
//  PropositionFormSheet.swift
//  Concepts
//

import SwiftUI
import SwiftData

// Add a new proposition, or edit one. The fields shown depend on the kind.
struct PropositionFormSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query private var concepts: [Concept]

    let editing: Proposition?

    @State private var statement: String
    @State private var kind: PropositionKind
    @State private var quantifier: String
    @State private var subjectTerm: String
    @State private var copula: String
    @State private var predicateTerm: String
    @State private var agent: String
    @State private var situation: String
    @State private var modal: Modal
    @State private var action: String
    @State private var subjectConceptID: UUID?
    @State private var predicateConceptID: UUID?
    @State private var picking: ConceptSlot?

    // Which concept picker is open.
    private enum ConceptSlot: Identifiable {
        case subject, predicate
        var id: Self { self }
    }

    // Pass a proposition to edit it. Leave it out to add a new one;
    // subjectConceptID fills in the subject when adding from a concept's page.
    init(editing: Proposition? = nil, subjectConceptID: UUID? = nil) {
        self.editing = editing
        _statement = State(initialValue: editing?.statement ?? "")
        _kind = State(initialValue: editing?.kind ?? .proposition)
        _quantifier = State(initialValue: editing?.quantifier ?? "")
        _subjectTerm = State(initialValue: editing?.subjectTerm ?? "")
        _copula = State(initialValue: editing?.copula ?? "")
        _predicateTerm = State(initialValue: editing?.predicateTerm ?? "")
        _agent = State(initialValue: editing?.agent ?? "")
        _situation = State(initialValue: editing?.situation ?? "")
        _modal = State(initialValue: editing?.modal ?? .must)
        _action = State(initialValue: editing?.action ?? "")
        _subjectConceptID = State(initialValue: editing?.subjectConceptID ?? subjectConceptID)
        _predicateConceptID = State(initialValue: editing?.predicateConceptID)
    }

    private var isRule: Bool { kind == .rule }

    var body: some View {
        let draft = makeDraft()
        let problem = draft.validationProblem()

        NavigationStack {
            Form {
                Section("Statement") {
                    TextField("Statement", text: $statement, axis: .vertical)
                        .lineLimit(2...6)
                    Picker("Kind", selection: $kind) {
                        ForEach(PropositionKind.allCases) { option in
                            Text(option.label).tag(option)
                        }
                    }
                }

                if isRule {
                    Section {
                        TextField("Quantifier", text: $quantifier)
                        TextField("Agent", text: $agent)
                        TextField("Situation", text: $situation)
                        Picker("Modal", selection: $modal) {
                            ForEach(Modal.allCases) { option in
                                Text(option.label).tag(option)
                            }
                        }
                        .pickerStyle(.segmented)
                        TextField("Action", text: $action)
                    } header: {
                        Text("Rule")
                    } footer: {
                        if let rendered = draft.renderedRule {
                            Text(rendered)
                        }
                    }
                } else {
                    Section {
                        TextField("Quantifier", text: $quantifier)
                        TextField("Subject term", text: $subjectTerm)
                        TextField("Copula", text: $copula)
                        TextField("Predicate term", text: $predicateTerm)
                    } header: {
                        Text("Categorical Parts")
                    } footer: {
                        if let rendered = draft.renderedCategorical {
                            Text(rendered)
                        } else if kind == .proposition {
                            Text("Optional for a plain proposition.")
                        }
                    }
                }

                Section("Concepts") {
                    conceptRow("Subject", id: subjectConceptID, slot: .subject)
                    conceptRow("Predicate", id: predicateConceptID, slot: .predicate)
                }

                if let problem {
                    Section {
                        Label(problem.message, systemImage: "exclamationmark.circle")
                            .foregroundStyle(.secondary)
                    }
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
                        .disabled(problem != nil)
                }
            }
            .sheet(item: $picking) { slot in
                switch slot {
                case .subject:
                    ConceptPickerSheet(title: "Subject Concept", selectedID: $subjectConceptID)
                case .predicate:
                    ConceptPickerSheet(title: "Predicate Concept", selectedID: $predicateConceptID)
                }
            }
        }
    }

    // A row that shows the linked concept and opens its picker.
    private func conceptRow(_ label: String, id: UUID?, slot: ConceptSlot) -> some View {
        Button {
            picking = slot
        } label: {
            LabeledContent(label, value: term(for: id) ?? "None")
        }
        .foregroundStyle(.primary)
    }

    // The term of the concept with this id, or nil if there's none.
    private func term(for id: UUID?) -> String? {
        guard let id else { return nil }
        return concepts.first { $0.id == id }?.term
    }

    // An unsaved copy of what's typed, so the model's own validation can check it.
    private func makeDraft() -> Proposition {
        let draft = Proposition(statement: "")
        apply(to: draft)
        return draft
    }

    // Copies the form into a proposition, clearing the fields this kind doesn't use.
    private func apply(to proposition: Proposition) {
        proposition.statement = clean(statement)
        proposition.kind = kind
        proposition.quantifier = clean(quantifier)
        proposition.subjectConceptID = subjectConceptID
        proposition.predicateConceptID = predicateConceptID

        if isRule {
            proposition.agent = clean(agent)
            proposition.situation = clean(situation)
            proposition.modal = modal
            proposition.action = clean(action)
            proposition.subjectTerm = ""
            proposition.copula = ""
            proposition.predicateTerm = ""
        } else {
            proposition.subjectTerm = clean(subjectTerm)
            proposition.copula = clean(copula)
            proposition.predicateTerm = clean(predicateTerm)
            proposition.agent = ""
            proposition.situation = ""
            proposition.modal = nil
            proposition.action = ""
            proposition.ruleKindRaw = ""
            proposition.appliedPrinciples = []
        }
    }

    private func clean(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func save() {
        let proposition = editing ?? Proposition(statement: "")
        apply(to: proposition)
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
    let concept = Concept(term: "Proposition")
    container.mainContext.insert(concept)

    return PropositionFormSheet(subjectConceptID: concept.id)
        .modelContainer(container)
}
