//
//  ContextsSheet.swift
//  Concepts
//

import SwiftUI
import SwiftData

// Manage which context sits inside which (e.g. Swift inside Programming).
struct ContextsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \ConceptContext.name) private var contexts: [ConceptContext]

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(contexts) { item in
                        NavigationLink {
                            ContextParentPicker(context: item, allContexts: contexts)
                        } label: {
                            HStack {
                                Text(item.name)
                                Spacer()
                                Text(item.parent?.name ?? "Top level")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                } footer: {
                    Text("A concept can pick a genus from its own context or any context it sits inside.")
                }
            }
            .navigationTitle("Contexts")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

private struct ContextParentPicker: View {
    @Environment(\.dismiss) private var dismiss
    let context: ConceptContext
    let allContexts: [ConceptContext]

    var body: some View {
        List {
            if let parent = context.parent {
                Section {
                    Button("Make top level", role: .destructive) {
                        context.parent = nil
                        dismiss()
                    }
                } footer: {
                    Text("\(context.name) will no longer sit inside \(parent.name).")
                }
            }

            Section("Inside") {
                ForEach(allContexts) { candidate in
                    row(for: candidate)
                }
            }
        }
        .navigationTitle(context.name)
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private func row(for candidate: ConceptContext) -> some View {
        let problem = context.parentProblem(with: candidate)
        Button {
            context.parent = candidate
            dismiss()
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(candidate.name)
                    if let problem {
                        Text(problem)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                Spacer()
                if candidate == context.parent {
                    Image(systemName: "checkmark")
                        .foregroundStyle(.tint)
                        .accessibilityHidden(true) // NEW
                }
            }
        }
        .foregroundStyle(problem == nil ? .primary : .secondary)
        .disabled(problem != nil)
        .accessibilityAddTraits(candidate == context.parent ? .isSelected : []) // NEW
    }
}
