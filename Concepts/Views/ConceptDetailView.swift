//
//  ConceptDetailView.swift
//  Concepts
//
//  Created by Marshall Walker on 11/11/26.
//

import SwiftUI
import SwiftData

struct ConceptDetailView: View {
    @State private var showingAddExampleSheet = false
    @Environment(\.modelContext) private var modelContext
    @Bindable var concept: Concept
    
    @State private var newDefinition: String = ""
    @State private var justification: String = ""
    @State private var showingJustificationSheet = false
    
    var body: some View {
        Form {
            Section("Core") {
                TextField("Term", text: $concept.term)
                TextField("Context", text: $concept.context)
            }
            
            Section("Definition") {
                if !concept.definitionText.isEmpty {
                    Text("Current: \(concept.definitionText)")
                        .foregroundStyle(.secondary)
                }
                
                TextField("New Definition", text: $newDefinition)
                
                if !newDefinition.isEmpty {
                    Button("Update Definition") {
                        showingJustificationSheet = true
                    }
                }
            }
            
            Section("Classification") {
                TextField("Genus", text: $concept.genus)
                TextField("Differentia", text: $concept.differentia)
            }
            
            Section("Notes") {
                TextEditor(text: $concept.notes)
                    .frame(minHeight: 100)
            }
            
            Section("Examples") {
                let links = (concept.conceptExamples ?? []).sorted { $0.order < $1.order }

                if links.isEmpty {
                    Text("No examples yet")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(links) { link in
                        if let example = link.example {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(example.descriptionText)
                                    .font(.headline)

                                switch example.content {
                                case .text(let body):
                                    Text(body)
                                case .code(let body):
                                    Text(body)
                                        .font(.system(.body, design: .monospaced))
                                case .image(let name):
                                    Image(name)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(maxHeight: 120)
                                case .none:
                                    EmptyView()
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }

                Button("Add Example") {
                    showingAddExampleSheet = true
                }
            }
            
            if !(concept.history ?? []).isEmpty {
                Section("History") {
                    ForEach((concept.history ?? []).sorted {
                        $0.timestamp > $1.timestamp
                    }) { history in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(history.definitionText)
                                .font(.body)
                            Text(history.justification)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Text(history.timestamp.formatted())
                                .font(.caption2)
                                .foregroundStyle(.tertiary)
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
        }
        .navigationTitle(concept.term)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingJustificationSheet) {
            NavigationStack {
                Form {
                    Section("Justification") {
                        TextField("Why are you changing this definition?", text: $justification)
                    }
                }
                .navigationTitle("Update Definition")
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") {
                            showingJustificationSheet = false
                        }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Save") {
                            saveHistory()
                        }
                        .disabled(justification.isEmpty)
                    }
                }
            }
        }
        .sheet(isPresented: $showingAddExampleSheet) {
            AddExampleSheet(concept: concept)
        }
    }
    
    private func saveHistory() {
        let historyEntry = DefinitionHistory(definitionText: newDefinition, justification: justification, concept: concept)
        modelContext.insert(historyEntry)
        
        concept.definitionText = newDefinition
       
        
        // Reset state
        newDefinition = ""
        justification = ""
        showingJustificationSheet = false
    }
}


