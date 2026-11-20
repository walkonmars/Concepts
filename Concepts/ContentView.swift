//
//  ContentView.swift
//  Concepts
//
//  Created by Marshall Walker on 11/7/26.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(filter: #Predicate<Concept> { $0.archivedAt == nil }, sort: \Concept.createdAt, order: .reverse) private var concepts: [Concept]
    @State private var showingCaptureSheet = false
    @State private var selectedStage: DevelopmentStage? = nil
    @State private var searchText = ""
    
    var filteredConcepts: [Concept] {
        let filtered = concepts.filter { concept in
            let matchesStage = selectedStage == nil || concept.developmentStage == selectedStage
            
            let matchesSearch = searchText.isEmpty ||
                concept.term.localizedCaseInsensitiveContains(searchText) ||
                concept.context.localizedCaseInsensitiveContains(searchText) ||
                concept.definitionText.localizedCaseInsensitiveContains(searchText)
                
            return matchesStage && matchesSearch
        }
        
        // Sort by term length (shorter terms first) when searching, otherwise keep by date
        if !searchText.isEmpty {
            return filtered.sorted { $0.term.count < $1.term.count }
        }
        return filtered
    }
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(filteredConcepts) { concept in
                    NavigationLink(destination: ConceptDetailView(concept: concept)) {
                        VStack(alignment: .leading) {
                            Text(concept.term)
                                .font(.headline)
                            
                            if !searchText.isEmpty && !concept.definitionText.isEmpty {
                                Text(concept.definitionText)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            } else {
                                Text(concept.context)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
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
                ToolbarItem(placement: .navigationBarLeading) {
                    Menu {
                        Button("All") { selectedStage = nil }
                        Button("Captured") { selectedStage = .captured }
                        Button("Defined") { selectedStage = .defined }
                        Button("Classified") { selectedStage = .classified }
                        Button("Developed") { selectedStage = .developed }
                    } label: {
                        Label("Filter", systemImage: "line.3.horizontal.decrease.circle")
                    }
                }
                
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
    let container = try! ModelContainer(for: Concept.self, configurations: config)
    
    // Add some dummy data for the preview
    let context = container.mainContext
    context.insert(Concept(term: "SwiftUI", context: "Apple Framework"))
    context.insert(Concept(term: "SwiftData", context: "Persistence"))
    
    return ContentView()
        .modelContainer(container)
}
