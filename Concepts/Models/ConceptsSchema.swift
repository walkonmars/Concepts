//
//  ConceptsSchema.swift
//  Concepts
//

import Foundation
import SwiftData

// The schema exactly as it exists today. It lists the six current models
// unchanged; no model is edited in this step.
nonisolated enum ConceptsSchemaV1: VersionedSchema {
    static let versionIdentifier = Schema.Version(1, 0, 0)

    static var models: [any PersistentModel.Type] {
        [Concept.self, Definition.self, Example.self, ConceptExample.self,
         ConceptContext.self, Tag.self]
    }
}

// Every schema version in order, and how to move between them.
// Only V1 for now, so there are no stages yet.
nonisolated enum ConceptsMigrationPlan: SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] {
        [ConceptsSchemaV1.self]
    }

    static var stages: [MigrationStage] {
        []
    }
}
