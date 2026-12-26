//
//  PropositionRendering.swift
//  Concepts
//

import Foundation

extension Proposition {
    // The rule sentence, using the Rule template:
    // "[Quantifier] [agent] who [situation] [must / must not] [action]."
    // nil unless this is a rule with a modal, an agent, and an action.
    var renderedRule: String? {
        guard isRule, let modal,
              !agent.trimmed.isEmpty, !action.trimmed.isEmpty else { return nil }
        let modalWord = modal == .must ? "must" : "must not"
        let situationPart = situation.trimmed.isEmpty ? "" : "who \(situation.trimmed)"
        return Self.sentence([quantifier, agent, situationPart, modalWord, action])
    }

    // The standard-form categorical statement, in the user's own words.
    // nil until all four parts are filled in.
    var renderedCategorical: String? {
        let parts = [quantifier, subjectTerm, copula, predicateTerm]
        guard parts.allSatisfy({ !$0.trimmed.isEmpty }) else { return nil }
        return Self.sentence(parts)
    }

    // What lists show: the statement as written, or a rendered form if it's blank.
    var displayText: String {
        if !statement.trimmed.isEmpty { return statement.trimmed }
        return renderedRule ?? renderedCategorical ?? "Untitled"
    }

    // Joins the non-empty parts with single spaces and ends with a period.
    private static func sentence(_ parts: [String]) -> String {
        let words = parts.map(\.trimmed).filter { !$0.isEmpty }.joined(separator: " ")
        return words.hasSuffix(".") ? words : words + "."
    }
}

private extension String {
    // The text without spaces or line breaks at either end.
    var trimmed: String { trimmingCharacters(in: .whitespacesAndNewlines) }
}
