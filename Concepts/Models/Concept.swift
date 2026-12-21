// xcode: set sdk=iOS

//
//  Concept.swift
//  Concepts
//

import Foundation
import SwiftData

@Model
final class Concept {

    var id: UUID = UUID()
    var term: String = ""

    var createdAt: Date = Date()
    var modifiedAt: Date = Date()
    var archivedAt: Date? = nil

    @Relationship(deleteRule: .cascade, inverse: \ConceptExample.concept)
    var conceptExamples: [ConceptExample]? = []

    @Relationship(deleteRule: .cascade, inverse: \Definition.concept)
    var definitions: [Definition]? = []
    
    // MARK: Hierarchy links

    // The concept this one is a kind of. Nil means it's the top of its own ladder.
    @Relationship(deleteRule: .nullify, inverse: \Concept.species)
    var genus: Concept? = nil

    // Every concept that names this one as its genus. SwiftData fills this in.
    var species: [Concept]? = []

    // The units this concept is composed of (whole–constituents, not kind-of).
    @Relationship(deleteRule: .nullify, inverse: \Concept.wholes)
    var constituents: [Concept]? = []

    // Every concept that lists this one as a constituent. SwiftData fills this in.
    var wholes: [Concept]? = []
    
    // The context object this concept belongs to. Replaces the text field later.
    var conceptContext: ConceptContext? = nil

    // Cross-cutting labels. A concept can have many; Tag owns the relationship.
    var tags: [Tag]? = []

    init(term: String, conceptContext: ConceptContext? = nil) {
        self.id = UUID()
        self.term = term
        self.conceptContext = conceptContext
        self.createdAt = .now
        self.modifiedAt = .now
        self.archivedAt = nil
    }
}
