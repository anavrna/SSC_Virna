//
//  CollectibleItem.swift
//  SSC_Virna
//
//  Created by Vírna Carvalho on 08/12/26.
//

import SwiftUI

struct CollectibleItem: View {
    let item: Item
    let perform: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var glowing = false

    var body: some View {
        Button(action: perform) {
            Image(item.content.sceneImage)
                .resizable()
                .scaledToFit()
                .frame(width: item.content.roomWidth)
                .shadow(color: .white.opacity(glowing ? 0.9 : 0.35),
                        radius: glowing ? 16 : 6)
                .scaleEffect(glowing ? 1.04 : 1)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(item.name)
        .accessibilityHint(Text("Tap to see the memory"))
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) {
                glowing = true
            }
        }
    }
}
