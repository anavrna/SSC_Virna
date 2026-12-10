//
//  CircleButton.swift
//  SSC_Virna
//
//  Created by Vírna Carvalho on 09/12/26.
//

import SwiftUI

struct CircleButton: View {
    let symbol: String
    let label: String
    var diameter: CGFloat = 75
    var symbolSize: CGFloat = 42
    var paper: String = "paper3"
    let perform: () -> Void

    var body: some View {
        Button(action: perform) {
            ZStack {
                Image(paper)
                    .resizable()
                    .scaledToFit()

                Image(symbol)
                    .resizable()
                    .frame(width: symbolSize, height: symbolSize)
            }
            .frame(width: diameter, height: diameter)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

/// The back button every scene shows in the top-left corner. Hidden when the phase has no way back.
struct BackButton: View {
    @Environment(GameState.self) private var game

    var body: some View {
        if game.previousPhase != nil {
            CircleButton(symbol: "leftArrow", label: String(localized: "Back")) {
                game.goBack()
            }
        }
    }
}

/// The settings button every scene shows in the top-right corner.
struct SettingsButton: View {
    @Environment(\.openSettings) private var openSettings

    var body: some View {
        CircleButton(symbol: "config", label: String(localized: "Settings")) {
            openSettings()
        }
    }
}
