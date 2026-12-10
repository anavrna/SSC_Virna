//
//  IntroView.swift
//  SSC_Virna
//

import SwiftUI

// TODO: illustration of the girl walking through the door.
struct IntroView: View {
    @Environment(GameState.self) private var game

    var body: some View {
        VStack(spacing: 40) {
            Text("Finally, it's moving day.")
                .font(Typography.title)
            PrimaryButton(action: .explore) { game.explore() }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground))
        .overlay(alignment: .topLeading) {
            BackButton().padding(60)
        }
        .overlay(alignment: .topTrailing) {
            SettingsButton().padding(60)
        }
    }
}
