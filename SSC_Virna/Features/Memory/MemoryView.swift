//
//  MemoryView.swift
//  SSC_Virna
//
//  Created by Vírna Carvalho on 08/12/26.
//

import SwiftUI

struct MemoryView: View {
    let item: Item

    @Environment(GameState.self) private var game

    private let backgroundBlur: CGFloat = 14
    private let sceneName = "cenario1"

    var body: some View {
        ZStack {
            Image(sceneName)
                .resizable()
                .scaledToFill()
                .blur(radius: backgroundBlur, opaque: true)
                .drawingGroup()
                .ignoresSafeArea()

            Color.black.opacity(0.18)
                .ignoresSafeArea()

            HStack(alignment: .center, spacing: 70) {
                MemoryPaper(item: item)
                    .padding(.leading, 100)

                Item3DModel(item: item)
                    .ignoresSafeArea()
            }
        }
        .overlay(alignment: .topLeading) {
            BackButton().padding(60)
        }
        .overlay(alignment: .topTrailing) {
            SettingsButton().padding(60)
        }
        .overlay(alignment: .bottomTrailing) {
            PrimaryButton(action: .pack) { game.pack(item) }
                .padding(60)
        }
    }
}
