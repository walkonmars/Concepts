//
//  ConceptSort.swift
//  Concepts
//

import Foundation

// The ways the concept list can be ordered.
enum ConceptSort: String, CaseIterable, Identifiable {
    case newest
    case oldest
    case nameAscending
    case nameDescending

    var id: Self { self }

    // The label shown in the sort menu.
    var title: String {
        switch self {
        case .newest: "Newest"
        case .oldest: "Oldest"
        case .nameAscending: "Name A–Z"
        case .nameDescending: "Name Z–A"
        }
    }

    // True when `first` belongs above `second` in the list.
    func areInOrder(_ first: Concept, _ second: Concept) -> Bool {
        switch self {
        case .newest:
            first.createdAt > second.createdAt
        case .oldest:
            first.createdAt < second.createdAt
        case .nameAscending:
            first.term.localizedStandardCompare(second.term) == .orderedAscending
        case .nameDescending:
            first.term.localizedStandardCompare(second.term) == .orderedDescending
        }
    }
}
