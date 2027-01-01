//
//  ConceptMainView.swift
//  Concepts
//

import SwiftUI
import SwiftData

struct ConceptMainView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.newConcept) private var newConcept
    let concept: Concept

    @State private var showingNewExample = false
    @State private var showingGenusPicker = false
    @State private var showingConstituentsPicker = false
    @State private var editingExample: Example?
    @State private var showingNewDefinition = false
    @State private var revisingDefinition: Definition?
    @State private var showingTagPicker = false
    @State private var showingReorderExamples = false
    @State private var addingToConcepts: Example?

    // Actions that add to this concept. The floating + is only for new concepts.
    private var moreMenu: some View {
        Menu("More", systemImage: "ellipsis") {
            Button("Add Example…", systemImage: "text.badge.plus") {
                showingNewExample = true
            }
            if links.count > 1 {
                Button("Reorder Examples…", systemImage: "arrow.up.arrow.down") {
                    showingReorderExamples = true
                }
            }
            if let stable = concept.stableDefinition {
                Button("Revise Definition…", systemImage: "pencil") {
                    revisingDefinition = stable
                }
            } else {
                Button("Add Definition…", systemImage: "text.quote") {
                    showingNewDefinition = true
                }
            }
            Button("Add Tag…", systemImage: "tag") {
                showingTagPicker = true
            }
        }
    }

    // This concept's examples, in the order chosen for this concept.
    private var links: [ConceptExample] {
        (concept.conceptExamples ?? []).sorted { $0.order < $1.order }
    }

    // This concept's tags, alphabetized.
    private var sortedTags: [Tag] {
        (concept.tags ?? []).sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }

    var body: some View {
        GeometryReader { proxy in
            if proxy.size.width > 700 {
                wideLayout   // iPhone Duo, iPhone in landscape, iPad
            } else {
                narrowLayout // regular iPhone in portrait
            }
        }
        .navigationTitle(concept.term)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink("Edit") {
                    ConceptDetailView(concept: concept)
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                moreMenu
            }
            if let newConcept {
                #if os(visionOS)
                ToolbarItem(placement: .bottomBar) {
                    Button("New Concept", systemImage: "plus") {
                        newConcept.start(concept.id.uuidString)
                    }
                }
                #else
                ToolbarSpacer(.flexible, placement: .bottomBar)
                ToolbarItem(placement: .bottomBar) {
                    Button("New Concept", systemImage: "plus") {
                        newConcept.start(concept.id.uuidString)
                    }
                    .buttonStyle(.glassProminent)
                }
                .matchedTransitionSource(id: concept.id.uuidString, in: newConcept.namespace)
                #endif
            }
        }
        .sheet(isPresented: $showingNewExample) {
            AddExampleSheet(concept: concept)
        }
        .sheet(item: $editingExample) { example in
            AddExampleSheet(concept: concept, example: example)
        }
        .sheet(isPresented: $showingGenusPicker) {
            GenusPickerSheet(concept: concept)
        }
        .sheet(isPresented: $showingConstituentsPicker) {
            ConstituentsPickerSheet(concept: concept)
        }
        .sheet(isPresented: $showingNewDefinition) {
            DefinitionEditorSheet(concept: concept)
        }
        .sheet(item: $revisingDefinition) { definition in
            DefinitionEditorSheet(concept: concept, revising: definition)
        }
        .sheet(isPresented: $showingTagPicker) {
            TagPickerSheet(concept: concept)
        }
        .sheet(isPresented: $showingReorderExamples) {
            ReorderExamplesSheet(concept: concept)
        }
        .sheet(item: $addingToConcepts) { example in
            AddToConceptsSheet(example: example, currentConcept: concept)
        }
    }

    // MARK: - Layouts

    // Two panes, each scrolling on its own. The left holds the header, tags,
    // Definition, and Propositions. The right holds Examples, or Structure when
    // there are no examples. With examples, Structure moves under Definition on the left.
    private var wideLayout: some View {
        HStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    header
                    tagsRow
                    definitionSection
                        .frame(minHeight: 140, alignment: .top)
                    if !links.isEmpty {
                        structureSection
                            .frame(minHeight: 120, alignment: .top)
                    }
                    PropositionsSection(concept: concept)
                }
                .padding()
            }
            .frame(maxWidth: .infinity)

            Divider()

            ScrollView {
                Group {
                    if links.isEmpty {
                        structureSection
                    } else {
                        examplesSection
                    }
                }
                .padding()
            }
            .frame(maxWidth: .infinity)
        }
    }

    // One column, scrolling, for narrow screens.
    private var narrowLayout: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                header
                tagsRow
                definitionSection
                    .frame(minHeight: 140)
                if !links.isEmpty {
                    examplesSection
                }
                PropositionsSection(concept: concept)
                structureSection
                    .frame(minHeight: 120)
            }
            .padding()
        }
    }

    // MARK: - Pieces

    // The term and its context. Long-press the term to copy it.
    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(concept.term)
                .font(.largeTitle.bold())
                .contentShape(.contextMenuPreview, RoundedRectangle(cornerRadius: 8))
                .contextMenu {
                    Button("Copy Term", systemImage: "doc.on.doc") {
                        UIPasteboard.general.string = concept.term
                    }
                }
            Text(concept.contextName)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }

    // Header with See All above the card. Tap the card to open the
    // Definitions Overview. Long-press it to revise or copy.
    private var definitionSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionHeader("Definition") {
                NavigationLink("See All") {
                    DefinitionsOverviewView(concept: concept)
                }
                .font(.subheadline)
            }

            NavigationLink {
                DefinitionsOverviewView(concept: concept)
            } label: {
                SectionCard {
                    if let stable = concept.stableDefinition {
                        Text(stable.text)
                            .fixedSize(horizontal: false, vertical: true)
                    } else {
                        Text("No stable definition yet")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .buttonStyle(.plain)
            .contentShape(.contextMenuPreview, RoundedRectangle(cornerRadius: 16))
            .contextMenu {
                if let stable = concept.stableDefinition {
                    Button("Copy Definition", systemImage: "doc.on.doc") {
                        UIPasteboard.general.string = stable.text
                    }
                    Button("Revise", systemImage: "pencil") {
                        revisingDefinition = stable
                    }
                } else {
                    Button("Add Definition", systemImage: "plus") {
                        showingNewDefinition = true
                    }
                }
            }
        }
    }

    // Tag capsules in a sideways-scrolling row. Long-press one to remove it.
    private var tagsRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(sortedTags) { tag in
                    Label(tag.name, systemImage: "tag")
                        .font(.subheadline)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Color.accentColor.opacity(0.15), in: Capsule())
                        .contentShape(.contextMenuPreview, Capsule())
                        .contextMenu {
                            Button("Remove Tag", systemImage: "tag.slash", role: .destructive) {
                                remove(tag)
                            }
                        }
                }

                Button {
                    showingTagPicker = true
                } label: {
                    Label(sortedTags.isEmpty ? "Add Tag" : "Edit", systemImage: "plus")
                        .font(.subheadline)
                }
                .buttonStyle(.bordered)
                .buttonBorderShape(.capsule)
                .controlSize(.small)
            }
        }
    }

    // Header with the full-ladder button above the card. The card holds the
    // genus hierarchy and what the concept is composed of.
    private var structureSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionHeader("Structure") {
                NavigationLink {
                    LadderView(concept: concept)
                        .environment(\.newConcept, newConcept)
                } label: {
                    Image(systemName: "chevron.left.forwardslash.chevron.right")
                        .font(.subheadline)
                }
                .accessibilityLabel("Open full ladder")
            }

            SectionCard {
                HierarchyTreeView(concept: concept)
                Button(concept.genus == nil ? "Set genus" : "Change genus") {
                    showingGenusPicker = true
                }
                .font(.subheadline)
                .frame(maxWidth: .infinity)

                Divider()
                    .padding(.vertical, 4)

                composedOfRow
            }
        }
    }
    
    private var activeConstituents: [Concept] {
        (concept.constituents ?? [])
            .filter { $0.archivedAt == nil }
            .sorted { $0.createdAt < $1.createdAt }
    }

    private var composedOfRow: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Composed of")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                Spacer()
                Button(activeConstituents.isEmpty ? "Add" : "Edit") {
                    showingConstituentsPicker = true
                }
                .font(.caption)
            }

            if !activeConstituents.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(activeConstituents) { part in
                            NavigationLink {
                                ConceptMainView(concept: part)
                                    .environment(\.newConcept, newConcept)
                            } label: {
                                Text(part.term)
                                    .font(.subheadline)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .background(Color(.tertiarySystemBackground), in: Capsule())
                                    .overlay(
                                        Capsule()
                                            .stroke(Color.secondary.opacity(0.4), lineWidth: 1)
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        }
    }

    private var examplesSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader("Examples")

            ForEach(links) { link in
                if let example = link.example {
                    VStack(alignment: .leading, spacing: 6) {
                        ExampleCardView(example: example)

                        let others = otherConcepts(for: example)
                        if !others.isEmpty {
                            Text("Also in: " + others.joined(separator: " · "))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .contentShape(.contextMenuPreview, RoundedRectangle(cornerRadius: 16))
                    .contextMenu {
                        Button("Edit", systemImage: "pencil") {
                            editingExample = example
                        }

                        Button("Add to Concepts…", systemImage: "link.badge.plus") {
                            addingToConcepts = example
                        }

                        Button("Remove from \(concept.term)", systemImage: "link.badge.minus",
                               role: .destructive) {
                            unlink(link)
                        }
                    }
                }
            }
        }
    }

    // MARK: - Helpers

    // Names of the other concepts that share this example.
    private func otherConcepts(for example: Example) -> [String] {
        (example.conceptLinks ?? [])
            .compactMap { $0.concept }
            .filter { $0 !== concept }
            .map(\.term)
    }

    // Takes the tag off this concept. The tag itself stays for other concepts.
    private func remove(_ tag: Tag) {
        withAnimation {
            concept.tags?.removeAll { $0 === tag }
        }
    }

    // Removes the example from this concept. The example itself is only
    // deleted if no other concept still uses it.
    private func unlink(_ link: ConceptExample) {
        guard let example = link.example else { return }
        let isLastLink = (example.conceptLinks ?? []).allSatisfy { $0 === link }
        withAnimation {
            modelContext.delete(link)
            if isLastLink {
                modelContext.delete(example)
            }
        }
    }
}

