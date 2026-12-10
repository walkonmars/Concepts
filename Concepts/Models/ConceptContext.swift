//
//  ConceptContext.swift
//  Concepts
//

import Foundation
import SwiftData

@Model
final class ConceptContext {
    var id: UUID = UUID()
    var name: String = "General"
    var createdAt: Date = Date()

    // The broader context this one sits inside (Swift inside Programming).
    // Nil means it's a top-level context.
    @Relationship(deleteRule: .nullify, inverse: \ConceptContext.children)
    var parent: ConceptContext? = nil

    // Contexts nested directly inside this one. SwiftData fills this in.
    var children: [ConceptContext]? = []

    // Concepts that belong to this context.
    @Relationship(deleteRule: .nullify, inverse: \Concept.conceptContext)
    var concepts: [Concept]? = []

    init(name: String, parent: ConceptContext? = nil) {
        self.id = UUID()
        self.name = name
        self.parent = parent
        self.createdAt = .now
    }
}

extension ConceptContext {
    // Returns the context with this name (ignoring case), creating it if needed.
    @MainActor
    static func findOrCreate(named rawName: String, in modelContext: ModelContext) -> ConceptContext {
        let name = Concept.cleanContext(rawName)
        let all = (try? modelContext.fetch(FetchDescriptor<ConceptContext>())) ?? []
        if let found = all.first(where: { $0.name.lowercased() == name.lowercased() }) {
            return found
        }
        let newContext = ConceptContext(name: name)
        modelContext.insert(newContext)
        return newContext
    }
}
