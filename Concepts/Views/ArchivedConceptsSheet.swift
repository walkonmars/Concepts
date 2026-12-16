//
//  ArchivedConceptsSheet.swift
//  Concepts
//

import SwiftUI
import SwiftData

// Lists archived concepts so you can bring them back.
struct ArchivedConceptsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Query(filter: #Predicate<Concept> { $0.archivedAt != nil },
           sort: \Concept.archivedAt, order: .reverse)
    private var archived: [Concept]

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
                    .swipeActions {
                        Button("Restore", systemImage: "arrow.uturn.backward") {
                            restore(concept)
                        }
                        .tint(.green)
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
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private func restore(_ concept: Concept) {
        withAnimation {
            concept.archivedAt = nil
            concept.modifiedAt = .now
        }
    }
}
