//
//  ConceptExample.swift
//  Concepts
//
//  Created by Marshall Walker on 11/20/26.
//

import Foundation
import SwiftData

@Model
final class ConceptExample {
    var id: UUID = UUID()
    var order: Int = 0

    var concept: Concept?
    var example: Example?

    init(concept: Concept, example: Example, order: Int) {
        self.id = UUID()
        self.concept = concept
        self.example = example
        self.order = order
    }
}
