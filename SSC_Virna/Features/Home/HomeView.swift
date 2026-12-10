//
//  HomeView.swift
//  SSC_Virna
//

import SwiftUI

// TODO: final art.
struct HomeView: View {
    @Environment(GameState.self) private var game

    var body: some View {
        VStack(spacing: 40) {
            Text("Moving Out")
                .font(Typography.title)
            PrimaryButton(action: .start) { game.start() }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground))
        .overlay(alignment: .topTrailing) {
            SettingsButton().padding(60)
        }
    }
}
