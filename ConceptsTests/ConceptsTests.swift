//
//  ConceptsTests.swift
//  ConceptsTests
//
//  Created by Marshall Walker on 11/11/26.
//

import Testing
@testable import Concepts

struct ConceptsTests {

    @Test func testNormalization() async throws {
        let concept = Concept(term: "  SwiftUI  ", context: "  Apple  ")
        
        #expect(concept.normalizedTerm == "swiftui")
        #expect(concept.normalizedContext == "apple")
    }
    
    @Test func testDevelopmentStages() async throws {
        let concept = Concept(term: "Test", context: "Test")
        
        // Initially should be captured
        #expect(concept.developmentStage == .captured)
        
        // Add definition
        concept.definitionText = "A test concept"
        #expect(concept.developmentStage == .defined)
        
        // Add classification
        concept.genus = "Idea"
        concept.differentia = "Used for testing"
        #expect(concept.developmentStage == .classified)
    }
}

