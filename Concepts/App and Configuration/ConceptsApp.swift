//
//  ConceptsApp.swift
//  Concepts
//

import SwiftUI
import SwiftData

@main
struct ConceptsApp: App {
    let container: ModelContainer = {
        let schema = Schema([Concept.self, Definition.self, Example.self, ConceptExample.self, ConceptContext.self, Tag.self])
        let config = ModelConfiguration(
            schema: schema,
            cloudKitDatabase: .private("iCloud.marshallwalker.Concepts")
        )
        do {
            let container = try ModelContainer(for: schema, configurations: config)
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
