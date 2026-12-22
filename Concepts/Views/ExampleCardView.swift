//
//  ExampleCardView.swift
//  Concepts
//

import SwiftUI
import SwiftData

// One example shown as a card, styled like the Definition and Structure cards.
// Unlike those, its title stays inside, since the section holds many cards:
// title and kind icon on top, then content by kind, then an optional note.
struct ExampleCardView: View {
    let example: Example

    var body: some View {
        SectionCard {
            HStack(alignment: .firstTextBaseline) {
                Text(example.title)
                    .font(.headline)
                Spacer()
                Image(systemName: kindSymbol)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .accessibilityLabel(kindName)
            }

            switch example.kind {
            case .code:
                CodeBlockView(code: example.bodyText)
            case .text:
                Text(LocalizedStringKey(example.bodyText))
                    .frame(maxWidth: .infinity, alignment: .leading)
            case .image:
                if let data = example.imageData, let uiImage = UIImage(data: data) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFit()
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }

            if !example.note.isEmpty {
                Text(example.note)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
    }

    // The SF Symbol for this example's kind.
    private var kindSymbol: String {
        switch example.kind {
        case .code: "chevron.left.forwardslash.chevron.right"
        case .text: "text.alignleft"
        case .image: "photo"
        }
    }

    // The spoken name of this example's kind, for VoiceOver.
    private var kindName: String {
        switch example.kind {
        case .code: "Code"
        case .text: "Text"
        case .image: "Image"
        }
    }
}

// The code block. Uses system colors, so it adapts to light and dark mode.
struct CodeBlockView: View {
    let code: String

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            Text(SwiftHighlighter.highlight(code))
                .font(.system(.callout, design: .monospaced))
                .textSelection(.enabled)
                .padding(14)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.tertiarySystemBackground),
                    in: RoundedRectangle(cornerRadius: 12))
    }
}

// Very small Swift highlighter: colors keywords, @attributes, strings, and comments.
enum SwiftHighlighter {
    static let keywords: Set<String> = [
        "let", "var", "func", "class", "struct", "enum", "protocol", "extension",
        "import", "return", "if", "else", "guard", "for", "in", "while", "switch",
        "case", "default", "try", "await", "async", "throws", "self", "Self",
        "init", "true", "false", "nil", "private", "public", "final", "static", "some"
    ]

    static func highlight(_ code: String) -> AttributedString {
        var result = AttributedString()
        for (index, line) in code.components(separatedBy: "\n").enumerated() {
            if index > 0 { result += AttributedString("\n") }
            result += highlightLine(line)
        }
        return result
    }

    private static func highlightLine(_ line: String) -> AttributedString {
        // Whole-line or trailing comment.
        if let range = line.range(of: "//") {
            var out = highlightLine(String(line[..<range.lowerBound]))
            var comment = AttributedString(String(line[range.lowerBound...]))
            comment.foregroundColor = .secondary
            out += comment
            return out
        }

        var out = AttributedString()
        var token = ""
        var inString = false

        func flush() {
            guard !token.isEmpty else { return }
            var piece = AttributedString(token)
            if keywords.contains(token) {
                piece.foregroundColor = .pink
            } else if token.hasPrefix("@") {
                piece.foregroundColor = .orange
            } else if token.first?.isUppercase == true {
                piece.foregroundColor = .purple
            }
            out += piece
            token = ""
        }

        for char in line {
            if inString {
                token.append(char)
                if char == "\"" {
                    var piece = AttributedString(token)
                    piece.foregroundColor = .red
                    out += piece
                    token = ""
                    inString = false
                }
            } else if char == "\"" {
                flush()
                token = "\""
                inString = true
            } else if char.isLetter || char.isNumber || char == "_" || char == "@" {
                token.append(char)
            } else {
                flush()
                out += AttributedString(String(char))
            }
        }
        if inString {
            var piece = AttributedString(token)
            piece.foregroundColor = .red
            out += piece
        } else {
            flush()
        }
        return out
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true, cloudKitDatabase: .none)
    let container = try! ModelContainer(
        for: Concept.self, Definition.self, Example.self, ConceptExample.self,
        configurations: config
    )
    let example = Example(
        title: "A SwiftData model",
        kind: .code,
        bodyText: """
        @Model
        class Concept {
            var term: String = "token" // the word
        }
        """,
        note: "@Model makes this class persist."
    )
    container.mainContext.insert(example)

    return ExampleCardView(example: example)
        .padding()
        .modelContainer(container)
}
