//
//  Concept.swift
//  Concepts
//
//  Created by Marshall Walker on 11/11/26.
//

import Foundation
import SwiftData

// Phase 3 Complete

@Model
final class Concept {
    var id: UUID
    var term: String
    var context: String
    var definitionText: String
    var differentia: String
    var genus: String
    var notes: String
    var createdAt: Date
    var modifiedAt: Date
    var archivedAt: Date?
    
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
