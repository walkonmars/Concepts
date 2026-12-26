//
//  TagPickerSheet.swift
//  Concepts
//

import SwiftUI
import SwiftData

// Pick existing tags for a concept, type to create a new one, or swipe to delete one everywhere.
struct TagPickerSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Tag.name) private var allTags: [Tag]

    let concept: Concept

    @State private var typedName = ""
    @State private var tagToDelete: Tag?
    @State private var showingDeleteConfirmation = false

    // The typed text, cleaned the same way a saved tag would be.
    private var cleanedName: String {
        Tag.clean(typedName)
    }

    // Tags that match what's typed, or every tag when the field is empty.
    private var suggestions: [Tag] {
        guard !cleanedName.isEmpty else { return allTags }
        return allTags.filter { $0.name.localizedCaseInsensitiveContains(cleanedName) }
    }

    // True when the typed name already exists, ignoring case.
    private var typedNameExists: Bool {
        allTags.contains { $0.name.localizedCaseInsensitiveCompare(cleanedName) == .orderedSame }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    TextField("New or existing tag", text: $typedName)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .submitLabel(.done)
                        .onSubmit(addTypedTag)

                    if !cleanedName.isEmpty && !typedNameExists {
                        Button("Create \u{201C}\(cleanedName)\u{201D}", systemImage: "plus") {
                            addTypedTag()
                        }
                    }
                }

                Section("Tags") {
                    if allTags.isEmpty {
                        Text("No tags yet. Type a name above to make one.")
                            .foregroundStyle(.secondary)
                    }

                    ForEach(suggestions) { tag in
                        Button {
                            toggle(tag)
                        } label: {
                            HStack {
                                Text(tag.name)
                                Spacer()
                                if hasTag(tag) {
                                    Image(systemName: "checkmark")
                                        .foregroundStyle(.tint)
                                }
                            }
                            .contentShape(Rectangle())
                        }
                        .foregroundStyle(.primary)
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            Button("Delete", systemImage: "trash") {
                                requestDelete(tag)
                            }
                            .tint(.red)
                        }
                    }
                }
            }
            .navigationTitle("Tags")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(role: .confirm) { dismiss() }
                }
            }
            .confirmationDialog(
                "Delete \u{201C}\(tagToDelete?.name ?? "")\u{201D}?",
                isPresented: $showingDeleteConfirmation,
                titleVisibility: .visible,
                presenting: tagToDelete
            ) { tag in
                Button("Delete Tag", role: .destructive) {
                    delete(tag)
                }
            } message: { tag in
                Text("It will be removed from ^[\(usageCount(of: tag)) concept](inflect: true).")
            }
        }
    }

    // MARK: - Helpers

    private func hasTag(_ tag: Tag) -> Bool {
        (concept.tags ?? []).contains { $0 === tag }
    }

    // How many concepts wear this tag, archived ones included.
    private func usageCount(of tag: Tag) -> Int {
        tag.concepts?.count ?? 0
    }

    // Adds the tag if the concept doesn't have it; removes it if it does.
    private func toggle(_ tag: Tag) {
        if hasTag(tag) {
            concept.tags?.removeAll { $0 === tag }
        } else {
            concept.tags = (concept.tags ?? []) + [tag]
        }
    }

    // Finds or creates the typed tag, puts it on the concept, and clears the field.
    private func addTypedTag() {
        guard let tag = Tag.findOrCreate(named: typedName, in: modelContext) else { return }
        if !hasTag(tag) {
            concept.tags = (concept.tags ?? []) + [tag]
        }
        typedName = ""
    }

    // Asks first when the tag is in use; deletes right away when it isn't.
    private func requestDelete(_ tag: Tag) {
        if usageCount(of: tag) > 0 {
            tagToDelete = tag
            showingDeleteConfirmation = true
        } else {
            delete(tag)
        }
    }

    // Deletes the tag everywhere. The nullify rule takes it off every concept;
    // the concepts themselves stay.
    private func delete(_ tag: Tag) {
        modelContext.delete(tag)
        try? modelContext.save()
        tagToDelete = nil
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true, cloudKitDatabase: .none)
    let container = try! ModelContainer(for: Concept.self, Tag.self, configurations: config)
    let context = container.mainContext
    let token = Concept(term: "Token")
    context.insert(token)
    context.insert(Tag(name: "Interview Prep"))
    context.insert(Tag(name: "Confusing"))
    return TagPickerSheet(concept: token)
        .modelContainer(container)
}
