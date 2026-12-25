//
//  ReorderExamplesSheet.swift
//  Concepts
//

import SwiftUI
import SwiftData

// Drag this concept's examples into a new order. Nothing changes until the checkmark.
struct ReorderExamplesSheet: View {
    @Environment(\.dismiss) private var dismiss

    let concept: Concept

    // A working copy of the order, so the X can throw the changes away.
    @State private var links: [ConceptExample] = []

    var body: some View {
        NavigationStack {
            List {
                ForEach(links) { link in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(title(for: link))
                        Text(link.example?.kind.label ?? "")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .onMove { source, destination in
                    links.move(fromOffsets: source, toOffset: destination)
                }
            }
            .environment(\.editMode, .constant(.active))
            .navigationTitle("Reorder Examples")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .close) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(role: .confirm) { save() }
                }
            }
            .onAppear {
                links = (concept.conceptExamples ?? []).sorted { $0.order < $1.order }
            }
        }
    }

    // The example's title, or "Untitled" when it has none.
    private func title(for link: ConceptExample) -> String {
        let title = link.example?.title ?? ""
        return title.isEmpty ? "Untitled" : title
    }

    // Write the new positions back, 0 at the top, then close.
    private func save() {
        for (index, link) in links.enumerated() {
            link.order = index
        }
        dismiss()
    }
}
