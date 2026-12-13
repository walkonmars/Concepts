# Concepts

Concepts is a personal knowledge management tool designed to help individuals form, define, and integrate their concepts into a non-contradictory structure of knowledge.

Concepts rests on three essential elements. The first is valid definitions, meaning definitions that adhere to Aristotle's principles of definition. The second is examples of the units that fall under a concept, which ground each definition in concrete instances. The third is conceptual structures, which show how concepts and their units are integrated and differentiated.

The purpose of Concepts is to improve the acquisition of conceptual knowledge.

## Features in the prototype

- Capture a new concept with a term and a context
- Optionally write a definition while capturing; it is saved as the concept's stable definition, or as an earlier one if you turn off "Use as stable definition"
- Move through the capture fields with Return, which jumps from Term to Context to Definition
- Choose any context; it is capitalized on save (for example, Physics, Biology, Swift) and defaults to General when left blank
- Organize contexts into a hierarchy (for example, Swift inside Programming) with loop protection
- Get suggestions from contexts you have already used, and a warning before saving a duplicate term in the same context
- Search the concept library by term, context, or stable definition
- Open a concept's main view to read its stable definition, inspect its hierarchy, and see its examples
- Classify concepts into genus–species hierarchies with a mini tree showing a concept's genus, siblings, and own kinds; tap any other node to open that concept
- Record whole–constituent relationships ("Composed of") as tappable chips underneath the tree, with loop protection
- Open the full **Ladder** screen (`</>`) to view the chain from the top of a concept's ladder down to itself and insert concepts between rungs with confirmation
- Create a new concept directly from any hierarchy picker ("New Concept…") with the context prefilled
- Enforce hierarchy rules: links stay within the same context or an ancestor context, and self-links or loops are blocked with an explanation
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
- Persist data locally with SwiftData and sync across devices via private iCloud (CloudKit)

## Screens

- **Library (`ContentView`):** searchable list of concepts, with a folder button for managing contexts and a `+` button for capturing a new concept. Tapping a concept opens its main view.
- **Capture (`CaptureSheet`):** creates a concept with a term, a context (optionally prefilled when launched from a picker), and an optional definition.
- **Contexts (`ContextSheet`):** lists all contexts and lets you set which parent context each sits inside, blocking loops.
- **Main view (`ConceptMainView`):** term and context, the stable definition in a card that opens the Definitions Overview, the **Hierarchy** card (mini tree, Set/Change genus button, `</>` button for the full Ladder, and Composed of chips), the concept's examples as cards with a New button, and an Edit button. On wide screens, Definition and Hierarchy share the left pane in equal halves, and Examples fill the right pane. On narrow screens, the sections stack in one scrolling column.
- **Hierarchy tree (`HierarchyTreeView`):** renders a concept's genus on top, the highlighted concept among its siblings, and its own species below.
- **Genus picker (`GenusPickerSheet`):** searchable picker for a concept's genus, filtered to the same or ancestor contexts, greying out loops with a reason, with "Remove genus" and "New Concept…".
- **Constituents picker (`ConstituentsPickerSheet`):** searchable multi-select picker for "Composed of" links, with loop protection and "New Concept…".
- **Ladder (`LadderView`):** full genus chain from the top of a concept's ladder down to itself, with `+` buttons between rungs to splice in an existing or newly created concept after confirmation.
- **New Example (`AddExampleSheet`):** a title, a kind picker (Code, Text, Image), the content for that kind, and an optional note.
- **Example card (`ExampleCardView`):** shows one example according to its kind, with its note underneath.
- **Definitions Overview (`DefinitionsOverviewView`):** the stable definition at the top, earlier definitions below (newest first) with a Make Stable button, a New button, and swipe-to-delete on earlier definitions.
- **Edit (`ConceptDetailView`):** edits the term and context, and can add a stable definition and examples.

## Data model

