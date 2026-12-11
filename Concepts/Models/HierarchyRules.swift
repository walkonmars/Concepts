//
//  HierarchyRules.swift
//  Concepts
//

import Foundation
import SwiftData

extension ConceptContext {
    // This context and every context it sits inside, nearest first.
    var selfAndAncestors: [ConceptContext] {
        var result: [ConceptContext] = []
        var current: ConceptContext? = self
        while let item = current, !result.contains(item) {
            result.append(item)
            current = item.parent
        }
        return result
    }
    
    // Why `candidate` can't be this context's parent, or nil if it can.
    func parentProblem(with candidate: ConceptContext) -> String? {
        if candidate == self {
            return "A context can't sit inside itself."
        }
        if candidate.selfAndAncestors.contains(self) {
            return "\(candidate.name) already sits inside \(name)."
        }
        return nil
    }
}

extension Concept {
    // True if `candidate` is in this concept's context or one it sits inside.
    // Links may point to the same context or upward, never sideways.
    func canLink(to candidate: Concept) -> Bool {
        guard let mine = conceptContext, let theirs = candidate.conceptContext else { return false }
        return mine.selfAndAncestors.contains(theirs)
    }

    // Why `candidate` can't be this concept's genus, or nil if it can.
    func genusProblem(with candidate: Concept) -> String? {
        if candidate == self {
            return "A concept can't be a kind of itself."
        }
        // Climb from the candidate up through its genus links.
        // Reaching this concept means the new link would close a loop.
        var visited: Set<PersistentIdentifier> = []
        var current: Concept? = candidate
        while let step = current, visited.insert(step.persistentModelID).inserted {
            if step == self {
                return "\(candidate.term) is already a kind of \(term)."
            }
            current = step.genus
        }
        return nil
    }

    // Sets this concept's genus, or clears it with nil.
    func setGenus(_ newGenus: Concept?) {
        genus = newGenus
        modifiedAt = .now
    }
    
    // Why `candidate` can't be a constituent of this concept, or nil if it can.
    func constituentProblem(with candidate: Concept) -> String? {
        if candidate == self {
            return "A concept can't be composed of itself."
        }
        // Walk from the candidate through its constituents.
        // Reaching this concept means the new link would close a loop.
        var visited: Set<PersistentIdentifier> = []
        var stack: [Concept] = [candidate]
        while let step = stack.popLast() {
            guard visited.insert(step.persistentModelID).inserted else { continue }
            if step == self {
                return "\(candidate.term) is already composed of \(term)."
            }
            stack.append(contentsOf: step.constituents ?? [])
        }
        return nil
    }

    // Adds or removes a constituent on this concept.
    func toggleConstituent(_ candidate: Concept) {
        var current = constituents ?? []
        if let index = current.firstIndex(of: candidate) {
            current.remove(at: index)
        } else {
            current.append(candidate)
        }
        constituents = current
        modifiedAt = .now
    }
    
    // The full chain from the top of this concept's ladder down to itself.
    var ladderToTop: [Concept] {
        var chain: [Concept] = []
        var visited: Set<PersistentIdentifier> = []
        var current: Concept? = self
        while let step = current, visited.insert(step.persistentModelID).inserted {
            chain.append(step)
            current = step.genus
        }
        return chain.reversed()
    }

    // Why this concept can't be inserted between `upper` and `lower`, or nil if it can.
    func insertProblem(between upper: Concept, and lower: Concept) -> String? {
        if self == upper || self == lower {
            return "Already one of these rungs."
        }
        if let lowerIssue = lower.genusProblem(with: self) {
            return lowerIssue
        }
        if let upperIssue = genusProblem(with: upper) {
            return upperIssue
        }
        return nil
    }

    // Splices `middle` between `upper` and `lower` (upper -> middle -> lower).
    static func insert(_ middle: Concept, between upper: Concept, and lower: Concept) {
        middle.setGenus(upper)
        lower.setGenus(middle)
    }
}

