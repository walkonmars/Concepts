//
//  Proposition.swift
//  Concepts
//

import Foundation
import SwiftData

@Model
final class Proposition {
    var id: UUID = UUID()

    // The wording as written, e.g. "All propositions are made of two or more concepts."
    var statement: String = ""
    var kindRaw: String = PropositionKind.proposition.rawValue

    // Categorical parts. Required for generalizations, principles, and standards.
    var quantifier: String = ""             // "All", "No", "Some", "Every", "Each", ...
    var subjectTerm: String = ""
    var copula: String = ""                 // "are" or "are not"
    var predicateTerm: String = ""

    // Rule parts (rules only). The quantifier is shared with the categorical parts.
    var agent: String = ""
    var situation: String = ""
    var modalRaw: String = ""               // "" when not a rule; otherwise a Modal raw value
    var action: String = ""

    // Rule details, all optional.
    var ruleKindRaw: String = ""
    var reason: String = ""
    var source: String = ""
    var adoptedAt: Date? = nil
    var statusRaw: String = RuleStatus.inForce.rawValue

    var createdAt: Date = Date()
    var modifiedAt: Date = Date()

    // MARK: Concepts this proposition is made of
    // Stored IDs of the linked concepts (Concept.id), not relationships, so
    // Concept needs no inverse and stays exactly as it is.
    // nil when a term is a phrase with no single concept ("two or more concepts").
    var subjectConceptID: UUID? = nil
    var predicateConceptID: UUID? = nil

    // MARK: A rule applies a principle
    // Both sides are optional arrays with defaults, as CloudKit requires.
    @Relationship(deleteRule: .nullify, inverse: \Proposition.appliedByRules)
    var appliedPrinciples: [Proposition]? = []
    var appliedByRules: [Proposition]? = []

    init(statement: String, kind: PropositionKind = .proposition) {
        self.id = UUID()
        self.statement = statement
        self.kindRaw = kind.rawValue
        self.createdAt = .now
        self.modifiedAt = .now
    }
}

extension Proposition {
    // The friendly way to read and set the stored raw values.
    var kind: PropositionKind {
        get { PropositionKind(rawValue: kindRaw) ?? .proposition }
        set { kindRaw = newValue.rawValue }
    }

    var modal: Modal? {
        get { Modal(rawValue: modalRaw) }
        set { modalRaw = newValue?.rawValue ?? "" }
    }

    var ruleKind: RuleKind? {
        get { RuleKind(rawValue: ruleKindRaw) }
        set { ruleKindRaw = newValue?.rawValue ?? "" }
    }

    var status: RuleStatus {
        get { RuleStatus(rawValue: statusRaw) ?? .inForce }
        set { statusRaw = newValue.rawValue }
    }

    var isRule: Bool { kind == .rule }

    // A generalization and every kind under it.
    var isGeneralization: Bool { kind != .proposition }

    // Requirement or prohibition, worked out from the modal.
    var ruleForm: String? {
        guard isRule, let modal else { return nil }
        return modal == .must ? "Requirement" : "Prohibition"
    }

    // The concept for a stored ID, or nil if there's no ID or that concept was deleted.
    func concept(for storedID: UUID?, in context: ModelContext) -> Concept? {
        guard let storedID else { return nil }
        var descriptor = FetchDescriptor<Concept>(
            predicate: #Predicate<Concept> { $0.id == storedID }
        )
        descriptor.fetchLimit = 1
        return (try? context.fetch(descriptor))?.first
    }

    func subjectConcept(in context: ModelContext) -> Concept? {
        concept(for: subjectConceptID, in: context)
    }

    func predicateConcept(in context: ModelContext) -> Concept? {
        concept(for: predicateConceptID, in: context)
    }
}