- **Concept** holds `id`, `term`, `createdAt`, `modifiedAt`, `archivedAt`, its `conceptContext`, hierarchy links (`genus`/`species` and `constituents`/`wholes`), `definitions`, and `conceptExamples`. Duplicate term-and-context prevention is enforced in the UI so the schema remains CloudKit-compatible.
- **ConceptContext** holds `id`, `name`, `createdAt`, nested context links (`parent`/`children`), and its `concepts`. There is no fixed list of contexts; users create and nest whatever contexts fit their knowledge.
- **Definition** holds all definition text: `id`, `text`, `isStable`, `createdAt`, `modifiedAt`, and its concept. The app keeps exactly one stable definition per concept, and the main view shows that one.
- **Example** belongs to concepts, not to definitions. It holds `id`, `title`, `kindRaw`, `bodyText` (code, or Markdown for text), `language`, `note`, `imageData` (stored externally so large images stay fast and sync as CloudKit assets), `createdAt`, and `modifiedAt`.
- An example has one of three kinds: code, text, or image. The kind is stored as plain text (`kindRaw`) so it can be queried, filtered, and synced cleanly.
- **ConceptExample** links concepts and examples, so one example can belong to several concepts and one concept can have several examples. It also keeps each example's `order` within its concept.
- The app store uses private CloudKit sync (`cloudKitDatabase: .private("iCloud.marshallwalker.Concepts")`); unit tests use an in-memory local store (`cloudKitDatabase: .none`).

## Version 1.0 essentials

The first version is complete when a user can independently create, define, relate, and organize concepts into a navigable hierarchy of knowledge grounded in concrete examples.

- **Library:** create, search, edit, and retrieve concepts
- **Definition:** identify the nature of a concept's units, and record its examples and references
- **Integration:** classify concepts into genus–species relationships, relate them, visualize the conceptual hierarchy, and identify epistemological dependencies

Definitions are governed by five principles: genus and differentia, reference, scope, fundamentality, and unit-economy (one economical sentence). Structured differentia fields are a possible future addition.

The planned layout is a single column on iPhone. On iPhone Duo, closed is that same compact layout. Open, the searchable library sits beside the selected concept and its hierarchy, and the selection is kept when you fold or unfold.

Later additions include definition assessment, concept comparison, contradiction detection, active recall, learning analytics, AI assistance, knowledge sharing, and spatial visualization on Apple Vision Pro.

## Tech

- Swift 5
- SwiftUI
- SwiftData with private CloudKit iCloud sync
- Swift Testing (12 unit tests covering normalization, definitions, nested contexts, genus/constituent loop guards, and ladder insertion)
- CloudKit entitlements and remote-notification background mode configured for private iCloud sync

The `Concepts` source folder is file-system synchronized with Xcode and organized into `App and Configuration`, `Models`, `Views`, and `Tests`.

## Build

1. Clone the repository.
2. Open `Concepts.xcodeproj` in Xcode 27 or later.
3. Select the **Concepts** scheme and an iOS 27 simulator or a connected device.
4. Press **Command-B** to build, **Command-R** to run, and **Command-U** to run the tests.

Data is stored locally on the device and syncs automatically to your private iCloud database when signed into an Apple Account.

## Continuous integration

The Xcode Cloud **Default** workflow builds the **Concepts** scheme for iOS and visionOS on every push to `main`, and runs the unit tests on an iPhone Duo simulator.

## Recent changes

- Enable private CloudKit iCloud sync and retire `#Unique` and the legacy `context` string
- Add unit tests for context, genus, constituent, and ladder rules
- Add "New Concept…" creation in hierarchy pickers and rung-insert confirmation
- Add full Ladder screen (`LadderView`) with rung insertion between concepts
- Add Composed of row and constituents picker with loop guard
- Add Contexts sheet (`ContextSheet`) to set context parents with loop guard
- Add Hierarchy tree card (`HierarchyTreeView`) and genus picker (`GenusPickerSheet`)
- Add `ConceptContext` model and hierarchy links on `Concept`

## Status

Concepts is building its interactive prototype, working toward version 1.0. The model centers on `Concept`, `ConceptContext`, `Definition`, and `Example`. Definitions, three kinds of examples, nested contexts, genus–species trees, Composed of links, the full Ladder screen, unit tests, and private CloudKit iCloud sync are all working with real data.

Still to build in the prototype:

- Add basic editing for image examples, such as rotate and crop
- Add a way to attach an existing example to another concept
- Slim the Edit screen now that the Definitions Overview handles definitions and the main view handles examples
- Epistemological dependencies and additional conceptual relationships
- A library-beside-concept layout for iPhone Duo when unfolded
- Permanent delete, alongside archive
- Multi-device sync verification across physical hardware


## License

To be decided.
