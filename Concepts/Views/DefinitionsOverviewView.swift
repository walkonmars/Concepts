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
    @State private var newText = ""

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
                        Text("Edited \(stable.modifiedAt.formatted(date: .abbreviated, time: .omitted))")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .contextMenu {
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
                    newText = ""
                    showingNewDefinition = true
                }
            }
        }
        .alert("New Definition", isPresented: $showingNewDefinition) {
            TextField("Definition", text: $newText, axis: .vertical)
            Button("Save as Stable") { save(makeStable: true) }
            Button("Save as Earlier") { save(makeStable: false) }
            Button("Cancel", role: .cancel) { }
        }
    }

    private func save(makeStable: Bool) {
        let trimmed = newText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        withAnimation {
          _ = concept.addDefinition(trimmed, makeStable: makeStable, in: modelContext)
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


