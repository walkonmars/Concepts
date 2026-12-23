//
//  AddExampleSheet.swift
//  Concepts
//
//

import SwiftUI
import SwiftData
import PhotosUI

struct AddExampleSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let concept: Concept
    let example: Example?

    @State private var title: String = ""
    @State private var kind: ExampleKind = .code
    @State private var bodyText: String = ""
    @State private var language: String = "Swift"
    @State private var note: String = ""

    // Image picking
    @State private var pickedItem: PhotosPickerItem?
    @State private var imageData: Data?
    @State private var isLoadingImage = false

    // Pass an example to edit it. Leave it out to create a new one.
    init(concept: Concept, example: Example? = nil) {
        self.concept = concept
        self.example = example
        _title = State(initialValue: example?.title ?? "")
        _kind = State(initialValue: example?.kind ?? .code)
        _bodyText = State(initialValue: example?.bodyText ?? "")
        _language = State(initialValue: example?.language ?? "Swift")
        _note = State(initialValue: example?.note ?? "")
        _imageData = State(initialValue: example?.imageData)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Title") {
                    TextField("What does this example show?", text: $title)
                }

                Section("Kind") {
                    Picker("Kind", selection: $kind) {
                        ForEach(ExampleKind.allCases) { kind in
                            Text(kind.label).tag(kind)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                switch kind {
                case .code:
                    Section("Code") {
                        TextField("Swift code", text: $bodyText, axis: .vertical)
                            .lineLimit(5...15)
                            .font(.system(.body, design: .monospaced))
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                    }
                    Section("Language") {
                        TextField("Language", text: $language)
                    }
                case .text:
                    Section {
                        TextField("Example text", text: $bodyText, axis: .vertical)
                            .lineLimit(5...15)
                    } header: {
                        Text("Text")
                    } footer: {
                        Text(verbatim: "Formatting: **bold**, *italic*, - list item")
                    }
                case .image:
                    Section("Image") {
                        if let imageData, let uiImage = UIImage(data: imageData) {
                            Image(uiImage: uiImage)
                                .resizable()
                                .scaledToFit()
                                .frame(maxHeight: 240)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        } else if isLoadingImage {
                            ProgressView()
                                .frame(maxWidth: .infinity)
                        }

                        PhotosPicker(selection: $pickedItem, matching: .images) {
                            Label(imageData == nil ? "Choose Photo" : "Change Photo",
                                  systemImage: "photo.on.rectangle")
                        }
                    }
                }

                Section("Note (optional)") {
                    TextField("What should you notice?", text: $note, axis: .vertical)
                        .lineLimit(2...5)
                }
            }
            .navigationTitle(example == nil ? "New Example" : "Edit Example")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .close) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(role: .confirm) { save() }
                        .disabled(!canSave)
                }
            }
            // Runs whenever a new photo is picked.
            .task(id: pickedItem) {
                await loadPickedImage()
            }
        }
    }

    private func trimmed(_ s: String) -> String {
        s.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var canSave: Bool {
        guard !trimmed(title).isEmpty else { return false }
        switch kind {
        case .code, .text:
            return !trimmed(bodyText).isEmpty
        case .image:
            return imageData != nil
        }
    }

    // Reads the picked photo, shrinks it, and keeps it as JPEG data.
    private func loadPickedImage() async {
        guard let pickedItem else { return }
        isLoadingImage = true
        defer { isLoadingImage = false }

        if let data = try? await pickedItem.loadTransferable(type: Data.self),
           let uiImage = UIImage(data: data) {
            imageData = Self.shrunkJPEG(uiImage)
        }
    }

    // Limits the longest side to 2000 pixels so photos don't bloat storage.
    static func shrunkJPEG(_ image: UIImage, maxSide: CGFloat = 2000) -> Data? {
        let longest = max(image.size.width, image.size.height)
        let scale = min(1, maxSide / longest)
        let newSize = CGSize(width: image.size.width * scale,
                             height: image.size.height * scale)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let resized = UIGraphicsImageRenderer(size: newSize, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: newSize))
        }
        return resized.jpegData(compressionQuality: 0.8)
    }

    private func save() {
        let cleanLanguage = trimmed(language)

        if let example {
            // Editing: write the changes back to the same example.
            example.title = trimmed(title)
            example.kind = kind
            example.bodyText = kind == .image ? "" : bodyText
            example.language = cleanLanguage.isEmpty ? "Swift" : cleanLanguage
            example.note = trimmed(note)
            example.imageData = kind == .image ? imageData : nil
            example.modifiedAt = .now
        } else {
            // Creating: make a new example and link it to this concept.
            let example = Example(
                title: trimmed(title),
                kind: kind,
                bodyText: kind == .image ? "" : bodyText,
                language: cleanLanguage.isEmpty ? "Swift" : cleanLanguage,
                note: trimmed(note),
                imageData: kind == .image ? imageData : nil
            )
            modelContext.insert(example)

            let nextOrder = (concept.conceptExamples?.map(\.order).max() ?? -1) + 1
            let link = ConceptExample(concept: concept, example: example, order: nextOrder)
            modelContext.insert(link)
        }

        do {
            try modelContext.save()
            dismiss()
        } catch {
            print("Failed to save example: \(error.localizedDescription)")
        }
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true, cloudKitDatabase: .none)
    let container = try! ModelContainer(
        for: Concept.self, Definition.self, Example.self, ConceptExample.self,
        configurations: config
    )
    let concept = Concept(term: "VStack")
    container.mainContext.insert(concept)

    return AddExampleSheet(concept: concept)
        .modelContainer(container)
}
