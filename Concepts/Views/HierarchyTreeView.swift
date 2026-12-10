//
//  HierarchyTreeView.swift
//  Concepts
//

import SwiftUI
import SwiftData

// Shows a concept's genus on top, with the concept highlighted among its siblings.
// Tapping any other node opens that concept.
struct HierarchyTreeView: View {
    let concept: Concept

    private let lineColor = Color.secondary.opacity(0.5)

    // Every kind of this concept's genus, including this one, in the order you formed them.
    private var siblings: [Concept] {
        (concept.genus?.species ?? [])
            .filter { $0.archivedAt == nil }
            .sorted { $0.createdAt < $1.createdAt }
    }

    var body: some View {
        if let genus = concept.genus {
            // Centered if it fits on the card; scrolls sideways if it doesn't.
            ViewThatFits(in: .horizontal) {
                tree(genus: genus)
                ScrollView(.horizontal, showsIndicators: false) {
                    tree(genus: genus)
                }
            }
        } else {
            VStack(spacing: 6) {
                node(concept)
                Text("Top of its ladder")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
        }
    }

    // Genus, a line down, then the row of siblings.
    private func tree(genus: Concept) -> some View {
        VStack(spacing: 0) {
            node(genus)
            Rectangle().fill(lineColor).frame(width: 1, height: 12)
            HStack(alignment: .top, spacing: 0) {
                ForEach(Array(siblings.enumerated()), id: \.element.id) { index, sibling in
                    childCell(sibling, index: index, count: siblings.count)
                }
            }
        }
        .padding(.vertical, 4)
    }

    // One sibling with its connector: a short line up, and its share of the bar across.
    private func childCell(_ child: Concept, index: Int, count: Int) -> some View {
        VStack(spacing: 0) {
            Rectangle().fill(lineColor).frame(width: 1, height: 12)
            node(child)
        }
        .padding(.horizontal, 6)
        .overlay(alignment: .top) {
            // The bar spans each cell, except the outer halves of the first and last.
            HStack(spacing: 0) {
                Rectangle().fill(index == 0 ? Color.clear : lineColor).frame(height: 1)
                Rectangle().fill(index == count - 1 ? Color.clear : lineColor).frame(height: 1)
            }
        }
    }

    // The current concept is highlighted and not tappable; every other node opens its concept.
    @ViewBuilder
    private func node(_ item: Concept) -> some View {
        if item == concept {
            TreeNode(term: item.term, isCurrent: true)
        } else {
            NavigationLink {
                ConceptMainView(concept: item)
            } label: {
                TreeNode(term: item.term, isCurrent: false)
            }
            .buttonStyle(.plain)
        }
    }
}

// One rounded box in the tree.
private struct TreeNode: View {
    let term: String
    let isCurrent: Bool

    var body: some View {
        Text(term)
            .font(.subheadline)
            .lineLimit(1)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(isCurrent ? Color.accentColor.opacity(0.18) : Color(.tertiarySystemBackground),
                        in: RoundedRectangle(cornerRadius: 8))
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(isCurrent ? Color.accentColor : Color.secondary.opacity(0.4),
                            lineWidth: isCurrent ? 2 : 1)
            )
    }
}

// MARK: - Previews

@MainActor
private func sampleSwiftTypes() -> (container: ModelContainer, valueType: Concept, structure: Concept) {
    let config = ModelConfiguration(isStoredInMemoryOnly: true, cloudKitDatabase: .none)
    let container = try! ModelContainer(
        for: Concept.self, Definition.self, Example.self, ConceptExample.self, ConceptContext.self,
        configurations: config
    )
    let context = container.mainContext
    let valueType = Concept(term: "value type", context: "Swift")
    let enumeration = Concept(term: "enumeration", context: "Swift")
    let structure = Concept(term: "structure", context: "Swift")
    let tuple = Concept(term: "tuple", context: "Swift")
    for item in [valueType, enumeration, structure, tuple] { context.insert(item) }
    enumeration.genus = valueType
    structure.genus = valueType
    tuple.genus = valueType
    return (container, valueType, structure)
}

#Preview("Structure") {
    let sample = sampleSwiftTypes()
    return NavigationStack {
        HierarchyTreeView(concept: sample.structure).padding()
    }
    .modelContainer(sample.container)
}

#Preview("Top of its ladder") {
    let sample = sampleSwiftTypes()
    return NavigationStack {
        HierarchyTreeView(concept: sample.valueType).padding()
    }
    .modelContainer(sample.container)
}
