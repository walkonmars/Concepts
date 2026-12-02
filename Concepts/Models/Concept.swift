//
//  Concept.swift
//  Concepts
//
//  Created by Marshall Walker on 11/11/26.
//

import Foundation
import SwiftData

@Model
final class Concept {

    var id: UUID = UUID()
    var term: String = ""
    var context: String = ""
    var definitionText: String = ""
    var differentia: String = ""
    var genus: String = ""
    var notes: String = ""
    var createdAt: Date = Date()
    var modifiedAt: Date = Date()
    var archivedAt: Date? = nil

    @Relationship(deleteRule: .cascade, inverse: \ConceptExample.concept)
    var conceptExamples: [ConceptExample]? = []

    @Relationship(deleteRule: .cascade, inverse: \DefinitionHistory.concept)
    var history: [DefinitionHistory]? = []

    init(term: String, context: String) {
        self.id = UUID()
        self.term = term
        self.context = context
        self.definitionText = ""
        self.differentia = ""
        self.genus = ""
        self.notes = ""
        self.createdAt = .now
        self.modifiedAt = .now
        self.archivedAt = nil
    }
}
