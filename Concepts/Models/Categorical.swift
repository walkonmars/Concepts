//
//  Categorical.swift
//  Concepts
//

import Foundation

// Reads the quantity and quality of a categorical proposition from its words.
nonisolated enum Categorical {
    static let universalQuantifiers: Set<String> = ["all", "no", "every", "each"]
    static let particularQuantifiers: Set<String> = ["some"]
    static let affirmativeCopulas: Set<String> = ["are", "is"]
    static let negativeCopulas: Set<String> = ["are not", "is not"]

    // Principle of Quantity: universal or particular, or nil if the quantifier isn't recognized.
    static func quantity(of quantifier: String) -> Quantity? {
        let q = normalized(quantifier)
        if universalQuantifiers.contains(q) { return .universal }
        if particularQuantifiers.contains(q) { return .particular }
        return nil
    }

    // Principle of Quality: affirmative or negative, or nil if the parts don't form one.
    static func quality(quantifier: String, copula: String) -> Quality? {
        let q = normalized(quantifier)
        let c = normalized(copula)
        guard quantity(of: q) != nil else { return nil }

        let copulaIsNegative = negativeCopulas.contains(c)
        guard copulaIsNegative || affirmativeCopulas.contains(c) else { return nil }

        // Principle of Single Negation: "No … are not" denies twice, so it's not standard form.
        if q == "no" && copulaIsNegative { return nil }

        return (q == "no" || copulaIsNegative) ? .negative : .affirmative
    }

    // Lowercased, trimmed, with inner spaces collapsed, so "Are  not " matches "are not".
    private static func normalized(_ text: String) -> String {
        text.lowercased()
            .components(separatedBy: .whitespacesAndNewlines)
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }
}

extension Proposition {
    var quantity: Quantity? { Categorical.quantity(of: quantifier) }
    var quality: Quality? { Categorical.quality(quantifier: quantifier, copula: copula) }
}
