//
//  PropositionDetailView.swift
//  Concepts
//

import SwiftUI
import SwiftData

// One proposition: its wording, kind, parts, and the concepts it's about.
struct PropositionDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.newConcept) private var newConcept
    let proposition: Proposition

    @State private var showingEditor = false

    // The sentence built from the parts, for rules or categorical propositions.
    private var rendered: String? {
        proposition.isRule ? proposition.renderedRule : proposition.renderedCategorical
    }

    // "Rule · Requirement" for rules, otherwise just the kind.
    private var kindLine: String {
        if let form = proposition.ruleForm {
            return "\(proposition.kind.label) · \(form)"
        }
        return proposition.kind.label
    }

    // The parts that have text, labeled, in reading order.
    private var parts: [(label: String, value: String)] {
        let all: [(label: String, value: String)]
        if proposition.isRule {
            all = [("Quantifier", proposition.quantifier),
                   ("Agent", proposition.agent),
                   ("Situation", proposition.situation),
                   ("Modal", proposition.modal?.label ?? ""),
                   ("Action", proposition.action)]
        } else {
            all = [("Quantifier", proposition.quantifier),
                   ("Subject term", proposition.subjectTerm),
                   ("Copula", proposition.copula),
                   ("Predicate term", proposition.predicateTerm)]
        }
        return all.filter { !$0.value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(proposition.displayText)
                        .font(.title2.bold())
                        .fixedSize(horizontal: false, vertical: true)
                    Text(kindLine)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                if let rendered, rendered != proposition.statement {
                    VStack(alignment: .leading, spacing: 8) {
                        SectionHeader("Reads As")
                        SectionCard {
                            Text(rendered)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }

                if !parts.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        SectionHeader(proposition.isRule ? "Rule Parts" : "Categorical Parts")
                        SectionCard {
                            ForEach(parts, id: \.label) { part in
                                LabeledContent(part.label, value: part.value)
                            }
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    SectionHeader("Concepts")
                    SectionCard {
                        conceptRow("Subject",
                                   concept: proposition.subjectConcept(in: modelContext),
                                   typedTerm: proposition.subjectTerm)
                        Divider()
                        conceptRow("Predicate",
                                   concept: proposition.predicateConcept(in: modelContext),
                                   typedTerm: proposition.predicateTerm)
                    }
                }
            }
            .padding()
        }
        .navigationTitle(proposition.kind.label)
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

    // A link to the concept when there is one; otherwise the typed term, or None.
    @ViewBuilder
    private func conceptRow(_ label: String, concept: Concept?, typedTerm: String) -> some View {
        if let concept {
            NavigationLink {
                ConceptMainView(concept: concept)
                    .environment(\.newConcept, newConcept)
            } label: {
                LabeledContent(label) {
                    HStack(spacing: 4) {
                        Text(concept.term)
                        Image(systemName: "chevron.right")
                            .font(.caption)
                            .accessibilityHidden(true)
                    }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        } else {
            LabeledContent(label, value: typedTerm.isEmpty ? "None" : typedTerm)
        }
    }
}
