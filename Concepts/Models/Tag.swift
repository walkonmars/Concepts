//
//  Tag.swift
//  Concepts
//

import Foundation
import SwiftData

@Model
final class Tag {
    var id: UUID = UUID()
    var name: String = ""
    var createdAt: Date = Date()

    // Every concept wearing this tag. Deleting a tag only removes the label.
    @Relationship(deleteRule: .nullify, inverse: \Concept.tags)
    var concepts: [Concept]? = []

    init(name: String) {
        self.id = UUID()
        self.name = name
        self.createdAt = .now
    }
}

extension Tag {
    // Trims the ends and collapses extra spaces, keeping your capitalization.
    static func clean(_ raw: String) -> String {
        raw.components(separatedBy: .whitespacesAndNewlines)
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }

    // Returns the tag with this name (ignoring case), creating it if needed.
    // Returns nil for blank input so empty tags never get made.
    @MainActor
    static func findOrCreate(named rawName: String, in modelContext: ModelContext) -> Tag? {
        let name = clean(rawName)
        guard !name.isEmpty else { return nil }
        let all = (try? modelContext.fetch(FetchDescriptor<Tag>())) ?? []
        if let found = all.first(where: { $0.name.localizedCaseInsensitiveCompare(name) == .orderedSame }) {
            return found
        }
        let newTag = Tag(name: name)
        modelContext.insert(newTag)
        return newTag
    }
}
