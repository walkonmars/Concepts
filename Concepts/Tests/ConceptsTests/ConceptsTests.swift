//
//  ConceptsTests.swift
//  ConceptsTests
//

import Foundation
import Testing
import SwiftData
import NaturalLanguage
@testable import Concepts

@MainActor
struct ConceptsTests {

    // A fresh, throwaway database for each test, kept in memory only.
    func makeContext() throws -> ModelContext {
        let schema = Schema(versionedSchema: ConceptsSchemaV2.self)
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true, cloudKitDatabase: .none)
        let container = try ModelContainer(for: schema, migrationPlan: ConceptsMigrationPlan.self, configurations: config)
        return ModelContext(container)
    }

    @Test func normalization() {
        let programming = ConceptContext(name: "  Programming ")
        let concept = Concept(term: "  String   Literal ", conceptContext: programming)
        #expect(concept.normalizedTerm == "string literal")
        #expect(concept.normalizedContext == "programming")
    }

    @Test func contextDefaultsToGeneral() {
        let concept = Concept(term: "Token")
        #expect(concept.contextName == "General")
    }

    @Test func cleanContextCapitalizesEachWord() {
        #expect(Concept.cleanContext("physics") == "Physics")
        #expect(Concept.cleanContext("  computer   science ") == "Computer Science")
        #expect(Concept.cleanContext("SwiftUI") == "SwiftUI")
        #expect(Concept.cleanContext("   ") == "General")
    }

    @Test func newDefinitionBecomesTheOnlyStableOne() throws {
        let context = try makeContext()
        let concept = Concept(term: "Token")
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
        let concept = Concept(term: "Statement")
        context.insert(concept)

        let first = concept.addDefinition("A", makeStable: true, in: context)
        _ = concept.addDefinition("B", makeStable: true, in: context)
        concept.setStable(first)

        #expect(concept.stableDefinition === first)
        #expect((concept.definitions ?? []).filter(\.isStable).count == 1)
    }

    @Test func definitionTextComesFromDefinition() throws {
        let context = try makeContext()
        let concept = Concept(term: "Literal")
        context.insert(concept)

        #expect(concept.stableDefinition == nil)
        concept.addDefinition("A value written directly in code", makeStable: true, in: context)
        #expect(concept.stableDefinition?.text == "A value written directly in code")
    }

    
    // MARK: - Context & Hierarchy

    @Test func contextFindOrCreateReusesCaseInsensitively() throws {
        let context = try makeContext()
        let first = ConceptContext.findOrCreate(named: "swift", in: context)
        let second = ConceptContext.findOrCreate(named: "  SWIFT ", in: context)
        try context.save()

        #expect(first === second)
        #expect(first.name == "Swift")
        #expect(try context.fetchCount(FetchDescriptor<ConceptContext>()) == 1)
    }

    @Test func contextParentLoopIsBlocked() throws {
        let context = try makeContext()
        let programming = ConceptContext(name: "Programming")
        let swift = ConceptContext(name: "Swift", parent: programming)
        context.insert(programming)
        context.insert(swift)

        #expect(programming.parentProblem(with: programming) != nil)
        #expect(programming.parentProblem(with: swift) != nil)
        #expect(swift.parentProblem(with: programming) == nil)
        #expect(swift.selfAndAncestors == [swift, programming])
    }

    @Test func canLinkAllowsSameAndAncestorContextsOnly() throws {
        let context = try makeContext()
        let programming = ConceptContext.findOrCreate(named: "Programming", in: context)
        let swift = ConceptContext.findOrCreate(named: "Swift", in: context)
        swift.parent = programming

        let construct = Concept(term: "Construct")
        let valueType = Concept(term: "Value Type")
        let structure = Concept(term: "Structure")
        let force = Concept(term: "Force")
        for item in [construct, valueType, structure, force] { context.insert(item) }

        construct.moveToContext(named: "Programming", in: context)
        valueType.moveToContext(named: "Swift", in: context)
        structure.moveToContext(named: "Swift", in: context)
        force.moveToContext(named: "Physics", in: context)

        #expect(structure.canLink(to: valueType))    // same context
        #expect(structure.canLink(to: construct))    // upward to parent context
        #expect(!construct.canLink(to: structure))   // downward not allowed
        #expect(!structure.canLink(to: force))       // sideways not allowed
    }

    @Test func genusLoopIsBlocked() throws {
        let context = try makeContext()
        let animal = Concept(term: "Animal")
        let mammal = Concept(term: "Mammal")
        let man = Concept(term: "Man")
        for item in [animal, mammal, man] { context.insert(item) }

        mammal.setGenus(animal)
        man.setGenus(mammal)

        #expect(man.genusProblem(with: man) != nil)
        #expect(animal.genusProblem(with: man) != nil)
        #expect(man.genusProblem(with: animal) == nil)
    }

    @Test func constituentLoopIsBlockedAndToggleWorks() throws {
        let context = try makeContext()
        let statement = Concept(term: "Statement")
        let expression = Concept(term: "Expression")
        let token = Concept(term: "Token")
        for item in [statement, expression, token] { context.insert(item) }

        statement.toggleConstituent(expression)
        expression.toggleConstituent(token)

        #expect(token.constituentProblem(with: token) != nil)
        #expect(token.constituentProblem(with: statement) != nil)
        #expect(statement.constituentProblem(with: token) == nil)

        // Toggling again removes it.
        statement.toggleConstituent(expression)
        #expect((statement.constituents ?? []).isEmpty)
    }

    @Test func ladderToTopAndInsertBetween() throws {
        let context = try makeContext()
        let animal = Concept(term: "Animal")
        let mammal = Concept(term: "Mammal")
        let man = Concept(term: "Man")
        for item in [animal, mammal, man] { context.insert(item) }

        man.setGenus(animal)
        #expect(man.ladderToTop == [animal, man])
        #expect(animal.insertProblem(between: animal, and: man) != nil)
        #expect(mammal.insertProblem(between: animal, and: man) == nil)

        Concept.insert(mammal, between: animal, and: man)
        #expect(man.ladderToTop == [animal, mammal, man])
        #expect(man.genus == mammal)
        #expect(mammal.genus == animal)
    }
    
    // MARK: - Propositions

    // A plan that knows only V1, for building an "old" store in the migration test.
    nonisolated enum V1OnlyPlan: SchemaMigrationPlan {
        static var schemas: [any VersionedSchema.Type] { [ConceptsSchemaV1.self] }
        static var stages: [MigrationStage] { [] }
    }

    // MARK: Migration

    @Test func migrationPlanOpensInMemory() throws {
        let context = try makeContext()
        context.insert(Concept(term: "Proposition"))
        context.insert(Proposition(statement: "All propositions are made of concepts."))
        try context.save()
        #expect(try context.fetch(FetchDescriptor<Concept>()).count == 1)
        #expect(try context.fetch(FetchDescriptor<Proposition>()).count == 1)
    }

    @Test func existingDataSurvivesMigration() throws {
        let url = URL.temporaryDirectory.appending(path: "migration-\(UUID().uuidString).store")
        defer { try? FileManager.default.removeItem(at: url) }
        let conceptID: UUID

        // Build a V1 store on disk with a concept and its stable definition.
        do {
            let schemaV1 = Schema(versionedSchema: ConceptsSchemaV1.self)
            let config = ModelConfiguration(schema: schemaV1, url: url, cloudKitDatabase: .none)
            let container = try ModelContainer(for: schemaV1, migrationPlan: V1OnlyPlan.self, configurations: config)
            let context = ModelContext(container)
            let concept = Concept(term: "Proposition")
            context.insert(concept)
            context.insert(Definition(text: "A conceptual identification.", concept: concept, isStable: true))
            try context.save()
            conceptID = concept.id
        }

        // Reopen the same file as V2 through the full plan.
        let schemaV2 = Schema(versionedSchema: ConceptsSchemaV2.self)
        let config = ModelConfiguration(schema: schemaV2, url: url, cloudKitDatabase: .none)
        let container = try ModelContainer(for: schemaV2, migrationPlan: ConceptsMigrationPlan.self, configurations: config)
        let context = ModelContext(container)

        let concepts = try context.fetch(FetchDescriptor<Concept>())
        #expect(concepts.count == 1)
        #expect(concepts.first?.id == conceptID)
        #expect(concepts.first?.stableDefinition?.text == "A conceptual identification.")

        context.insert(Proposition(statement: "All propositions are made of concepts."))
        try context.save()
        #expect(try context.fetch(FetchDescriptor<Proposition>()).count == 1)
    }

    @Test func v2OnlyAddsProposition() {
        let v1 = Set(Schema(versionedSchema: ConceptsSchemaV1.self).entities.map(\.name))
        let v2 = Set(Schema(versionedSchema: ConceptsSchemaV2.self).entities.map(\.name))
        #expect(v1.isSubset(of: v2))
        #expect(v2.subtracting(v1) == ["Proposition"])
    }

    // MARK: Model

    @Test func newPropositionKeepsItsStatement() {
        let p = Proposition(statement: "Gracie is a cat.")
        #expect(p.statement == "Gracie is a cat.")
        #expect(p.createdAt == p.modifiedAt || p.createdAt <= p.modifiedAt)
    }

    @Test func deletingPropositionKeepsConcepts() throws {
        let context = try makeContext()
        let p = Proposition(statement: "All men are mortal.")
        context.insert(Concept(term: "Man"))
        context.insert(p)
        try context.save()

        context.delete(p)
        try context.save()
        #expect(try context.fetch(FetchDescriptor<Concept>()).count == 1)
    }

    // MARK: Fallback forms

    @Test func fallbackFindsIrregularAndRegularPlurals() {
        #expect(ConceptMatcher.forms(of: "men", language: .english).contains("man"))
        #expect(ConceptMatcher.forms(of: "legs", language: .english).contains("leg"))
        #expect(ConceptMatcher.forms(of: "cities", language: .english).contains("city"))
    }

    @Test func fallbackIsEnglishOnly() {
        #expect(ConceptMatcher.forms(of: "legs", language: .french) == ["legs"])
    }
    // MARK: Concept matcher

    @Test func lemmasUseDictionaryForm() async {
        await ConceptMatcher.prepareLemmas(for: .english)
        let words = ConceptMatcher.lemmas(of: "All men are mortal.", language: .english)
        #expect(words.contains("man"), "Lemmas: \(words)")
    }

    @Test func matcherFindsMentionedConcepts() async {
        await ConceptMatcher.prepareLemmas(for: .english)
        let man = Concept(term: "Man")
        let mortal = Concept(term: "Mortal")
        let cat = Concept(term: "Cat")
        let found = ConceptMatcher.concepts(mentionedIn: "All men are mortal.", from: [man, mortal, cat])
        #expect(found.map(\.term) == ["Man", "Mortal"])
    }

    @Test func matcherNeedsWholeWords() {
        let man = Concept(term: "Man")
        #expect(ConceptMatcher.concepts(mentionedIn: "Manage your time.", from: [man]).isEmpty)
    }

    @Test func matcherFindsMultiWordTerms() {
        let literal = Concept(term: "String Literal")
        let found = ConceptMatcher.concepts(mentionedIn: "A string literal is a value.", from: [literal])
        #expect(found.count == 1)
    }
    
}
