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

    // Every version in the order it was written, oldest first.
    private var versions: [Definition] {
        (concept.definitions ?? []).sorted { $0.createdAt < $1.createdAt }
    }

    // The history list shows the newest version at the top.
    private var history: [Definition] {
        versions.reversed()
    }

    var body: some View {
        List {
            Section("Stable") {
                if let stable = concept.stableDefinition {
                    VStack(alignment: .leading, spacing: 6) {
                        Label("Stable · \(versionLabel(for: stable))", systemImage: "star.fill")
                            .font(.subheadline.bold())
                            .foregroundStyle(.blue)
                        Text(stable.text)
                        justificationText(for: stable)
                        Text("Written \(stable.createdAt.formatted(date: .abbreviated, time: .omitted))")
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

            Section {
                if history.isEmpty {
                    Text("No versions yet")
                        .foregroundStyle(.secondary)
                }
                ForEach(history) { definition in
                    VStack(alignment: .leading, spacing: 6) {
                        HStack(alignment: .firstTextBaseline) {
                            Text(versionLabel(for: definition))
                                .font(.subheadline.bold())
                            if definition.isStable {
                                Image(systemName: "star.fill")
                                    .font(.caption)
                                    .foregroundStyle(.blue)
                                    .accessibilityLabel("Stable")
                            }
                            Spacer()
                            Text(definition.createdAt.formatted(date: .abbreviated, time: .shortened))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Text(definition.text)
                        justificationText(for: definition)
                        HStack {
                            originText(for: definition)
                            Spacer()
                            if !definition.isStable {
                                Button("Make Stable") {
                                    withAnimation { concept.setStable(definition) }
                                }
                                .buttonStyle(.bordered)
                                .font(.caption)
                            }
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
                    .deleteDisabled(definition.isStable)
                }
                .onDelete(perform: deleteVersions)
            } header: {
                Text("Version History")
            } footer: {
                if !history.isEmpty {
                    Text("Every version of this definition, newest first. The stable version can't be deleted.")
                }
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

    // "v1" for the first definition written, "v2" for the next, and so on.
    private func versionLabel(for definition: Definition) -> String {
        guard let index = versions.firstIndex(where: { $0 === definition }) else { return "v?" }
        return "v\(index + 1)"
    }

    // Says where a version came from: revised from an earlier one, or written fresh.
    @ViewBuilder
    private func originText(for definition: Definition) -> some View {
        Group {
            if let source = definition.revisedFrom {
                Text("Revised from \(versionLabel(for: source))")
            } else {
                Text("Written fresh")
            }
        }
        .font(.caption)
        .foregroundStyle(.secondary)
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

    private func deleteVersions(at offsets: IndexSet) {
        let toDelete = offsets.map { history[$0] }.filter { !$0.isStable }
        withAnimation {
            for definition in toDelete {
                modelContext.delete(definition)
            }
        }
    }
}
