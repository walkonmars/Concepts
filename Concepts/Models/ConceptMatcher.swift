//
//  ConceptMatcher.swift
//  Concepts
//

import Foundation
import NaturalLanguage

// Finds the concepts a sentence mentions by comparing dictionary forms (lemmas),
// so "men" in a statement matches the concept "Man".
enum ConceptMatcher {
    
    
    // Languages whose lemma data is confirmed on this device.
    private static var readyLanguages: Set<String> = []

    // Asks iOS to download the lemma data for a language if it's missing, waiting
    // at most `timeout`. Returns true when the data is ready. Without it every word
    // stays as written, so "men" won't match "Man". Some simulators never finish.
    @discardableResult
    static func prepareLemmas(
        for language: NLLanguage = NLLanguage(rawValue: Locale.current.language.languageCode?.identifier ?? "en"),
        timeout: Duration = .seconds(5)
    ) async -> Bool {
        let key = language.rawValue
        if readyLanguages.contains(key) { return true }

        Task {
            let result = try? await NLTagger.requestAssets(for: language, tagScheme: .lemma)
            if result == .available { readyLanguages.insert(key) }
        }

        let deadline = ContinuousClock.now + timeout
        while ContinuousClock.now < deadline {
            if readyLanguages.contains(key) { return true }
            try? await Task.sleep(for: .milliseconds(200))
        }
        return readyLanguages.contains(key)
    }

    // The statement's language, or English when it's too short to tell.
    static func language(of text: String) -> NLLanguage {
        NLLanguageRecognizer.dominantLanguage(for: text) ?? .english
    }

    // The lowercased dictionary form of each word, in order.
    // A word the tagger doesn't know keeps its own lowercased spelling.
    static func lemmas(of text: String, language: NLLanguage) -> [String] {
        let lowered = text.lowercased()
        let tagger = NLTagger(tagSchemes: [.lemma])
        tagger.string = lowered
        tagger.setLanguage(language, range: lowered.startIndex..<lowered.endIndex)
        var result: [String] = []
        tagger.enumerateTags(
            in: lowered.startIndex..<lowered.endIndex,
            unit: .word,
            scheme: .lemma,
            options: [.omitPunctuation, .omitWhitespace]
        ) { tag, range in
            let word = tag?.rawValue ?? String(lowered[range])
            result.append(word.lowercased())
            return true
        }
        return result
    }

    // Every concept whose term appears in the statement as whole words, in order.
    static func concepts(mentionedIn statement: String, from concepts: [Concept]) -> [Concept] {
        let language = language(of: statement)
        let words = lemmas(of: statement, language: language)
        return concepts.filter { concept in
            let termWords = lemmas(of: concept.term, language: language)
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
