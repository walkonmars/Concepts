//
//  PropositionValidation.swift
//  Concepts
//

import Foundation

// Everything that can stop a proposition from being saved, each with a plain sentence.
nonisolated enum PropositionProblem: Equatable {
    case emptyStatement
    case missingCategoricalPart(String)
    case notUniversal
    case badCopula
    case doubleNegation
    case missingRulePart(String)
    case modalNotAllowed
    case ruleFieldsOnNonRule
    case appliesLinkNotFromRule
    case appliesLinkNotToPrinciple
    case appliesLinkToSelf

    var message: String {
        switch self {
        case .emptyStatement:
            "Write the statement."
        case .missingCategoricalPart(let part):
            "Add the \(part)."
        case .notUniversal:
            "A generalization must be about every member, so use All, Every, Each, or No."
        case .badCopula:
            "Use \u{201C}are,\u{201D} \u{201C}are not,\u{201D} \u{201C}is,\u{201D} or \u{201C}is not\u{201D} as the copula."
        case .doubleNegation:
            "Deny only once: \u{201C}No\u{201D} already makes it negative, so use \u{201C}are\u{201D} or \u{201C}is.\u{201D}"
        case .missingRulePart(let part):
            "Add the rule\u{2019}s \(part)."
        case .modalNotAllowed:
            "A rule must say \u{201C}must\u{201D} or \u{201C}must not.\u{201D}"
        case .ruleFieldsOnNonRule:
            "Only a rule has an agent, situation, modal, action, or rule kind."
        case .appliesLinkNotFromRule:
            "Only a rule can apply a principle."
        case .appliesLinkNotToPrinciple:
            "A rule can apply only a principle or a standard."
        case .appliesLinkToSelf:
            "A proposition can\u{2019}t apply itself."
        }
    }
}

extension Proposition {
    // The first problem that stops this proposition from being saved, or nil if it's valid.
    func validationProblem() -> PropositionProblem? {
        if statement.cleaned.isEmpty { return .emptyStatement }

        switch kind {
        case .generalization, .principle, .standard:
            let parts = [("quantifier", quantifier), ("subject term", subjectTerm),
                         ("copula", copula), ("predicate term", predicateTerm)]
            for (name, value) in parts where value.cleaned.isEmpty {
                return .missingCategoricalPart(name)
            }
            if quantity != .universal { return .notUniversal }

        case .rule:
            let parts = [("quantifier", quantifier), ("agent", agent), ("situation", situation)]
            for (name, value) in parts where value.cleaned.isEmpty {
                return .missingRulePart(name)
            }
            if modalRaw.isEmpty { return .missingRulePart("modal") }
            if modal == nil { return .modalNotAllowed }
            if action.cleaned.isEmpty { return .missingRulePart("action") }
            if quantity != .universal { return .notUniversal }

        case .proposition:
            break
        }

        if let problem = copulaProblem() { return problem }

        if !isRule {
            let ruleFields = [modalRaw, agent, situation, action, ruleKindRaw]
            if ruleFields.contains(where: { !$0.cleaned.isEmpty }) { return .ruleFieldsOnNonRule }
        }

        let principles = appliedPrinciples ?? []
        if !principles.isEmpty {
            if !isRule { return .appliesLinkNotFromRule }
            if principles.contains(where: { $0 === self }) { return .appliesLinkToSelf }
            if principles.contains(where: { $0.kind != .principle && $0.kind != .standard }) {
                return .appliesLinkNotToPrinciple
            }
        }

        return nil
    }

    // Checks the copula whenever one is filled in, for any kind.
    private func copulaProblem() -> PropositionProblem? {
        let c = copula.cleaned.lowercased()
        guard !c.isEmpty else { return nil }

        let isNegative = Categorical.negativeCopulas.contains(c)
        guard isNegative || Categorical.affirmativeCopulas.contains(c) else { return .badCopula }

        if quantifier.cleaned.lowercased() == "no" && isNegative { return .doubleNegation }
        return nil
    }
}

private extension String {
    // Trimmed, with inner spaces collapsed, so "are   not " reads as "are not".
    var cleaned: String {
        components(separatedBy: .whitespacesAndNewlines)
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }
}
