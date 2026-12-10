//
//  SuitcaseGridGeometry.swift
//  SSC_Virna
//

import SwiftUI

/// Converts between grid cells and screen points.
struct SuitcaseGridGeometry {
    let rect: CGRect
    let columns: Int
    let rows: Int

    var cellWidth: CGFloat { rect.width / CGFloat(columns) }
    var cellHeight: CGFloat { rect.height / CGFloat(rows) }

    var toleranceArea: CGRect {
        rect.insetBy(dx: -cellWidth * 0.5, dy: -cellHeight * 0.5)
    }

    func rect(origin: GridPosition, size: GridSize) -> CGRect {
        CGRect(
            x: rect.minX + CGFloat(origin.column) * cellWidth,
            y: rect.minY + CGFloat(origin.row) * cellHeight,
            width: CGFloat(size.columns) * cellWidth,
            height: CGFloat(size.rows) * cellHeight
        )
    }

    func center(of placed: PlacedItem) -> CGPoint {
        let r = rect(origin: placed.origin, size: placed.occupiedSize)
        return CGPoint(x: r.midX, y: r.midY)
    }

    func origin(forCenter center: CGPoint, size: GridSize) -> GridPosition {
        let column = Int(((center.x - rect.minX) / cellWidth - CGFloat(size.columns) / 2).rounded())
        let row = Int(((center.y - rect.minY) / cellHeight - CGFloat(size.rows) / 2).rounded())
        return GridPosition(
            column: min(max(column, 0), max(columns - size.columns, 0)),
            row: min(max(row, 0), max(rows - size.rows, 0))
        )
    }
}

/// An item being dragged from the paper list toward the suitcase.
struct ItemDrag: Equatable {
    var item: Item
    var center: CGPoint
    var rotation: Rotation = .zero
    var target: GridPosition?
    var isValid: Bool = false

    var occupiedSize: GridSize {
        item.content.gridSize.applying(rotation)
    }
}