// A plain rounded card. The section's title sits above it in a SectionHeader.
struct SectionCard<Content: View>: View {
    @ViewBuilder let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            content
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color(.secondarySystemBackground),
                    in: RoundedRectangle(cornerRadius: 16))
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true, cloudKitDatabase: .none)
    let container = try! ModelContainer(
        for: Concept.self, Definition.self, Example.self, ConceptExample.self,
        configurations: config
    )
    let context = container.mainContext

    let token = Concept(term: "Token")
    let model = Concept(term: "Model")
    context.insert(token)
    context.insert(model)
    token.addDefinition("The smallest meaningful unit of code a compiler reads.",
                        makeStable: true, in: context)

    let split = Example(title: "Splitting source into tokens", kind: .code,
                        bodyText: "let tokens = source\n    .split(separator: \" \")")
    let swiftData = Example(title: "A SwiftData model", kind: .code,
                            bodyText: "@Model\nclass Concept {\n    var term: String = \"\"\n}",
                            note: "@Model makes this class persist.")
    context.insert(split)
    context.insert(swiftData)
    context.insert(ConceptExample(concept: token, example: split, order: 0))
    context.insert(ConceptExample(concept: token, example: swiftData, order: 1))
    context.insert(ConceptExample(concept: model, example: swiftData, order: 0))

    return NavigationStack { ConceptMainView(concept: token) }
        .modelContainer(container)
}
