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
    // Passed along to concept screens opened from here, so they show the +.
    @Environment(\.newConcept) private var newConcept

    private let lineColor = Color.secondary.opacity(0.5)

    // Unarchived concepts, in the order you formed them.
    private func ordered(_ items: [Concept]?) -> [Concept] {
        (items ?? [])
            .filter { $0.archivedAt == nil }
            .sorted { $0.createdAt < $1.createdAt }
    }

    private var siblings: [Concept] { ordered(concept.genus?.species) }
    private var ownSpecies: [Concept] { ordered(concept.species) }

    var body: some View {
        // Centered if it fits on the card; scrolls sideways if it doesn't.
        ViewThatFits(in: .horizontal) {
            tree
            ScrollView(.horizontal, showsIndicators: false) {
                tree
            }
        }
        .frame(maxWidth: .infinity)
    }

    private var tree: some View {
        VStack(spacing: 0) {
            if let genus = concept.genus {
                node(genus)
                verticalLine
                HStack(alignment: .top, spacing: 0) {
                    ForEach(Array(siblings.enumerated()), id: \.element.id) { index, sibling in
                        VStack(spacing: 0) {
                            verticalLine
                            node(sibling)
                            if sibling == concept {
                                speciesBelow
                            }
                        }
                        .padding(.horizontal, 6)
                        .overlay(alignment: .top) {
                            barSlice(index: index, count: siblings.count)
                        }
                    }
                }
            } else {
                node(concept)
                speciesBelow
                Text("Top of its ladder")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.top, 6)
            }
        }
        .padding(.vertical, 4)
    }

    // This concept's own kinds, hanging below it. Empty when it has none.
    @ViewBuilder
    private var speciesBelow: some View {
        if !ownSpecies.isEmpty {
            verticalLine
            HStack(alignment: .top, spacing: 0) {
                ForEach(Array(ownSpecies.enumerated()), id: \.element.id) { index, kind in
                    VStack(spacing: 0) {
                        verticalLine
                        node(kind)
                    }
                    .padding(.horizontal, 6)
                    .overlay(alignment: .top) {
                        barSlice(index: index, count: ownSpecies.count)
                    }
                }
            }
        }
    }

    private var verticalLine: some View {
        Rectangle().fill(lineColor).frame(width: 1, height: 12)
    }

    // Each cell's share of the bar across; the outer halves of the ends stay clear.
    private func barSlice(index: Int, count: Int) -> some View {
        HStack(spacing: 0) {
            Rectangle().fill(index == 0 ? Color.clear : lineColor).frame(height: 1)
            Rectangle().fill(index == count - 1 ? Color.clear : lineColor).frame(height: 1)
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
                    .environment(\.newConcept, newConcept)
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
            .accessibilityAddTraits(isCurrent ? .isSelected : [])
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
    let valueType = Concept(term: "value type")
    let enumeration = Concept(term: "enumeration")
    let structure = Concept(term: "structure")
    let tuple = Concept(term: "tuple")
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
