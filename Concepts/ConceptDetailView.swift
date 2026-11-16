//
//  ConceptDetailView.swift
//  Concepts
//
//  Created by Marshall Walker on 11/11/26.
//

import SwiftUI
import SwiftData

struct ConceptDetailView: View {
    @Bindable var concept: Concept
    
    var body: some View {
        Form {
            Section("Core") {
                TextField("Term", text: $concept.term)
                TextField("Context", text: $concept.context)
            }
            
            Section("Development") {
                TextField("Definition", text: $concept.definitionText)
                TextField("Genus", text: $concept.genus)
                TextField("Differentia", text: $concept.differentia)
            }
            
            Section("Notes") {
                TextEditor(text: $concept.notes)
                    .frame(minHeight: 100)
            }
        }
        .navigationTitle(concept.term)
        .navigationBarTitleDisplayMode(.inline)
    }
}


