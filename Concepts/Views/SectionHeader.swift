//
//  SectionHeader.swift
//  Concepts
//

import SwiftUI

// The title above a section's cards, with an optional control on the right.
struct SectionHeader<Trailing: View>: View {
    let title: String
    @ViewBuilder let trailing: Trailing

    init(_ title: String, @ViewBuilder trailing: () -> Trailing) {
        self.title = title
        self.trailing = trailing()
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .font(.title3.bold())
                .accessibilityAddTraits(.isHeader)
            Spacer()
            trailing
        }
    }
}

extension SectionHeader where Trailing == EmptyView {
    init(_ title: String) {
        self.title = title
        self.trailing = EmptyView()
    }
}

#Preview {
    VStack(alignment: .leading, spacing: 24) {
        SectionHeader("Definition")
        SectionHeader("Structure") {
            Image(systemName: "chevron.left.forwardslash.chevron.right")
        }
    }
    .padding()
}
