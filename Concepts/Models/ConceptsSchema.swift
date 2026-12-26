//
//  ConceptsSchema.swift
//  Concepts
//

import Foundation
import SwiftData

// The schema before propositions. It lists the six original models
// unchanged; never edit this list.
nonisolated enum ConceptsSchemaV1: VersionedSchema {
    static let versionIdentifier = Schema.Version(1, 0, 0)

    static var models: [any PersistentModel.Type] {
        [Concept.self, Definition.self, Example.self, ConceptExample.self,
         ConceptContext.self, Tag.self]
    }
}

// V1 plus the new Proposition model. Every existing model is unchanged.
nonisolated enum ConceptsSchemaV2: VersionedSchema {
    static let versionIdentifier = Schema.Version(2, 0, 0)

    static var models: [any PersistentModel.Type] {
        [Concept.self, Definition.self, Example.self, ConceptExample.self,
         ConceptContext.self, Tag.self, Proposition.self]
    }
}

// Every schema version in order, and how to move between them.
nonisolated enum ConceptsMigrationPlan: SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] {
        [ConceptsSchemaV1.self, ConceptsSchemaV2.self]
    }

    static var stages: [MigrationStage] {
        [.lightweight(fromVersion: ConceptsSchemaV1.self, toVersion: ConceptsSchemaV2.self)]
    }
}
