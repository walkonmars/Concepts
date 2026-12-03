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
    var isStable: Bool = false
    var createdAt: Date = Date()
    var modifiedAt: Date = Date()

    var concept: Concept?

    init(text: String, concept: Concept, isStable: Bool = false) {
        self.id = UUID()
        self.text = text
        self.concept = concept
        self.isStable = isStable
        self.createdAt = .now
        self.modifiedAt = .now
    }
}
