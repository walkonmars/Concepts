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
    @Query private var allConcepts: [Concept]
    @State private var contextDraft: String = ""
    @State private var contextClash: String? = nil

    var body: some View {
        Form {
            Section("Core") {
                TextField("Term", text: $concept.term)
                TextField("Context", text: $contextDraft)
                    .textInputAutocapitalization(.words)
                    .onSubmit { applyContext() }
                if let contextClash {
                    Text(contextClash)
                        .font(.footnote)
                        .foregroundStyle(.orange)
                }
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
        .onAppear { contextDraft = concept.contextName }
        .onDisappear { applyContext() }
        .navigationTitle(concept.term)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingAddExampleSheet) {
            AddExampleSheet(concept: concept)
        }
    }
    // Moves the concept to the typed context, unless that would duplicate
    // another concept with the same term there.
    private func applyContext() {
        let cleaned = Concept.cleanContext(contextDraft)
        guard cleaned.lowercased() != concept.normalizedContext else {
            contextClash = nil
            return
        }
        let clash = allConcepts.contains {
            $0 !== concept &&
            $0.normalizedTerm == concept.normalizedTerm &&
            $0.normalizedContext == cleaned.lowercased()
        }
        if clash {
            contextClash = "\"\(concept.term)\" already exists in \(cleaned)."
            contextDraft = concept.contextName
        } else {
            concept.moveToContext(named: cleaned, in: modelContext)
            contextDraft = concept.contextName
            contextClash = nil
        }
    }
}
