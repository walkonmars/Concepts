//
//  PropositionEnums.swift
//  Concepts
//

import Foundation

// Where a proposition sits in the kind-of hierarchy.
nonisolated enum PropositionKind: String, Codable, CaseIterable, Identifiable {
    case proposition     // a proposition that is not a generalization
    case generalization  // a generalization that is neither a principle nor a rule
    case principle
    case standard        // a kind of principle
    case rule

    var id: String { rawValue }

    var label: String {
        switch self {
        case .proposition: "Proposition"
        case .generalization: "Generalization"
        case .principle: "Principle"
        case .standard: "Standard"
        case .rule: "Rule"
        }
    }
}

// What a rule does to its action. There is no "may": a permission is not a rule in itself.
nonisolated enum Modal: String, Codable, CaseIterable, Identifiable {
    case must      // requires, so the rule is a requirement
    case mustNot   // forbids, so the rule is a prohibition

    var id: String { rawValue }
    var label: String { self == .must ? "Must" : "Must not" }
}

// The kind of skill rule (Notion's "Kind"). Named RuleKind so it can't be confused with PropositionKind.
nonisolated enum RuleKind: String, Codable, CaseIterable, Identifiable {
    case masteryCriterion
    case grading
    case sequencing
    case exerciseDesign

    var id: String { rawValue }
}

// Whether a rule is still followed.
nonisolated enum RuleStatus: String, Codable, CaseIterable, Identifiable {
    case inForce
    case retired

    var id: String { rawValue }
}

// A categorical proposition's quantity: about all of the subject, or only some.
nonisolated enum Quantity: String, Codable {
    case universal
    case particular
}

// A categorical proposition's quality: affirms or denies.
nonisolated enum Quality: String, Codable {
    case affirmative
    case negative
}
