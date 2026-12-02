# Concepts

Concepts helps individuals form, define, and integrate concepts into a systematic, noncontradictory body of knowledge grounded in reality.

Knowledge is often recorded as isolated definitions, notes, and propositions, without the conceptual relationships and epistemological dependencies that connect them. Concepts is built to close that gap. You define a concept by its genus and differentia, record the concrete units it subsumes, and, as the app grows, place it in a hierarchy you can navigate and trace back to its foundations in reality.

## Features in the prototype

- Capture a new concept with its term and context
- Search the concept library and filter by development stage (Captured, Defined, Classified, Developed)
- Write a structured definition with a genus and a differentia
- Edit a concept's term, context, definition, genus, differentia, and notes as understanding develops
- Record concrete examples (units) for a concept
- Keep a history of definition changes, each with a justification
- Archive a concept by swiping
- Persist data locally with SwiftData

## Version 1.0 essentials

The first version is complete when a user can independently create, define, relate, and organize concepts into a navigable hierarchy of knowledge grounded in concrete examples.

- **Library:** create, search, edit, and retrieve concepts
- **Definition:** identify the nature of a concept's units by genus and differentia, and record its examples and references
- **Integration:** classify concepts into genus–species relationships, relate them, visualize the conceptual hierarchy, and identify epistemological dependencies

Definitions are governed by five principles: genus and differentia, reference, scope, fundamentality, and unit-economy (one economical sentence).

The planned layout is a single column on iPhone. On iPhone Duo, closed is that same compact layout. Open, the searchable library sits beside the selected concept and its hierarchy, and the selection is kept when you fold or unfold.

Example from the design: *Man* is defined as a rational animal (genus *Animal*, differentia *rational*), with units Aristotle and Socrates, in the hierarchy Existent, Entity, Living entity, Animal, Man.

Later additions include definition assessment, concept comparison, contradiction detection, active recall, learning analytics, AI assistance, knowledge sharing, and spatial visualization on Apple Vision Pro.

## Tech

- Swift 5
- SwiftUI
- SwiftData
- CloudKit entitlements are included for iCloud sync; sync is not enabled in the app yet

Bundle ID: `com.marshallwalker.Concepts`. Deployment target: iOS 27.0. Destinations: iPhone, iPad, and Apple Vision Pro.

## Build

1. Clone the repository.
2. Open `Concepts.xcodeproj` in Xcode 27 or later.
3. Select the **Concepts** scheme and an iOS 27 simulator or a connected device.
4. Press **Command-B** to build, **Command-R** to run, and **Command-U** to run the tests.

Data is stored on the device. Create a concept, quit and relaunch, and it should still be there.

## Continuous integration

Xcode Cloud builds the **Concepts** scheme for iOS and visionOS on `main`, and runs the unit tests on an iPhone Duo simulator.

## Status

Concepts is in early Design (phase 02 of Definition, Design, Development, and Production), working toward version 1.0. Feature organization, screen sketches, and navigation are done. Next come the interactive prototype, user testing, the data model and persistence design, and an implementation plan.

Still to build in the prototype:

- Genus–species classification, where a concept's genus is another concept
- A Hierarchy screen for navigating wider and narrower abstractions
- Epistemological dependencies and conceptual relationships
- An adaptive layout for iPhone Duo, closed and unfolded
- iCloud sync, then verified sync across devices
- Permanent delete, alongside archive

This project follows Apple's [Develop in Swift](https://developer.apple.com/tutorials/develop-in-swift) guidance.

## License

To be decided.
