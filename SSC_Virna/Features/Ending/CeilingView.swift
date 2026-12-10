//
//  CeilingView.swift
//  SSC_Virna
//

import SwiftUI

// TODO: zoom on the ceiling with glowing stars.
struct CeilingView: View {
    @Environment(GameState.self) private var game

    var body: some View {
        VStack(spacing: 32) {
            Text("You can't take everything with you.")
                .font(Typography.title)

            if !game.leftBehind.isEmpty {
                Text("Left behind: \(game.leftBehind.map(\.name).formatted())")
                    .font(Typography.body)
            }

            Text("Someday, your new place will be hard to leave too.")
                .font(Typography.body)

            PrimaryButton(action: .restart) { game.restart() }
        }
        .multilineTextAlignment(.center)
        .foregroundStyle(.white)
        .padding(80)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(red: 0.06, green: 0.07, blue: 0.16))
        .overlay(alignment: .topLeading) {
            BackButton().padding(60)
        }
    }
}
