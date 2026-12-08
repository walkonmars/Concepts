# Concepts

Concepts is a personal knowledge management tool designed to help individuals form, define, and integrate their concepts into a non-contradictory structure of knowledge.

Concepts rests on three essential elements. The first is valid definitions, meaning definitions that adhere to Aristotle's principles of definition. The second is examples of the units that fall under a concept, which ground each definition in concrete instances. The third is conceptual structures, which show how concepts and their units are integrated and differentiated.

The purpose of Concepts is to improve the acquisition of conceptual knowledge.

## Features in the prototype

- Capture a new concept with a term and a context
- Optionally write a definition while capturing; it is saved as the concept's stable definition, or as an earlier one if you turn off "Use as stable definition"
- Move through the capture fields with Return, which jumps from Term to Context to Definition
- Choose any context; it is free text, capitalized on save (for example, Physics, Biology, Swift), and defaults to General when left blank
- Get suggestions from contexts you have already used, and a warning before saving a duplicate term in the same context
- Search the concept library by term, context, or stable definition
- Open a concept's main view to read its stable definition and see its examples
- Keep several definitions per concept, with exactly one marked stable
- Add a definition as stable or as an earlier one, switch which definition is stable, and swipe to delete earlier definitions
- Add examples in three kinds: code, text, and image
  - Code examples appear in a syntax-highlighted block that follows the system light or dark appearance
  - Text examples support basic Markdown formatting: **bold**, *italic*, and - list items
  - Image examples come from the photo library and are resized to keep storage small
- Give each example a title and an optional note
- See which other concepts share an example ("Also in: …")
- Remove an example from a concept with a long-press menu; the example is deleted only when no other concept still uses it
- View a concept in one column on narrow screens, or in two panes on wide screens (iPhone Duo, iPhone in landscape, iPad)
- Edit a concept's term and context
- Archive a concept by swiping
- Persist data locally with SwiftData

## Screens

- **Library (`ContentView`):** searchable list of concepts; tapping a concept opens its main view.
- **Capture (`CaptureSheet`):** creates a concept with a term, a context, and an optional definition.
- **Main view (`ConceptMainView`):** term and context, the stable definition in a card that opens the Definitions Overview, the concept's examples as cards with a New button, a Conceptual Hierarchy card (a placeholder for now), and an Edit button. On wide screens, Definition and Conceptual Hierarchy share the left pane in equal halves, and Examples fill the right pane. On narrow screens, the sections stack in one scrolling column.
- **New Example (`AddExampleSheet`):** a title, a kind picker (Code, Text, Image), the content for that kind, and an optional note.
- **Example card (`ExampleCardView`):** shows one example according to its kind, with its note underneath.
- **Definitions Overview (`DefinitionsOverviewView`):** the stable definition at the top, earlier definitions below (newest first) with a Make Stable button, a New button, and swipe-to-delete on earlier definitions.
- **Edit (`ConceptDetailView`):** edits the term and context, and can add a stable definition and examples.

## Data model

- **Concept** holds only `id`, `term`, `context`, `createdAt`, `modifiedAt`, and `archivedAt`. The combination of term and context is unique.
- **Definition** holds all definition text: `id`, `text`, `isStable`, `createdAt`, `modifiedAt`, and its concept. The app keeps exactly one stable definition per concept, and the main view shows that one.
- **Example** belongs to concepts, not to definitions. It holds `id`, `title`, `kindRaw`, `bodyText` (code, or Markdown for text), `language`, `note`, `imageData` (stored outside the database file), `createdAt`, and `modifiedAt`.
- An example has one of three kinds: code, text, or image. The kind is stored as plain text (`kindRaw`) so it can be queried and filtered, and so it stays safe for future sync.
- **ConceptExample** links concepts and examples, so one example can belong to several concepts and one concept can have several examples. It also keeps each example's `order` within its concept.
- There is no fixed list of contexts. Users choose any context that fits their own knowledge.
- Development stages, genus, differentia, and notes were removed from Concept to keep the foundation simple. Genus and differentia may return later, likely on Definition.
- The store is local only (`cloudKitDatabase: .none`), because CloudKit sync does not support unique constraints.

## Version 1.0 essentials

The first version is complete when a user can independently create, define, relate, and organize concepts into a navigable hierarchy of knowledge grounded in concrete examples.

- **Library:** create, search, edit, and retrieve concepts
- **Definition:** identify the nature of a concept's units, and record its examples and references
- **Integration:** classify concepts into genus–species relationships, relate them, visualize the conceptual hierarchy, and identify epistemological dependencies

Definitions are governed by five principles: genus and differentia, reference, scope, fundamentality, and unit-economy (one economical sentence). Structured genus and differentia fields are a possible future addition.

The planned layout is a single column on iPhone. On iPhone Duo, closed is that same compact layout. Open, the searchable library sits beside the selected concept and its hierarchy, and the selection is kept when you fold or unfold.

Later additions include definition assessment, concept comparison, contradiction detection, active recall, learning analytics, AI assistance, knowledge sharing, and spatial visualization on Apple Vision Pro.

## Tech

- Swift 5
- SwiftUI
- SwiftData (local store)
- Swift Testing for unit tests
- CloudKit entitlements are included for iCloud sync; sync is not enabled in the app yet

The `Concepts` source folder is file-system synchronized with Xcode and organized into `App and Configuration`, `Models`, `Views`, and `Tests`.

## Build

1. Clone the repository.
2. Open `Concepts.xcodeproj` in Xcode 27 or later.
3. Select the **Concepts** scheme and an iOS 27 simulator or a connected device.
4. Press **Command-B** to build, **Command-R** to run, and **Command-U** to run the tests.

Data is stored on the device. Create a concept, quit and relaunch, and it should still be there.

## Continuous integration

The Xcode Cloud **Default** workflow builds the **Concepts** scheme for iOS and visionOS on every push to `main`, and runs the unit tests on an iPhone Duo simulator.

## Recent changes

- Add optional definition field to capture sheet
- Add image examples with photos picker
- Add two-pane ConceptMainView with example cards
- Add ExampleCardView with system-themed code block
- Restructure Example into code, text, and image kinds

## Status

Concepts is building its interactive prototype, working toward version 1.0. The model now centers on Concept, Definition, and Example. The main view, the Definitions Overview, and examples in three kinds work with real data, and the main view adapts to wide and narrow screens.

Still to build in the prototype:

- Define and build the conceptual hierarchy (genus–species classification, where a concept's genus is another concept), then replace the Conceptual Hierarchy placeholder with a view for navigating wider and narrower abstractions
- Add basic editing for image examples, such as rotate and crop
- Add a way to attach an existing example to another concept
- Slim the Edit screen now that the Definitions Overview handles definitions and the main view handles examples
- Epistemological dependencies and conceptual relationships
- A library-beside-concept layout for iPhone Duo when unfolded
- iCloud sync, then verified sync across devices
- Permanent delete, alongside archive

This project follows Apple's [Develop in Swift](https://developer.apple.com/tutorials/develop-in-swift) guidance.

## License

To be decided.
