# Concepts

Concepts is an epistemological tool designed to help individuals form, define, learn, and integrate concepts into conceptual structures.

Conceptual knowledge is both contextual and hierarchical, imposing two fundamental epistemological responsibilities on the individual: integration and reduction. Concepts facilitates these processes by representing conceptual structures through interactive visual artifacts that make concepts, their relationships, and their epistemological dependencies perceptually accessible.

Through these artifacts, individuals can examine their knowledge, identify gaps and contradictions, establish relationships between concepts, and trace abstractions to their foundations in perceptual reality.

The ultimate purpose of Concepts is to facilitate the acquisition and integration of conceptual knowledge into an increasingly extensive, precise, and noncontradictory understanding of reality.

## Features in the prototype

- Capture a new concept with a term and a context
- Choose any context; it is free text, capitalized on save (for example, Physics, Biology, Swift), and defaults to General when left blank
- Get suggestions from contexts you have already used, and a warning before saving a duplicate term in the same context
- Search the concept library by term, context, or stable definition
- Open a concept's main view to read its stable definition
- Keep several definitions per concept, with exactly one marked stable
- Add a definition as stable or as an earlier one, switch which definition is stable, and swipe to delete earlier definitions
- Edit a concept's term and context
- Record concrete examples (units) for a concept from the edit screen
- Archive a concept by swiping
- Persist data locally with SwiftData

## Screens

- **Library (`ContentView`):** searchable list of concepts; tapping a concept opens its main view.
- **Main view (`ConceptMainView`):** term and context, the stable definition in a box that opens the Definitions Overview, placeholders for Example and Conceptual Hierarchy, and an Edit button.
- **Definitions Overview (`DefinitionsOverviewView`):** the stable definition at the top, earlier definitions below (newest first) with a Make Stable button, a New button, and swipe-to-delete on earlier definitions.
- **Edit (`ConceptDetailView`)** and **Capture (`CaptureSheet`):** editing and creating concepts.

## Data model

- **Concept** holds only `id`, `term`, `context`, `createdAt`, `modifiedAt`, and `archivedAt`. The combination of term and context is unique.
- **Definition** holds all definition text: `id`, `text`, `isStable`, `createdAt`, `modifiedAt`, and its concept. The app keeps exactly one stable definition per concept, and the main view shows that one.
- There is no fixed list of contexts. Users choose any context that fits their own knowledge.
- Development stages, genus, differentia, and notes were removed from Concept to keep the foundation simple. Genus and differentia may return later, likely on Definition.
- Where examples belong (on Concept, on Definition, or as their own entity) is still an open design question; the main view shows a placeholder for now.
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

- Silence unused withAnimation results
- Add DefinitionsOverviewView with stable switching
- Add ConceptMainView
- Restructure model: Definition entity, slim Concept, local-only store, new tests

## Status

Concepts is building its interactive prototype, working toward version 1.0. The model now centers on Concept and Definition, and the main view and Definitions Overview from the screen sketches work with real data.

Still to build in the prototype:

- Define and build the conceptual hierarchy (genus–species classification, where a concept's genus is another concept), then a Hierarchy view for navigating wider and narrower abstractions
- Decide where examples live, then replace the Example placeholder
- Slim the Edit screen now that the Definitions Overview handles definitions
- Epistemological dependencies and conceptual relationships
- An adaptive layout for iPhone Duo, closed and unfolded
- iCloud sync, then verified sync across devices
- Permanent delete, alongside archive

This project follows Apple's [Develop in Swift](https://developer.apple.com/tutorials/develop-in-swift) guidance.

## License

To be decided.
