//
//  ArchivedConceptsSheet.swift
//  Concepts
//

import SwiftUI
import SwiftData

// Lists archived concepts so you can bring them back or delete them for good.
struct ArchivedConceptsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(filter: #Predicate<Concept> { $0.archivedAt != nil },
           sort: \Concept.archivedAt, order: .reverse)
    private var archived: [Concept]

    @State private var pendingDelete: Concept?

    var body: some View {
        NavigationStack {
            List {
                ForEach(archived) { concept in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(concept.term)
                        if let date = concept.archivedAt {
                            Text("\(concept.contextName) · Archived \(date.formatted(date: .abbreviated, time: .omitted))")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    // Swipe right to restore (the positive action).
                    .swipeActions(edge: .leading) {
                        Button("Restore", systemImage: "arrow.uturn.backward") {
                            restore(concept)
                        }
                        .tint(.green)
                    }
                    // Swipe left to delete (the negative action). Still asks first.
                    .swipeActions(edge: .trailing) {
                        Button("Delete", systemImage: "trash") {
                            pendingDelete = concept
                        }
                        .tint(.red)
                    }
                }
            }
            .overlay {
                if archived.isEmpty {
                    ContentUnavailableView("No Archived Concepts",
                                           systemImage: "archivebox",
                                           description: Text("Concepts you swipe away show up here."))
                }
            }
            .navigationTitle("Archived")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .close) { dismiss() }
                }
            }
            .alert(
                "Delete \(pendingDelete?.term ?? "")?",
                isPresented: Binding(
                    get: { pendingDelete != nil },
                    set: { if !$0 { pendingDelete = nil } }
                ),
                presenting: pendingDelete
            ) { concept in
                Button("Delete", role: .destructive) {
                    deletePermanently(concept)
                }
                Button("Cancel", role: .cancel) { }
            } message: { concept in
                Text("This permanently removes \(concept.term), its definitions, and any examples no other concept uses. This can't be undone.")
            }
        }
    }

    private func restore(_ concept: Concept) {
        withAnimation {
            concept.archivedAt = nil
            concept.modifiedAt = .now
        }
    }

    // Deletes the concept for good. Shared examples stay with the other concepts.
    private func deletePermanently(_ concept: Concept) {
        withAnimation {
            for link in concept.conceptExamples ?? [] {
                guard let example = link.example else { continue }
                let isLastLink = (example.conceptLinks ?? []).allSatisfy { $0 === link }
                if isLastLink {
                    modelContext.delete(example)
                }
            }
            modelContext.delete(concept)
        }
    }
}
