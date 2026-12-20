//
//  ContentView.swift
//  Concepts
//
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(filter: #Predicate<Concept> { $0.archivedAt == nil }, sort: \Concept.createdAt, order: .reverse) private var concepts: [Concept]
    @State private var showingCaptureSheet = false
    @State private var showingContextsSheet = false
    @State private var showingArchivedSheet = false
    @State private var searchText = ""
    @State private var selectedConcept: Concept?
    @State private var columnVisibility: NavigationSplitViewVisibility = .automatic
    @AppStorage("conceptSort") private var sort: ConceptSort = .newest
    @State private var contextFilter: String? = nil

    // Contexts used by active concepts, alphabetized, for the filter menu.
    private var contextNames: [String] {
        Set(concepts.map(\.contextName)).sorted()
    }

    var filteredConcepts: [Concept] {
        let filtered = concepts.filter { concept in
            (contextFilter == nil || concept.contextName == contextFilter) &&
            (searchText.isEmpty ||
            concept.term.localizedCaseInsensitiveContains(searchText) ||
            concept.contextName.localizedCaseInsensitiveContains(searchText) ||
            (concept.stableDefinition?.text.localizedCaseInsensitiveContains(searchText) ?? false))
        }

        if !searchText.isEmpty {
            return filtered.sorted { $0.term.count < $1.term.count }
        }
        return filtered.sorted(by: sort.areInOrder)
    }

    var body: some View {
        NavigationSplitView(columnVisibility: $columnVisibility) {
            List(selection: $selectedConcept) {
                ForEach(filteredConcepts) { concept in
                    NavigationLink(value: concept) {
                        VStack(alignment: .leading) {
                            Text(concept.term)
                                .font(.headline)

                            if !searchText.isEmpty, let stable = concept.stableDefinition {
                                Text(stable.text)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            } else {
                                Text(concept.contextName)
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
                        .swipeActions(edge: .trailing) {
                            Button("Archive", systemImage: "archivebox") {
                                archive(concept)
                            }
                            .tint(.orange)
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
            }
            .searchable(text: $searchText, prompt: "Search terms, context, or definitions")
            .textInputAutocapitalization(.never)
            .navigationTitle("Concepts")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Contexts", systemImage: "folder") {
                        showingContextsSheet = true
                    }
                }
                ToolbarItem(placement: .topBarLeading) {
                    Button("Archived", systemImage: "archivebox") {
                        showingArchivedSheet = true
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Picker("Sort By", selection: $sort) {
                            ForEach(ConceptSort.allCases) { option in
                                Text(option.title).tag(option)
                            }
                        }
                        .pickerStyle(.inline)

                        Picker("Context", selection: $contextFilter) {
                            Text("All Contexts").tag(String?.none)
                            ForEach(contextNames, id: \.self) { name in
                                Text(name).tag(Optional(name))
                            }
                        }
                        .pickerStyle(.inline)
                    } label: {
                        Label("Sort and Filter",
                              systemImage: contextFilter == nil
                                ? "line.3.horizontal.decrease.circle"
                                : "line.3.horizontal.decrease.circle.fill")
                    }
                }                                                                           
                ToolbarItem(placement: .topBarTrailing) {
                    Button("New Concept", systemImage: "plus") {
                        showingCaptureSheet = true
                    }
                }
            }
            .sheet(isPresented: $showingCaptureSheet) {
                CaptureSheet { newConcept in
                    selectedConcept = newConcept
                    columnVisibility = .detailOnly
                }
            }
            .sheet(isPresented: $showingContextsSheet) {
                ContextsSheet()
            }
            .sheet(isPresented: $showingArchivedSheet) {
                ArchivedConceptsSheet()
            }
        } detail: {
            if let concept = selectedConcept {
                NavigationStack {
                    ConceptMainView(concept: concept)
                }
                .id(concept.id)
            } else {
                ContentUnavailableView(
                    "Select a Concept",
                    systemImage: "lightbulb",
                    description: Text("Choose a concept from the list to see its definition and examples.")
                )
            }
        }
    }

    private func archive(_ concept: Concept) {
        withAnimation {
            if selectedConcept == concept { selectedConcept = nil }
            concept.archivedAt = .now
        }
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: Concept.self, Definition.self, Example.self, ConceptExample.self, configurations: config)
    let context = container.mainContext
    context.insert(Concept(term: "Token" ))
    context.insert(Concept(term: "Statement"))
    return ContentView()
        .modelContainer(container)
}
