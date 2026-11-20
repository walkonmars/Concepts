//
//  ConceptDetailView.swift
//  Concepts
//
//  Created by Marshall Walker on 11/11/26.
//

import SwiftUI
import SwiftData

struct ConceptDetailView: View {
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


