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

    // A rule with all five parts, used by several tests.
    func driverRule() -> Proposition {
        let rule = Proposition(statement: "Every driver who faces a red light must stop before the line.", kind: .rule)
        rule.quantifier = "Every"
        rule.agent = "driver"
        rule.situation = "faces a red light"
        rule.modal = .must
        rule.action = "stop before the line"
        return rule
    }

    // A generalization with all four categorical parts filled in.
    func madeOfConcepts() -> Proposition {
        let p = Proposition(statement: "All propositions are made of two or more concepts.", kind: .generalization)
        p.quantifier = "All"
        p.subjectTerm = "propositions"
        p.copula = "are"
        p.predicateTerm = "made of two or more concepts"
        return p
    }

    // MARK: Migration

    @Test func migrationPlanOpensInMemory() throws {
        let context = try makeContext()
        context.insert(Concept(term: "Proposition"))
        context.insert(madeOfConcepts())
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

        let proposition = madeOfConcepts()
        proposition.subjectConceptID = conceptID
        context.insert(proposition)
        try context.save()
        #expect(proposition.subjectConcept(in: context)?.term == "Proposition")
    }

    @Test func v2OnlyAddsProposition() {
        let v1 = Set(Schema(versionedSchema: ConceptsSchemaV1.self).entities.map(\.name))
        let v2 = Set(Schema(versionedSchema: ConceptsSchemaV2.self).entities.map(\.name))
        #expect(v1.isSubset(of: v2))
        #expect(v2.subtracting(v1) == ["Proposition"])
    }

    // MARK: Model

    @Test func newPropositionDefaults() {
        let p = Proposition(statement: "Gracie is a cat.")
        #expect(p.kind == .proposition)
        #expect(p.status == .inForce)
        #expect(p.modal == nil)
        #expect(p.subjectConceptID == nil)
        #expect(p.predicateConceptID == nil)
        #expect((p.appliedPrinciples ?? []).isEmpty)
    }

    @Test func kindRawRoundTrip() {
        let p = Proposition(statement: "Gracie is a cat.")
        p.kind = .principle
        #expect(p.kindRaw == "principle")
        p.kindRaw = "somethingElse"
        #expect(p.kind == .proposition)
    }

    @Test func modalHasNoMay() {
        #expect(Modal.allCases == [.must, .mustNot])
    }

    @Test func ruleFormFromModal() {
        let rule = driverRule()
        #expect(rule.ruleForm == "Requirement")
        rule.modal = .mustNot
        #expect(rule.ruleForm == "Prohibition")
        #expect(madeOfConcepts().ruleForm == nil)
    }

    // MARK: Rendering

    @Test func ruleRendersFiveParts() {
        #expect(driverRule().renderedRule == "Every driver who faces a red light must stop before the line.")
    }

    @Test func prohibitionRendersMustNot() {
        let rule = driverRule()
        rule.modal = .mustNot
        rule.action = "cross the line"
        #expect(rule.renderedRule == "Every driver who faces a red light must not cross the line.")
    }

    @Test func categoricalRendersInUsersWords() {
        let p = madeOfConcepts()
        #expect(p.renderedCategorical == "All propositions are made of two or more concepts.")
        p.copula = ""
        #expect(p.renderedCategorical == nil)
    }

    // MARK: Quantity and quality

    @Test func everyAndEachAreUniversal() {
        #expect(Categorical.quantity(of: "Every") == .universal)
        #expect(Categorical.quantity(of: " each ") == .universal)
        #expect(Categorical.quantity(of: "Some") == .particular)
        #expect(Categorical.quantity(of: "Most") == nil)
    }

    @Test func qualityFromNegation() {
        #expect(Categorical.quality(quantifier: "All", copula: "are") == .affirmative)
        #expect(Categorical.quality(quantifier: "Every", copula: "is") == .affirmative)
        #expect(Categorical.quality(quantifier: "No", copula: "are") == .negative)
        #expect(Categorical.quality(quantifier: "Some", copula: "are  not") == .negative)
        #expect(Categorical.quality(quantifier: "No", copula: "are not") == nil)
    }

    // MARK: Validation

    @Test func plainPropositionNeedsOnlyStatement() {
        #expect(Proposition(statement: "Gracie is a cat.").validationProblem() == nil)
        #expect(Proposition(statement: "   ").validationProblem() == .emptyStatement)
    }

    @Test func generalizationNeedsAllParts() {
        #expect(madeOfConcepts().validationProblem() == nil)
        let p = madeOfConcepts()
        p.predicateTerm = ""
        #expect(p.validationProblem() == .missingCategoricalPart("predicate term"))
    }

    @Test func generalizationMustBeUniversal() {
        let p = madeOfConcepts()
        p.quantifier = "Some"
        #expect(p.validationProblem() == .notUniversal)
    }

    @Test func badCopulaAndDoubleNegation() {
        let bad = madeOfConcepts()
        bad.copula = "were"
        #expect(bad.validationProblem() == .badCopula)

        let twice = madeOfConcepts()
        twice.quantifier = "No"
        twice.copula = "are not"
        #expect(twice.validationProblem() == .doubleNegation)
    }

    @Test func ruleRequiresAllFiveParts() {
        #expect(driverRule().validationProblem() == nil)

        let noQuantifier = driverRule(); noQuantifier.quantifier = ""
        #expect(noQuantifier.validationProblem() == .missingRulePart("quantifier"))

        let noAgent = driverRule(); noAgent.agent = ""
        #expect(noAgent.validationProblem() == .missingRulePart("agent"))

        let noSituation = driverRule(); noSituation.situation = ""
        #expect(noSituation.validationProblem() == .missingRulePart("situation"))

        let noModal = driverRule(); noModal.modal = nil
        #expect(noModal.validationProblem() == .missingRulePart("modal"))

        let noAction = driverRule(); noAction.action = ""
        #expect(noAction.validationProblem() == .missingRulePart("action"))

        let may = driverRule(); may.modalRaw = "may"
        #expect(may.validationProblem() == .modalNotAllowed)
    }

    @Test func nonRuleHasNoRuleParts() {
        let principle = madeOfConcepts()
        principle.kind = .principle
        principle.modal = .must
        #expect(principle.validationProblem() == .ruleFieldsOnNonRule)
    }

    // MARK: Links to concepts

    @Test func storedIDResolvesConcept() throws {
        let context = try makeContext()
        let concept = Concept(term: "Proposition")
        let p = madeOfConcepts()
        context.insert(concept)
        context.insert(p)
        p.subjectConceptID = concept.id
        try context.save()
        #expect(p.subjectConcept(in: context) === concept)
        #expect(p.predicateConcept(in: context) == nil)
    }

    @Test func danglingIDTreatedAsMissing() throws {
        let context = try makeContext()
        let concept = Concept(term: "Proposition")
        let p = madeOfConcepts()
        context.insert(concept)
        context.insert(p)
        p.subjectConceptID = concept.id
        try context.save()

        let oldID = concept.id
        context.delete(concept)
        try context.save()

        #expect(p.subjectConceptID == oldID)
        #expect(p.subjectConcept(in: context) == nil)
        #expect(p.subjectTerm == "propositions")
    }

    @Test func deletingPropositionKeepsConcept() throws {
        let context = try makeContext()
        let concept = Concept(term: "Proposition")
        let p = madeOfConcepts()
        context.insert(concept)
        context.insert(p)
        p.subjectConceptID = concept.id
        try context.save()

        context.delete(p)
        try context.save()
        #expect(try context.fetch(FetchDescriptor<Concept>()).count == 1)
    }

    @Test func archivingConceptKeepsLink() throws {
        let context = try makeContext()
        let concept = Concept(term: "Proposition")
        let p = madeOfConcepts()
        context.insert(concept)
        context.insert(p)
        p.subjectConceptID = concept.id
        concept.archivedAt = .now
        try context.save()
        #expect(p.subjectConcept(in: context) === concept)
    }

    // MARK: Rule applies principle

    @Test func inverseMaintained() throws {
        let context = try makeContext()
        let rule = driverRule()
        let principle = madeOfConcepts()
        principle.kind = .principle
        context.insert(rule)
        context.insert(principle)
        rule.appliedPrinciples = [principle]
        try context.save()
        #expect(principle.appliedByRules?.contains { $0 === rule } == true)
        #expect(rule.validationProblem() == nil)
    }

    @Test func ruleAppliesOnlyPrinciples() throws {
        let context = try makeContext()
        let rule = driverRule()
        let generalization = madeOfConcepts()
        context.insert(rule)
        context.insert(generalization)
        rule.appliedPrinciples = [generalization]
        #expect(rule.validationProblem() == .appliesLinkNotToPrinciple)
    }

    @Test func onlyRulesApplyPrinciples() throws {
        let context = try makeContext()
        let generalization = madeOfConcepts()
        let principle = madeOfConcepts()
        principle.kind = .principle
        context.insert(generalization)
        context.insert(principle)
        generalization.appliedPrinciples = [principle]
        #expect(generalization.validationProblem() == .appliesLinkNotFromRule)
    }

    @Test func deletingPrincipleKeepsRule() throws {
        let context = try makeContext()
        let rule = driverRule()
        let principle = madeOfConcepts()
        principle.kind = .principle
        context.insert(rule)
        context.insert(principle)
        rule.appliedPrinciples = [principle]
        try context.save()

        context.delete(principle)
        try context.save()
        #expect((rule.appliedPrinciples ?? []).isEmpty)
        #expect(try context.fetch(FetchDescriptor<Proposition>()).count == 1)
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
