//
//  ConceptExtensions.swift
//  Concepts
//
//  Created by Marshall Walker on 11/11/26.
//

import Foundation
import SwiftData

// Add this enum to represent the stages
enum DevelopmentStage: String {
    case captured = "Captured"
    case defined = "Defined"
    case classified = "Classified"
    case developed = "Developed"
}

extension Concept {
    // Computed property for the development stage
    var developmentStage: DevelopmentStage {
        if notes.isEmpty == false {
            return .developed
        } else if genus.isEmpty == false && differentia.isEmpty == false {
            return .classified
        } else if definitionText.isEmpty == false {
            return .defined
        } else {
            return .captured
        }
    }
    
    // Computed property for duplicate checking
    var normalizedTerm: String {
        term.trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()
            .components(separatedBy: .whitespacesAndNewlines)
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }
    
    var normalizedContext: String {
        context.trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()
            .components(separatedBy: .whitespacesAndNewlines)
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }
}

