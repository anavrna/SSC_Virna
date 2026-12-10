//
//  ClosingSuitcaseView.swift
//  SSC_Virna
//

import SwiftUI

// TODO: suitcase closing animation.
struct ClosingSuitcaseView: View {
    @Environment(GameState.self) private var game

    var body: some View {
        Image("cenario2")
            .resizable()
            .scaledToFill()
            .ignoresSafeArea()
            .task {
                try? await Task.sleep(for: .seconds(2))
                game.finishClosing()
            }
    }
}
