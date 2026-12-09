//
//  ContentView.swift
//  Concepts
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(filter: #Predicate<Concept> { $0.archivedAt == nil }, sort: \Concept.createdAt, order: .reverse) private var concepts: [Concept]
    @State private var showingCaptureSheet = false
    @State private var searchText = ""

    var filteredConcepts: [Concept] {
        let filtered = concepts.filter { concept in
            searchText.isEmpty ||
            concept.term.localizedCaseInsensitiveContains(searchText) ||
            concept.context.localizedCaseInsensitiveContains(searchText) ||
            (concept.stableDefinition?.text.localizedCaseInsensitiveContains(searchText) ?? false)
        }

        if !searchText.isEmpty {
            return filtered.sorted { $0.term.count < $1.term.count }
        }
        return filtered
    }

    var body: some View {
        NavigationStack {
            List {
                ForEach(filteredConcepts) { concept in
                    NavigationLink(destination: ConceptMainView(concept: concept)) {
                        VStack(alignment: .leading) {
                            Text(concept.term)
                                .font(.headline)

                            if !searchText.isEmpty, let stable = concept.stableDefinition {
                                Text(stable.text)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            } else {
                                Text(concept.context)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .swipeActions(edge: .leading) {
                            if let stable = concept.stableDefinition {
                                Button("Copy", systemImage: "doc.on.doc") {
                                    UIPasteboard.general.string = stable.text
                                }
                                .tint(.blue)
                            }
                        }
                        .contextMenu {
                            if let stable = concept.stableDefinition {
                                Button("Copy Definition", systemImage: "doc.on.doc") {
                                    UIPasteboard.general.string = stable.text
                                }
                            }
                        }
                    }
                }
                .onDelete(perform: archiveConcepts)
            }
            .searchable(text: $searchText, prompt: "Search terms, context, or definitions")
            .textInputAutocapitalization(.never)
            .navigationTitle("Concepts")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingCaptureSheet = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingCaptureSheet) {
                CaptureSheet()
            }
        }
    }

    private func archiveConcepts(offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                filteredConcepts[index].archivedAt = .now
            }
        }
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: Concept.self, Definition.self, Example.self, ConceptExample.self, configurations: config)
    let context = container.mainContext
    context.insert(Concept(term: "Token", context: "Programming"))
    context.insert(Concept(term: "Statement", context: "Programming"))
    return ContentView()
        .modelContainer(container)
}
