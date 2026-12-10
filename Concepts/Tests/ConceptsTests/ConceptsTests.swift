//
//  ConceptsTests.swift
//  ConceptsTests
//

import Testing
import SwiftData
@testable import Concepts

@MainActor
struct ConceptsTests {

    // A fresh, throwaway database for each test, kept in memory only.
    func makeContext() throws -> ModelContext {
        let schema = Schema([Concept.self, Definition.self, Example.self, ConceptExample.self, ConceptContext.self])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true, cloudKitDatabase: .none)
        let container = try ModelContainer(for: schema, configurations: config)
        return ModelContext(container)
    }

    @Test func normalization() {
        let concept = Concept(term: "  String   Literal ", context: "  Programming ")
        #expect(concept.normalizedTerm == "string literal")
        #expect(concept.normalizedContext == "programming")
    }

    @Test func contextDefaultsToGeneral() {
        let concept = Concept(term: "Token")
        #expect(concept.context == "General")
    }

    @Test func cleanContextCapitalizesEachWord() {
        #expect(Concept.cleanContext("physics") == "Physics")
        #expect(Concept.cleanContext("  computer   science ") == "Computer Science")
        #expect(Concept.cleanContext("SwiftUI") == "SwiftUI")
        #expect(Concept.cleanContext("   ") == "General")
    }

    @Test func newDefinitionBecomesTheOnlyStableOne() throws {
        let context = try makeContext()
        let concept = Concept(term: "Token", context: "Programming")
        context.insert(concept)

        let first = concept.addDefinition("First wording", makeStable: true, in: context)
        let second = concept.addDefinition("Better wording", makeStable: true, in: context)

        #expect(concept.definitions?.count == 2)
        #expect(second.isStable)
        #expect(first.isStable == false)
        #expect((concept.definitions ?? []).filter(\.isStable).count == 1)
    }

    @Test func switchingStableKeepsExactlyOne() throws {
        let context = try makeContext()
        let concept = Concept(term: "Statement", context: "Programming")
        context.insert(concept)

        let first = concept.addDefinition("A", makeStable: true, in: context)
        _ = concept.addDefinition("B", makeStable: true, in: context)
        concept.setStable(first)

        #expect(concept.stableDefinition === first)
        #expect((concept.definitions ?? []).filter(\.isStable).count == 1)
    }

    @Test func definitionTextComesFromDefinition() throws {
        let context = try makeContext()
        let concept = Concept(term: "Literal", context: "Programming")
        context.insert(concept)

        #expect(concept.stableDefinition == nil)
        concept.addDefinition("A value written directly in code", makeStable: true, in: context)
        #expect(concept.stableDefinition?.text == "A value written directly in code")
    }

    @Test func sameTermAndContextIsStoredOnlyOnce() throws {
        let context = try makeContext()
        context.insert(Concept(term: "Token", context: "Programming"))
        context.insert(Concept(term: "Token", context: "Programming"))
        context.insert(Concept(term: "Token", context: "Physics"))
        try context.save()

        let count = try context.fetchCount(FetchDescriptor<Concept>())
        #expect(count == 2)
    }
}
