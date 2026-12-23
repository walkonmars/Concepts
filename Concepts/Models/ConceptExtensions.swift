//
//  ConceptExtensions.swift
//  Concepts
//

import Foundation
import SwiftData

extension Concept {
    // The one authoritative definition, or nil if none is stable yet.
    var stableDefinition: Definition? {
        (definitions ?? []).first { $0.isStable }
    }

    // Every definition, newest edit first (for the Definitions Overview).
    var definitionsByRecent: [Definition] {
        (definitions ?? []).sorted { $0.modifiedAt > $1.modifiedAt }
    }

    // Adds a new definition. If makeStable is true, it becomes the stable one.
    // Pass revisedFrom when this definition is a revision of an earlier one.
    @discardableResult
    func addDefinition(_ text: String, makeStable: Bool, justification: String = "",
                       revisedFrom: Definition? = nil, in context: ModelContext) -> Definition {
        let definition = Definition(text: text, concept: self, justification: justification,revisedFrom: revisedFrom)
        context.insert(definition)
        if makeStable {
            setStable(definition)
        }
        modifiedAt = .now
        return definition
    }

    // The ONLY place isStable changes, so two can never be stable at once.
    func setStable(_ chosen: Definition) {
        for definition in definitions ?? [] {
            definition.isStable = (definition === chosen)
        }
        chosen.isStable = true
        chosen.modifiedAt = .now
        modifiedAt = .now
    }

    var normalizedTerm: String {
        term.trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()
            .components(separatedBy: .whitespacesAndNewlines)
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }

    var normalizedContext: String {
        contextName.trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()
            .components(separatedBy: .whitespacesAndNewlines)
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }
    
    // Cleans what the user typed before saving: trims spaces, collapses
    // double spaces, capitalizes the first letter of each word, and
    // returns "General" if left blank.
    static func cleanContext(_ raw: String) -> String {
        let words = raw.trimmingCharacters(in: .whitespacesAndNewlines)
            .components(separatedBy: .whitespacesAndNewlines)
            .filter { !$0.isEmpty }
            .map { $0.prefix(1).uppercased() + $0.dropFirst() }
        let cleaned = words.joined(separator: " ")
        return cleaned.isEmpty ? "General" : cleaned
    }
    
    // The context name to show. Reads the new model, and falls back to the
    // old text field only if a concept somehow isn't linked yet.
    // The context name to show.
    var contextName: String {
        conceptContext?.name ?? "General"
    }

    // Puts this concept in the named context, creating the context if needed.
    @MainActor func moveToContext(named rawName: String, in modelContext: ModelContext) {
        let target = ConceptContext.findOrCreate(named: rawName, in: modelContext)
        conceptContext = target
        modifiedAt = .now
    }
}
