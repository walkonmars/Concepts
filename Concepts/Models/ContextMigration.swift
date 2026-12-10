//
//  ContextMigration.swift
//  Concepts
//

import Foundation
import SwiftData

enum ContextMigration {
    // Links every concept that has no ConceptContext yet to one matching its
    // context text, creating the ConceptContext if needed.
    // Safe to run on every launch: once everything is linked, it does nothing.
    @MainActor
    static func linkConceptsToContexts(in modelContext: ModelContext) {
        let allConcepts = (try? modelContext.fetch(FetchDescriptor<Concept>())) ?? []
        let unlinked = allConcepts.filter { $0.conceptContext == nil }
        guard !unlinked.isEmpty else { return }

        // Contexts that already exist, looked up by lowercased name.
        let existing = (try? modelContext.fetch(FetchDescriptor<ConceptContext>())) ?? []
        var byName: [String: ConceptContext] = [:]
        for item in existing {
            byName[item.name.lowercased()] = item
        }

        for concept in unlinked {
            let name = Concept.cleanContext(concept.context)
            let key = name.lowercased()
            if let found = byName[key] {
                concept.conceptContext = found
            } else {
                let newContext = ConceptContext(name: name)
                modelContext.insert(newContext)
                byName[key] = newContext
                concept.conceptContext = newContext
            }
        }

        try? modelContext.save()
        print("ContextMigration: linked \(unlinked.count) concepts. Contexts: \(byName.keys.sorted())")
    }
}
