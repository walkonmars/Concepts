//
//  ConceptsApp.swift
//  Concepts
//

import SwiftUI
import SwiftData

@main
struct ConceptsApp: App {
    let container: ModelContainer = {
        let schema = Schema([Concept.self, Definition.self, Example.self, ConceptExample.self, ConceptContext.self])
        let config = ModelConfiguration(schema: schema, cloudKitDatabase: .none)
        do {
            let container = try ModelContainer(for: schema, configurations: config)
            ContextMigration.linkConceptsToContexts(in: container.mainContext)
            return container
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(container)
    }
}
