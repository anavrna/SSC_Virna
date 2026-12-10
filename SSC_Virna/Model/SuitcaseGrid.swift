//
//  SuitcaseGrid.swift
//  SSC_Virna
//
//  Created by Vírna Carvalho on 09/12/26.
//

import Foundation

struct GridPosition: Hashable, Codable, Sendable {
    var column: Int
    var row: Int
}

struct GridSize: Hashable, Codable, Sendable {
    var columns: Int
    var rows: Int

    func applying(_ rotation: Rotation) -> GridSize {
        rotation.swapsAxes ? GridSize(columns: rows, rows: columns) : self
    }
}

enum Rotation: Int, Codable, CaseIterable, Sendable {
    case zero = 0
    case ninety = 90
    case oneEighty = 180
    case twoSeventy = 270

    var swapsAxes: Bool { self == .ninety || self == .twoSeventy }

    var degrees: Double { Double(rawValue) }

    var next: Rotation {
        switch self {
        case .zero: .ninety
        case .ninety: .oneEighty
        case .oneEighty: .twoSeventy
        case .twoSeventy: .zero
        }
    }
}

struct PlacedItem: Identifiable, Hashable, Sendable {
    let id: UUID
    var item: Item
    var origin: GridPosition
    var rotation: Rotation

    init(id: UUID = UUID(), item: Item, origin: GridPosition, rotation: Rotation = .zero) {
        self.id = id
        self.item = item
        self.origin = origin
        self.rotation = rotation
    }

    var occupiedSize: GridSize {
        item.content.gridSize.applying(rotation)
    }

    var cells: [GridPosition] {
        let size = occupiedSize
        return (0..<size.rows).flatMap { row in
            (0..<size.columns).map { column in
                GridPosition(column: origin.column + column, row: origin.row + row)
            }
        }
    }
}

/// Pure puzzle logic of the suitcase: what fits where. No UI here.
@Observable
final class SuitcaseGrid {

    let columns: Int
    let rows: Int

    private(set) var items: [PlacedItem] = []

    init(columns: Int = 6, rows: Int = 4) {
        self.columns = columns
        self.rows = rows
    }

    func item(with id: UUID) -> PlacedItem? {
        items.first { $0.id == id }
    }

    func contains(_ item: Item) -> Bool {
        items.contains { $0.item == item }
    }

    func fits(size: GridSize, at origin: GridPosition, ignoring id: UUID? = nil) -> Bool {
        guard origin.column >= 0,
              origin.row >= 0,
              origin.column + size.columns <= columns,
              origin.row + size.rows <= rows
        else { return false }

        var occupied = Set<GridPosition>()
        for placed in items where placed.id != id {
            occupied.formUnion(placed.cells)
        }

        for row in 0..<size.rows {
            for column in 0..<size.columns {
                let cell = GridPosition(column: origin.column + column, row: origin.row + row)
                if occupied.contains(cell) { return false }
            }
        }
        return true
    }

    @discardableResult
    func place(_ item: Item, at origin: GridPosition, rotation: Rotation = .zero) -> PlacedItem? {
        let size = item.content.gridSize.applying(rotation)
        guard !contains(item), fits(size: size, at: origin) else { return nil }
        let placed = PlacedItem(item: item, origin: origin, rotation: rotation)
        items.append(placed)
        return placed
    }

    @discardableResult
    func move(_ id: UUID, to origin: GridPosition) -> Bool {
        guard let index = items.firstIndex(where: { $0.id == id }) else { return false }
        guard fits(size: items[index].occupiedSize, at: origin, ignoring: id) else { return false }
        items[index].origin = origin
        return true
    }

    @discardableResult
    func rotate(_ id: UUID) -> Bool {
        guard let index = items.firstIndex(where: { $0.id == id }) else { return false }
        let current = items[index]
        let newRotation = current.rotation.next
        let newSize = current.item.content.gridSize.applying(newRotation)
        let oldSize = current.occupiedSize

        let candidates = [
            GridPosition(column: current.origin.column + (oldSize.columns - newSize.columns) / 2,
                         row: current.origin.row + (oldSize.rows - newSize.rows) / 2),
            current.origin,
            GridPosition(column: min(current.origin.column, columns - newSize.columns),
                         row: min(current.origin.row, rows - newSize.rows))
        ]

        for candidate in candidates where fits(size: newSize, at: candidate, ignoring: id) {
            items[index].rotation = newRotation
            items[index].origin = candidate
            return true
        }
        return false
    }

    func remove(_ id: UUID) {
        items.removeAll { $0.id == id }
    }

    func removeAll() {
        items.removeAll()
    }
}
