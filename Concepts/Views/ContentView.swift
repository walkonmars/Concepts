//
//  ContentView.swift
//  Concepts
//
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    // Lets the New Concept sheet grow out of the + button.
    @Namespace private var newConceptTransition
    // Which + was tapped, so the sheet zooms out of that one.
    @State private var newConceptSourceID = "newConcept"
    @Query(filter: #Predicate<Concept> { $0.archivedAt == nil }, sort: \Concept.createdAt, order: .reverse) private var concepts: [Concept]
    @State private var showingCaptureSheet = false
    @State private var showingContextsSheet = false
    @State private var showingArchivedSheet = false
    @State private var searchText = ""
    @State private var selectedConcept: Concept?
    @State private var columnVisibility: NavigationSplitViewVisibility = .automatic
    @AppStorage("conceptSort") private var sort: ConceptSort = .newest
    @State private var contextFilter: String? = nil
    @State private var tagFilter: String? = nil

    // Contexts used by active concepts, alphabetized, for the filter menu.
    private var contextNames: [String] {
        Set(concepts.map(\.contextName)).sorted()
    }

    // Tags used by active concepts, alphabetized, for the filter menu.
    private var tagNames: [String] {
        Set(concepts.flatMap { ($0.tags ?? []).map(\.name) }).sorted()
    }

    // True when either filter is narrowing the list.
    private var isFiltering: Bool {
        contextFilter != nil || tagFilter != nil
    }

    var filteredConcepts: [Concept] {
        let filtered = concepts.filter { matchesFilters($0) && matchesSearch($0) }

        if !searchText.isEmpty {
            return filtered.sorted { $0.term.count < $1.term.count }
        }
        return filtered.sorted(by: sort.areInOrder)
    }

    // True when the concept passes the context and tag filters.
    private func matchesFilters(_ concept: Concept) -> Bool {
        let tags = concept.tags ?? []
        let contextOK = contextFilter == nil || concept.contextName == contextFilter
        let tagOK = tagFilter == nil || tags.contains { $0.name == tagFilter }
        return contextOK && tagOK
    }

    // True when the search is empty or the text appears in the term,
    // context, stable definition, or any tag name.
    private func matchesSearch(_ concept: Concept) -> Bool {
        guard !searchText.isEmpty else { return true }
        let definition = concept.stableDefinition?.text ?? ""
        let tags = concept.tags ?? []
        return concept.term.localizedCaseInsensitiveContains(searchText)
            || concept.contextName.localizedCaseInsensitiveContains(searchText)
            || definition.localizedCaseInsensitiveContains(searchText)
            || tags.contains { $0.name.localizedCaseInsensitiveContains(searchText) }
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
            .searchable(text: $searchText,
                        placement: .navigationBarDrawer(displayMode: .always),
                        prompt: "Search terms, context, definitions, or tags")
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

                        if !tagNames.isEmpty {
                            Picker("Tag", selection: $tagFilter) {
                                Text("All Tags").tag(String?.none)
                                ForEach(tagNames, id: \.self) { name in
                                    Text(name).tag(Optional(name))
                                }
                            }
                            .pickerStyle(.inline)
                        }
                    } label: {
                        Label("Sort and Filter",
                              systemImage: isFiltering
                                ? "line.3.horizontal.decrease.circle.fill"
                                : "line.3.horizontal.decrease.circle")
                    }
                }
            }
            // On iPhone the list is its own screen, so it gets the + too.
            // On iPad the + lives in the detail column instead.
            .toolbar {
                if horizontalSizeClass == .compact {
                    newConceptToolbar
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
                // The concept screen reads this to show its own +, and passes
                // it along to concept screens opened from Structure.
                .environment(\.newConcept, newConceptAction)
                .id(concept.id)
            } else {
                // Wrapped in a NavigationStack so it has a toolbar for the +.
                NavigationStack {
                    ContentUnavailableView(
                        "Select a Concept",
                        systemImage: "lightbulb",
                        description: Text("Choose a concept from the list, or tap + to start a new one.")
                    )
                    .toolbar { newConceptToolbar }
                }
            }
        }
        // Attached to the whole split view so it opens from either column,
        // even when the sidebar is hidden.
        .sheet(isPresented: $showingCaptureSheet) {
            CaptureSheet { newConcept in
                selectedConcept = newConcept
                columnVisibility = .detailOnly
            }
            .navigationTransition(.zoom(sourceID: newConceptSourceID, in: newConceptTransition))
        }
    }

    // The app's primary action, like Reminders and Journal: a tinted glass +
    // in the bottom toolbar, so the system lines it up with the other toolbar
    // buttons. The New Concept sheet zooms out of it.
    @ToolbarContentBuilder
    private var newConceptToolbar: some ToolbarContent {
        #if os(visionOS)
        ToolbarItem(placement: .bottomBar) {
            Button("New Concept", systemImage: "plus") {
                newConceptAction.start("newConcept")
            }
        }
        #else
        ToolbarSpacer(.flexible, placement: .bottomBar)
        ToolbarItem(placement: .bottomBar) {
            Button("New Concept", systemImage: "plus") {
                newConceptAction.start("newConcept")
            }
            .buttonStyle(.glassProminent)
        }
        .matchedTransitionSource(id: "newConcept", in: newConceptTransition)
        #endif
    }

    // Hands concept screens what they need to open the New Concept sheet.
    private var newConceptAction: NewConceptAction {
        NewConceptAction(namespace: newConceptTransition) { sourceID in
            newConceptSourceID = sourceID
            showingCaptureSheet = true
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

// Opens the New Concept sheet from any concept screen. `start` takes the
// id of the + that was tapped, so the sheet can zoom out of it.
struct NewConceptAction {
    let namespace: Namespace.ID
    let start: (String) -> Void
}

extension EnvironmentValues {
    @Entry var newConcept: NewConceptAction? = nil
}
