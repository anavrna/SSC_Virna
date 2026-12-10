//
//  PaintProgress.swift
//  SSC_Virna
//

import SwiftUI

/// Strokes painted over the room and how much "ink" is left.
///
/// Ink is spent on **new area**: the room is split into a grid of small cells, and only cells
/// the brush touches for the first time cost ink. Painting over an area already painted is free.
///
/// Ink comes from the items kept in the suitcase: each one is worth `inkPerItem`.
/// Taking an item out takes its ink away too, so with an empty suitcase you can't paint.
/// What was already painted stays painted.
///
/// Points are normalized (0...1) to the room artwork, so strokes stay in place on any iPad size.
@Observable
final class PaintProgress {

    /// Fraction of the room's area each kept item lets you paint.
    static let inkPerItem: CGFloat = 0.3

    /// Brush diameter, as a fraction of the artwork width.
    static let brushWidth: CGFloat = 0.1

    /// Height / width of the room artwork (cenario1 is 2760 × 2069).
    private static let artworkAspect: CGFloat = 2069 / 2760

    // Coverage grid: square cells, `columns` across the artwork width.
    private static let columns = 120
    private static let rows = Int((CGFloat(columns) * artworkAspect).rounded())
    private static let totalCells = CGFloat(columns * rows)

    private(set) var strokes: [[CGPoint]] = []
    @ObservationIgnored private var covered = Set<Int>()
    private var allowance: CGFloat = 0
    /// Fraction of the room already painted.
    private(set) var used: CGFloat = 0

    /// True right after the allowance grows, until the player starts painting. Drives the "Draw" hint.
    private(set) var hasFreshInk = false

    var inkAvailable: CGFloat { max(allowance - used, 0) }
    var hasInk: Bool { inkAvailable > 0.0001 }
    var hasPainted: Bool { !strokes.isEmpty }

    /// 0...1, how full the ink bar is.
    var inkFraction: CGFloat { allowance > 0 ? inkAvailable / allowance : 0 }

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

    /// True while a finger is down painting. The room uses it to ignore taps on the
    /// suitcase and items, so a stroke never opens something by accident.
    private(set) var isDrawing = false

    func endStroke() { isDrawing = false }

    func beginStroke(at point: CGPoint) {
        guard hasInk else { return }
        isDrawing = true
        hasFreshInk = false
        strokes.append([point])
        stamp(from: point, to: point)
    }

    func continueStroke(to point: CGPoint) {
        guard hasInk, let last = strokes.last?.last else { return }
        strokes[strokes.count - 1].append(point)
        stamp(from: last, to: point)
    }

    func reset() {
        strokes = []
        covered = []
        allowance = 0
        used = 0
        hasFreshInk = false
        isDrawing = false
    }

    // MARK: Coverage

    /// Marks every cell under the brush along the segment. Only new cells cost ink.
    private func stamp(from a: CGPoint, to b: CGPoint) {
        let cellSize = 1 / CGFloat(Self.columns)                 // in artwork widths
        let radius = Self.brushWidth / 2
        // Work in "artwork width" units on both axes so cells and brush are round/square.
        let ax = a.x, ay = a.y * Self.artworkAspect
        let bx = b.x, by = b.y * Self.artworkAspect

        let length = hypot(bx - ax, by - ay)
        let steps = max(Int(length / cellSize), 1)
        var newCells = 0

        for step in 0...steps {
            let t = CGFloat(step) / CGFloat(steps)
            let cx = ax + (bx - ax) * t
            let cy = ay + (by - ay) * t

            let minCol = max(Int((cx - radius) / cellSize), 0)
            let maxCol = min(Int((cx + radius) / cellSize), Self.columns - 1)
            let minRow = max(Int((cy - radius) / cellSize), 0)
            let maxRow = min(Int((cy + radius) / cellSize), Self.rows - 1)
            guard minCol <= maxCol, minRow <= maxRow else { continue }

            for row in minRow...maxRow {
                for col in minCol...maxCol {
                    let px = (CGFloat(col) + 0.5) * cellSize
                    let py = (CGFloat(row) + 0.5) * cellSize
                    guard hypot(px - cx, py - cy) <= radius else { continue }
                    if covered.insert(row * Self.columns + col).inserted {
                        newCells += 1
                    }
                }
            }
        }

        if newCells > 0 {
            used = min(used + CGFloat(newCells) / Self.totalCells, max(allowance, used))
        }
    }
}
