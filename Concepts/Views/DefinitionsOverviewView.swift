//
//  DefinitionsOverviewView.swift
//  Concepts
//
//  Created by Marshall Walker on 12/3/26.
//

import SwiftUI
import SwiftData

struct DefinitionsOverviewView: View {
    @Environment(\.modelContext) private var modelContext
    let concept: Concept

    @State private var showingNewDefinition = false
    @State private var revisingDefinition: Definition?

    private var earlier: [Definition] {
        concept.definitionsByRecent.filter { !$0.isStable }
    }

    var body: some View {
        List {
            Section("Stable") {
                if let stable = concept.stableDefinition {
                    VStack(alignment: .leading, spacing: 6) {
                        Label("Stable", systemImage: "star.fill")
                            .font(.subheadline.bold())
                            .foregroundStyle(.blue)
                        Text(stable.text)
                        justificationText(for: stable)
                        Text("Edited \(stable.modifiedAt.formatted(date: .abbreviated, time: .omitted))")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .contextMenu {
                        Button("Revise", systemImage: "pencil") {
                            revisingDefinition = stable
                        }
                        Button("Copy Definition", systemImage: "doc.on.doc") {
                            UIPasteboard.general.string = stable.text
                        }
                    }
                } else {
                    Text("No stable definition yet")
                        .foregroundStyle(.secondary)
                }
            }

            Section("Earlier") {
                if earlier.isEmpty {
                    Text("No earlier definitions")
                        .foregroundStyle(.secondary)
                }
                ForEach(earlier) { definition in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(definition.text)
                        justificationText(for: definition)
                        HStack {
                            Text(definition.createdAt.formatted(date: .abbreviated, time: .omitted))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Spacer()
                            Button("Make Stable") {
                                withAnimation { concept.setStable(definition) }
                            }
                            .buttonStyle(.bordered)
                            .font(.caption)
                        }
                    }
                    .swipeActions(edge: .leading) {
                        Button("Copy", systemImage: "doc.on.doc") {
                            UIPasteboard.general.string = definition.text
                        }
                        .tint(.blue)
                    }
                    .contextMenu {
                        Button("Revise", systemImage: "pencil") {
                            revisingDefinition = definition
                        }
                        Button("Copy Definition", systemImage: "doc.on.doc") {
                            UIPasteboard.general.string = definition.text
                        }
                    }
                }
                .onDelete(perform: deleteEarlier)
            }
        }
        .navigationTitle("Definitions")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("New", systemImage: "plus") {
                    showingNewDefinition = true
                }
            }
        }
        .sheet(isPresented: $showingNewDefinition) {
            DefinitionEditorSheet(concept: concept)
        }
        .sheet(item: $revisingDefinition) { definition in
            DefinitionEditorSheet(concept: concept, revising: definition)
        }
    }

    // Shows the reason for a definition, if one was written.
    @ViewBuilder
    private func justificationText(for definition: Definition) -> some View {
        if !definition.justification.isEmpty {
            Text("Why: \(definition.justification)")
                .font(.callout)
                .italic()
                .foregroundStyle(.secondary)
        }
    }                                                                   

    private func deleteEarlier(at offsets: IndexSet) {
        let toDelete = offsets.map { earlier[$0] }
        withAnimation {
            for definition in toDelete {
                modelContext.delete(definition)
            }
        }
    }
}
