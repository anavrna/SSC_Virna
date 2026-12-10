//
//  Pulse.swift
//  SSC_Virna
//

import SwiftUI

/// The soft breathing used by primary buttons and other tappable things in the scene.
struct Pulse: ViewModifier {
    var scale: CGFloat = 1.01

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content.phaseAnimator([false, true]) { view, big in
            view.scaleEffect(big && !reduceMotion ? scale : 1)
        } animation: { _ in
            reduceMotion ? nil : .easeInOut(duration: 1.2)
        }
    }
}

extension View {
    func pulse(scale: CGFloat = 1.01) -> some View {
        modifier(Pulse(scale: scale))
    }
}
