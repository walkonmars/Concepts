//
//  ConceptMatcher.swift
//  Concepts
//

import Foundation
import NaturalLanguage

// Finds the concepts a sentence mentions by comparing dictionary forms (lemmas),
// so "men" in a statement matches the concept "Man".
enum ConceptMatcher {

    // The lowercased dictionary form of each word, in order.
    // A word the tagger doesn't know keeps its own lowercased spelling.
    static func lemmas(of text: String) -> [String] {
        let tagger = NLTagger(tagSchemes: [.lemma])
        tagger.string = text
        var result: [String] = []
        tagger.enumerateTags(
            in: text.startIndex..<text.endIndex,
            unit: .word,
            scheme: .lemma,
            options: [.omitPunctuation, .omitWhitespace]
        ) { tag, range in
            let word = tag?.rawValue ?? String(text[range])
            result.append(word.lowercased())
            return true
        }
        return result
    }

    // Every concept whose term appears in the statement as whole words, in order.
    static func concepts(mentionedIn statement: String, from concepts: [Concept]) -> [Concept] {
        let words = lemmas(of: statement)
        return concepts.filter { concept in
            let termWords = lemmas(of: concept.term)
            return !termWords.isEmpty && words.containsRun(termWords)
        }
    }
}

private extension Array where Element == String {
    // True when `part` appears in this array as neighboring elements, in order.
    func containsRun(_ part: [String]) -> Bool {
        guard part.count <= count else { return false }
        for start in 0...(count - part.count) where Array(self[start..<start + part.count]) == part {
            return true
        }
        return false
    }
}
