//
//  Example.swift
//  Concepts
//
//  Created by Marshall Walker on 11/20/26.
//

import Foundation
import SwiftData

nonisolated enum ExampleContent: Codable, Hashable {
    case text(body: String)
    case code(body: String)
    case image(imageName: String)
}

@Model
final class Example {
    var id: UUID = UUID()
    var descriptionText: String = ""
    var content: ExampleContent?

    @Relationship(deleteRule: .cascade, inverse: \ConceptExample.example)
    var conceptLinks: [ConceptExample]? = []

    init(descriptionText: String, content: ExampleContent) {
        self.id = UUID()
        self.descriptionText = descriptionText
        self.content = content
    }
}
