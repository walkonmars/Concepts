import SwiftUI
import SwiftData

struct ConceptMainView: View {
    let concept: Concept

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Header: term and context
                VStack(alignment: .leading, spacing: 4) {
                    Text(concept.term)
                        .font(.largeTitle.bold())
                    Text(concept.context)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                // Stable definition (tap to open Definitions Overview)
                NavigationLink {
                    DefinitionsOverviewView(concept: concept)
                } label: {
                    GroupBox("Definition") {
                        if let stable = concept.stableDefinition {
                            Text(stable.text)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        } else {
                            Text("No stable definition yet")
                                .foregroundStyle(.secondary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                }
                .buttonStyle(.plain)

                // Placeholders for later
                PlaceholderSection(title: "Example")
                PlaceholderSection(title: "Conceptual Hierarchy")
            }
            .padding()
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
    }
}

struct PlaceholderSection: View {
    let title: String

    var body: some View {
        GroupBox(title) {
            Text("Coming later")
                .foregroundStyle(.tertiary)
                .frame(maxWidth: .infinity, minHeight: 60)
        }
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true, cloudKitDatabase: .none)
    let container = try! ModelContainer(
        for: Concept.self, Definition.self, Example.self, ConceptExample.self,
        configurations: config
    )
    let concept = Concept(term: "Token", context: "Programming")
    container.mainContext.insert(concept)
    concept.addDefinition("The smallest meaningful unit of code a compiler reads.",
                          makeStable: true, in: container.mainContext)
    return NavigationStack { ConceptMainView(concept: concept) }
        .modelContainer(container)
}
