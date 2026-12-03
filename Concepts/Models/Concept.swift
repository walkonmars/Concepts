//
//  Concept.swift
//  Concepts
//

import Foundation
import SwiftData

@Model
final class Concept {
    #Unique<Concept>([\.term, \.context])

    var id: UUID = UUID()
    var term: String = ""
    var context: String = "General"
    var createdAt: Date = Date()
    var modifiedAt: Date = Date()
    var archivedAt: Date? = nil

    @Relationship(deleteRule: .cascade, inverse: \ConceptExample.concept)
    var conceptExamples: [ConceptExample]? = []

    @Relationship(deleteRule: .cascade, inverse: \Definition.concept)
    var definitions: [Definition]? = []

    init(term: String, context: String = "General") {
        self.id = UUID()
        self.term = term
        self.context = context
        self.createdAt = .now
        self.modifiedAt = .now
        self.archivedAt = nil
    }
}
