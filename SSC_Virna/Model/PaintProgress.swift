//
//  PaintProgress.swift
//  SSC_Virna
//

import SwiftUI

/// Strokes painted over the room and how much "ink" is left.
/// Each found item unlocks more ink, so the room colors in little by little.
///
/// Points are normalized (0...1) to the room artwork, so strokes stay in place on any iPad size.
@Observable
final class PaintProgress {

    /// Ink unlocked per found item, in "artwork widths" of stroke length.
    static let inkPerItem: CGFloat = 1.5

    private(set) var strokes: [[CGPoint]] = []
    private(set) var inkAvailable: CGFloat = 0

    /// True right after new ink is unlocked, until the player starts painting with it.
    /// Drives the "Draw" hint.
    private(set) var hasFreshInk = false

    var hasInk: Bool { inkAvailable > 0 }

    func unlock() {
        inkAvailable += Self.inkPerItem
        hasFreshInk = true
    }

    func beginStroke(at point: CGPoint) {
        guard hasInk else { return }
        hasFreshInk = false
        strokes.append([point])
    }

    func continueStroke(to point: CGPoint) {
        guard hasInk, let last = strokes.last?.last else { return }
        let distance = hypot(point.x - last.x, point.y - last.y)
        inkAvailable = max(inkAvailable - distance, 0)
        strokes[strokes.count - 1].append(point)
    }

    func reset() {
        strokes = []
        inkAvailable = 0
        hasFreshInk = false
    }
}
