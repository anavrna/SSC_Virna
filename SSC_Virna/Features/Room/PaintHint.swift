//
//  PaintHint.swift
//  SSC_Virna
//

import SwiftUI

/// "Draw" hint with the hand animation. Doesn't block touches, so the first stroke
/// can start right on top of it, and the room hides it as soon as painting starts.
struct PaintHint: View {
    var handSize: CGFloat = 150

    var body: some View {
        ZStack {
            Color.black.opacity(0.35)

            VStack(spacing: 8) {
                LoopingVideo(name: "paint", blackIsTransparent: true)
                    .frame(width: handSize, height: handSize * 414 / 378)

                Text("Draw")
                    .font(Typography.instruction)
                    .foregroundStyle(.white)
            }
        }
        .allowsHitTesting(false)
        .accessibilityElement()
        .accessibilityLabel(Text("Drag your finger over the room to paint it"))
    }
}
