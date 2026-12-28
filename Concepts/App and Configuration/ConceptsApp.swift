//
//  ConceptsApp.swift
//  Concepts
//

import SwiftUI
import SwiftData

@main
struct ConceptsApp: App {
    let container: ModelContainer = {
        let schema = Schema(versionedSchema: ConceptsSchemaV2.self)
        let config = ModelConfiguration(
            schema: schema,
            cloudKitDatabase: .private("iCloud.marshallwalker.Concepts")
        )
        do {
            return try ModelContainer(
                for: schema,
                migrationPlan: ConceptsMigrationPlan.self,
                configurations: config
            )
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .task { await ConceptMatcher.prepareLemmas() }
        }
        .modelContainer(container)
    }
}
