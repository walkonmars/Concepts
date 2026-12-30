//
//  Proposition.swift
//  Concepts
//

import Foundation
import SwiftData

// A proposition is its statement. The concepts it mentions are found from the
// wording by ConceptMatcher, so no links are stored.
@Model
final class Proposition {
    var id: UUID = UUID()

    // The wording as written, e.g. "All men are mortal."
    var statement: String = ""

    var createdAt: Date = Date()
    var modifiedAt: Date = Date()

    // MARK: Retired fields
    // From the first design (kinds, categorical parts, rules). Nothing reads or
    // writes them anymore. They stay so existing data and the CloudKit schema
    // don't change. Removing them later means a new schema version.
    var kindRaw: String = "proposition"
    var quantifier: String = ""
    var subjectTerm: String = ""
    var copula: String = ""
    var predicateTerm: String = ""
    var agent: String = ""
    var situation: String = ""
    var modalRaw: String = ""
    var action: String = ""
    var ruleKindRaw: String = ""
    var reason: String = ""
    var source: String = ""
    var adoptedAt: Date? = nil
    var statusRaw: String = "inForce"
    var subjectConceptID: UUID? = nil
    var predicateConceptID: UUID? = nil

    @Relationship(deleteRule: .nullify, inverse: \Proposition.appliedByRules)
    var appliedPrinciples: [Proposition]? = []
    var appliedByRules: [Proposition]? = []

    init(statement: String) {
        self.id = UUID()
        self.statement = statement
        self.createdAt = .now
        self.modifiedAt = .now
    }
}
