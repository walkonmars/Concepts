//
//  CaptureSheet.swift
//  Concepts
//
//  Created by Marshall Walker on 11/11/26.
//

import SwiftUI
import SwiftData

// TODO: If concepts still aren't saving, make sure `.modelContainer(for: Concept.self)` is set at the app root (usually in the main App struct or Scene).

struct CaptureSheet: View {
    // Gives the view access to the database so it can save new entries.
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var term: String = ""
    @State private var context: String = ""
    
    var body: some View {
        NavigationStack {
            Form {
                TextField("Term", text: $term)
                    .textInputAutocapitalization(.never)
                TextField("Context", text: $context)
                  
            }
            .navigationTitle("New Concept")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveConcept()
                    }
                    .disabled(term.isEmpty || context.isEmpty)
                }
            }
        }
    }
    
    /// Saves a new Concept to the SwiftData model. Prints errors if saving fails.
    private func saveConcept() {
        let newConcept = Concept(term: term, context: context)
        modelContext.insert(newConcept)
        do {
            try modelContext.save()
            dismiss()
        } catch {
            print("Failed to save concept: \(error.localizedDescription)")
        }
    }
}

#Preview {
    CaptureSheet()
        .modelContainer(for: Concept.self, inMemory: true)
}
