//
//  Definition.swift
//  Concepts
//

import Foundation
import SwiftData

@Model
final class Definition {
    var id: UUID = UUID()
    var text: String = ""
    var justification: String = ""
    var isStable: Bool = false
    var createdAt: Date = Date()
    var modifiedAt: Date = Date()

    var concept: Concept?

    // MARK: Version links

    // The version this one revised. Nil means it was written fresh, not as a revision.
    @Relationship(deleteRule: .nullify, inverse: \Definition.revisions)
    var revisedFrom: Definition? = nil

    // Versions that were revised from this one. SwiftData fills this in.
    var revisions: [Definition]? = []

    init(text: String, concept: Concept, isStable: Bool = false, justification: String = "", revisedFrom: Definition? = nil) {
        self.id = UUID()
        self.text = text
        self.justification = justification
        self.concept = concept
        self.revisedFrom = revisedFrom
        self.isStable = isStable
        self.createdAt = .now
        self.modifiedAt = .now
    }
}
