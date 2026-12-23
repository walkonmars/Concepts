//
//  LadderView.swift
//  Concepts
//

import SwiftUI
import SwiftData

// Shows the full genus chain from the top down to this concept,
// with + buttons to insert a concept between any two rungs.
struct LadderView: View {
    let concept: Concept
    // Passed along to concept screens opened from here, so they show the +.
    @Environment(\.newConcept) private var newConcept

    @State private var insertionGap: RungGap?
    @State private var showingGenusPicker = false

    private var ladder: [Concept] { concept.ladderToTop }

    private var ownSpecies: [Concept] {
        (concept.species ?? [])
            .filter { $0.archivedAt == nil }
            .sorted { $0.createdAt < $1.createdAt }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                if ladder.count == 1 {
                    Button("Set genus") {
                        showingGenusPicker = true
                    }
                    .buttonStyle(.bordered)
                    .padding(.bottom, 16)
                }

                ForEach(Array(ladder.enumerated()), id: \.element.id) { index, rung in
                    rungCard(rung)

                    if index < ladder.count - 1 {
                        let next = ladder[index + 1]
                        connector(between: rung, and: next)
                    }
                }

                if !ownSpecies.isEmpty {
                    VStack(spacing: 8) {
                        Rectangle()
                            .fill(Color.secondary.opacity(0.4))
                            .frame(width: 1, height: 16)

                        Text("Kinds of \(concept.term)")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(ownSpecies) { kind in
                                    NavigationLink {
                                        ConceptMainView(concept: kind)
                                            .environment(\.newConcept, newConcept)
                                    } label: {
                                        Text(kind.term)
                                            .font(.subheadline)
                                            .padding(.horizontal, 12)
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
                            .padding(.horizontal)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity)
            .padding()
        }
        .navigationTitle("Ladder")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $insertionGap) { gap in
            InsertRungSheet(upper: gap.upper, lower: gap.lower)
        }
        .sheet(isPresented: $showingGenusPicker) {
            GenusPickerSheet(concept: concept)
        }
    }

    @ViewBuilder
    private func rungCard(_ rung: Concept) -> some View {
        let isCurrent = rung == concept
        let box = VStack(spacing: 2) {
            Text(rung.term)
                .font(.headline)
            Text(rung.contextName)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(minWidth: 180)
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            isCurrent ? Color.accentColor.opacity(0.18) : Color(.secondarySystemBackground),
            in: RoundedRectangle(cornerRadius: 12)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(isCurrent ? Color.accentColor : Color.secondary.opacity(0.4),
                        lineWidth: isCurrent ? 2 : 1)
        )
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isCurrent ? .isSelected : [])

        if isCurrent {
            box
        } else {
            NavigationLink {
                ConceptMainView(concept: rung)
                    .environment(\.newConcept, newConcept)
            } label: {
                box
            }
            .buttonStyle(.plain)
        }
    }

    private func connector(between upper: Concept, and lower: Concept) -> some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(Color.secondary.opacity(0.4))
                .frame(width: 1, height: 14)

            Button {
                insertionGap = RungGap(upper: upper, lower: lower)
            } label: {
                Image(systemName: "plus.circle.fill")
                    .font(.title3)
                    .foregroundStyle(.tint)
                    .frame(minWidth: 44, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .accessibilityLabel("Insert between \(upper.term) and \(lower.term)")

            Rectangle()
                .fill(Color.secondary.opacity(0.4))
                .frame(width: 1, height: 14)
        }
    }
}

private struct RungGap: Identifiable {
    let id = UUID()
    let upper: Concept
    let lower: Concept
}

private struct InsertRungSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Query(filter: #Predicate<Concept> { $0.archivedAt == nil }, sort: \Concept.term)
    private var allConcepts: [Concept]

    let upper: Concept
    let lower: Concept
    @State private var searchText = ""
    @State private var showingNewConcept = false
    @State private var pendingInsert: Concept?

    // Candidate must be linkable from `lower` and able to link up to `upper`.
    private var candidates: [Concept] {
        allConcepts
            .filter { lower.canLink(to: $0) && $0.canLink(to: upper) }
            .filter { searchText.isEmpty || $0.term.localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Button {
                        showingNewConcept = true
                    } label: {
                        Label("New Concept…", systemImage: "plus")
                    }
                }
                Section {
                    ForEach(candidates) { candidate in
                        row(for: candidate)
                    }
                } footer: {
                    Text("Places the chosen concept under \(upper.term) and makes it the genus of \(lower.term).")
                }
            }
            .searchable(text: $searchText, prompt: "Search concepts")
            .navigationTitle("Insert Between")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .close) { dismiss() }
                }
            }
            .sheet(isPresented: $showingNewConcept) {
                CaptureSheet(initialContext: lower.contextName) { created in
                    if lower.canLink(to: created) && created.canLink(to: upper) {
                        Concept.insert(created, between: upper, and: lower)
                        dismiss()
                    }
                }
            }
            .alert(
                "Insert \(pendingInsert?.term ?? "")?",
                isPresented: Binding(
                    get: { pendingInsert != nil },
                    set: { if !$0 { pendingInsert = nil } }
                ),
                presenting: pendingInsert
            ) { candidate in
                Button("Insert") {
                    Concept.insert(candidate, between: upper, and: lower)
                    dismiss()
                }
                Button("Cancel", role: .cancel) { }
            } message: { candidate in
                if let existing = candidate.genus, existing != upper {
                    Text("Move \(lower.term)'s genus from \(upper.term) to \(candidate.term), and move \(candidate.term)'s genus from \(existing.term) to \(upper.term)?")
                } else {
                    Text("Move \(lower.term)'s genus from \(upper.term) to \(candidate.term)?")
                }
            }
        }
    }

    @ViewBuilder
    private func row(for candidate: Concept) -> some View {
        let problem = candidate.insertProblem(between: upper, and: lower)
        Button {
            pendingInsert = candidate
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(candidate.term)
                    if let problem {
                        Text(problem)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                Spacer()
                Text(candidate.contextName)
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Color(.tertiarySystemFill), in: Capsule())
            }
        }
        .foregroundStyle(problem == nil ? .primary : .secondary)
        .disabled(problem != nil)
    }
}
