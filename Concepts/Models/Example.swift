//
//  Example.swift
//  Concepts
//

import Foundation
import SwiftData

// The three basic kinds of example. Adding a fourth later means one new case here.
nonisolated enum ExampleKind: String, Codable, CaseIterable, Identifiable {
    case code
    case text
    case image

    var id: String { rawValue }
    var label: String { rawValue.capitalized }
}

@Model
final class Example {
    var id: UUID = UUID()
    var title: String = ""

    // Stored as plain text so SwiftData can sort and filter by it.
    var kindRaw: String = ExampleKind.code.rawValue

    // Code for .code, Markdown for .text, unused for .image.
    var bodyText: String = ""

    // Only used by .code.
    var language: String = "Swift"

    // Optional explanation shown under the example.
    var note: String = ""

    // Only used by .image. Kept outside the database file so big images stay fast.
    @Attribute(.externalStorage) var imageData: Data? = nil

    var createdAt: Date = Date()
    var modifiedAt: Date = Date()

    @Relationship(deleteRule: .cascade, inverse: \ConceptExample.example)
    var conceptLinks: [ConceptExample]? = []

    // The friendly way to read and set the kind in code.
    var kind: ExampleKind {
        get { ExampleKind(rawValue: kindRaw) ?? .code }
        set { kindRaw = newValue.rawValue }
    }

    init(title: String,
         kind: ExampleKind,
         bodyText: String = "",
         language: String = "Swift",
         note: String = "",
         imageData: Data? = nil) {
        self.id = UUID()
        self.title = title
        self.kindRaw = kind.rawValue
        self.bodyText = bodyText
        self.language = language
        self.note = note
        self.imageData = imageData
        self.createdAt = .now
        self.modifiedAt = .now
    }
}
