//
//  PaintProgress.swift
//  SSC_Virna
//

import SwiftUI

/// Strokes painted over the room and how much "ink" is left.
///
/// Ink comes from the items kept in the suitcase: each one is worth `inkPerItem`.
/// Taking an item out takes its ink away too, so with an empty suitcase you can't paint.
/// What was already painted stays painted.
///
/// Points are normalized (0...1) to the room artwork, so strokes stay in place on any iPad size.
@Observable
final class PaintProgress {

    /// Ink per kept item, in "artwork widths" of stroke length.
    static let inkPerItem: CGFloat = 1.5

    private(set) var strokes: [[CGPoint]] = []
    private var allowance: CGFloat = 0
    private var used: CGFloat = 0

    /// True right after the allowance grows, until the player starts painting. Drives the "Draw" hint.
    private(set) var hasFreshInk = false

    var inkAvailable: CGFloat { max(allowance - used, 0) }
    var hasInk: Bool { inkAvailable > 0 }

    /// Called with how many items are in the suitcase when the player leaves it.
    func update(keptItems count: Int) {
        let new = CGFloat(count) * Self.inkPerItem
        if new > allowance {
            hasFreshInk = true
        } else if new < allowance {
            hasFreshInk = false
        }
        allowance = new
    }

    func beginStroke(at point: CGPoint) {
        guard hasInk else { return }
        hasFreshInk = false
        strokes.append([point])
    }

    func continueStroke(to point: CGPoint) {
        guard hasInk, let last = strokes.last?.last else { return }
        let distance = hypot(point.x - last.x, point.y - last.y)
        used = min(used + distance, allowance)
        strokes[strokes.count - 1].append(point)
    }

    func reset() {
        strokes = []
        allowance = 0
        used = 0
        hasFreshInk = false
    }
}
