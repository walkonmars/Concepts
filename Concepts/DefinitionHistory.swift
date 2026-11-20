//
//  DefinitionHistory.swift
//  Concepts
//
//  Created by Marshall Walker on 11/18/26.
//


import Foundation
import SwiftData

@Model
final class DefinitionHistory {
    var id: UUID = UUID()
    var definitionText: String = ""
    var justification: String = ""
    var timestamp: Date = Date()
    var concept: Concept?

    init(
        definitionText: String,
        justification: String,
        concept: Concept
    ) {
        self.id = UUID()
        self.definitionText = definitionText
        self.justification = justification
        self.timestamp = .now
        self.concept = concept
    }
}
