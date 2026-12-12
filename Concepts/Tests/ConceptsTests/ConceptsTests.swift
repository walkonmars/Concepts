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
}
