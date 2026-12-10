//
//  RoomSuitcase.swift
//  SSC_Virna
//

import SwiftUI

/// The colored suitcase drawn over the room once something is packed. Tapping it opens the suitcase.
struct RoomSuitcase: View {
    let perform: () -> Void

    var body: some View {
        Button(action: perform) {
            Image("malaColorida")
                .resizable()
                .scaledToFit()
                .pulse()
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text("Suitcase"))
        .accessibilityHint(Text("Tap to open the suitcase"))
    }
}
