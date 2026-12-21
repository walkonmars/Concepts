//
//  ConceptMainView.swift
//  Concepts
//

import SwiftUI
import SwiftData

struct ConceptMainView: View {
    @Environment(\.modelContext) private var modelContext
    let concept: Concept

    @State private var showingNewExample = false
    @State private var showingGenusPicker = false
    @State private var showingConstituentsPicker = false
    @State private var editingExample: Example?
    @State private var showingNewDefinition = false
    @State private var revisingDefinition: Definition?
    @State private var showingTagPicker = false

    // This concept's examples, in the order they were added.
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
    }

    // MARK: - Layouts

    // Two panes: Definition and Hierarchy share the left; Examples fill the right.
    private var wideLayout: some View {
        HStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 16) {
                header
                tagsRow
                definitionCard
                    .frame(maxHeight: .infinity)
                hierarchyCard
                    .frame(maxHeight: .infinity)
            }
            .padding()
            .frame(maxWidth: .infinity)

            Divider()

            ScrollView {
                examplesSection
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
                definitionCard
                    .frame(minHeight: 140)
                examplesSection
                hierarchyCard
                    .frame(minHeight: 120)
            }
            .padding()
        }
    }

    // MARK: - Pieces

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(concept.term)
                .font(.largeTitle.bold())
            Text(concept.contextName)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }

    // Tap to open the Definitions Overview. Long-press to revise or copy.
    private var definitionCard: some View {
        NavigationLink {
            DefinitionsOverviewView(concept: concept)
        } label: {
            SectionCard(title: "Definition") {
                if let stable = concept.stableDefinition {
                    Text(stable.text)
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    Text("No stable definition yet")
                        .foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
                Text("See all definitions")
                    .font(.footnote)
                    .foregroundStyle(.tint)
            }
        }
        .buttonStyle(.plain)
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

    private var hierarchyCard: some View {
        SectionCard(title: "Hierarchy") {
            NavigationLink {
                LadderView(concept: concept)
            } label: {
                Image(systemName: "chevron.left.forwardslash.chevron.right")
                    .font(.subheadline)
            }
            .accessibilityLabel("Open full ladder")
        } content: {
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
        VStack(alignment: .leading, spacing: 24) {
            HStack {
                Text("Examples")
                    .font(.title2.bold())
                Spacer()
                Button {
                    showingNewExample = true
                } label: {
                    Label("New", systemImage: "plus")
                }
            }

            if links.isEmpty {
                ContentUnavailableView(
                    "No Examples Yet",
                    systemImage: "chevron.left.forwardslash.chevron.right",
                    description: Text("Add code, text, or an image that shows this concept in use.")
                )
            } else {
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
                        .contextMenu {
                            Button("Edit", systemImage: "pencil") {
                                editingExample = example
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

// A rounded card with a title, filling whatever space it's given.
// A rounded card with a title and an optional trailing header control.
struct SectionCard<Trailing: View, Content: View>: View {
    let title: String
    @ViewBuilder let trailing: Trailing
    @ViewBuilder let content: Content

    init(
        title: String,
        @ViewBuilder trailing: () -> Trailing,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.trailing = trailing()
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(title)
                    .font(.headline)
                Spacer()
                trailing
            }
            content
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color(.secondarySystemBackground),
                    in: RoundedRectangle(cornerRadius: 16))
    }
}

extension SectionCard where Trailing == EmptyView {
    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.trailing = EmptyView()
        self.content = content()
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
