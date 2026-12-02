//
//  ConceptsApp.swift
//  Concepts
//
//  Created by Marshall Walker on 11/7/26.
//

import SwiftUI
import SwiftData

@main
struct ConceptsApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [Concept.self, Example.self, ConceptExample.self, DefinitionHistory.self])
    }
}
