//
//  ConceptDetailView.swift
//  Concepts
//

import SwiftUI
import SwiftData

struct ConceptDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var concept: Concept

    @State private var showingAddExampleSheet = false
    @State private var newDefinition: String = ""

    var body: some View {
        Form {
            Section("Core") {
                TextField("Term", text: $concept.term)
                TextField("Context", text: $concept.context)
            }

            Section("Definition") {
                if let stable = concept.stableDefinition {
                    Text(stable.text)
                } else {
                    Text("No stable definition yet")
                        .foregroundStyle(.secondary)
                }

                TextField("New Definition", text: $newDefinition)

                if !newDefinition.isEmpty {
                    Button("Save as Stable Definition") {
                        concept.addDefinition(newDefinition, makeStable: true, in: modelContext)
                        newDefinition = ""
                    }
                }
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
                                Text(example.title)
                                    .font(.headline)

                                switch example.kind {
                                case .code:
                                    Text(example.bodyText)
                                        .font(.system(.body, design: .monospaced))
                                case .text:
                                    // LocalizedStringKey makes Text render Markdown.
                                    Text(LocalizedStringKey(example.bodyText))
                                case .image:
                                    if let data = example.imageData,
                                       let uiImage = UIImage(data: data) {
                                        Image(uiImage: uiImage)
                                            .resizable()
                                            .scaledToFit()
                                            .frame(maxHeight: 120)
                                    }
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

            let older = concept.definitionsByRecent.filter { !$0.isStable }
            if !older.isEmpty {
                Section("Earlier Definitions") {
                    ForEach(older) { definition in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(definition.text)
                            Text(definition.modifiedAt.formatted())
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
        .sheet(isPresented: $showingAddExampleSheet) {
            AddExampleSheet(concept: concept)
        }
    }
}
