//
//  GameState.swift
//  SSC_Virna
//
//  Created by Vírna Carvalho on 09/12/26.
//

import SwiftUI

/// In-memory state of one play session. Every session starts from zero, so nothing is persisted.
@Observable
final class GameState {

    var phase: GamePhase = .home {
        didSet {
            if oldValue == .suitcase && phase != .suitcase {
                updateInk()
            }
        }
    }
    let suitcase = SuitcaseGrid(columns: 6, rows: 4)
    let paint = PaintProgress()

    /// Items in the order they were found.
    private(set) var foundItems: [Item] = []

    init() {
        #if DEBUG
        // Launch with `-startInRoomWithPaint` to skip straight to painting.
        if ProcessInfo.processInfo.arguments.contains("-startInRoomWithPaint") {
            foundItems = [.necklace]
            suitcase.place(.necklace, at: GridPosition(column: 0, row: 0))
            paint.update(keptItems: suitcase.items.count)
            phase = .room
        }
        #endif
    }

    // MARK: Derived

    var isTutorial: Bool { foundItems.isEmpty }

    var hasPackedItems: Bool { !suitcase.items.isEmpty }

    /// "Close" needs at least one item in the suitcase and a bit of the room painted.
    var canCloseSuitcase: Bool { hasPackedItems && paint.hasPainted }

    /// An item only leaves the room once it's actually inside the suitcase.
    /// Taking it out of the suitcase (or never placing it) puts it back in the room.
    var itemsLeftInRoom: [Item] {
        Item.inRoom.filter { !suitcase.contains($0) }
    }

    var leftBehind: [Item] {
        foundItems.filter { !suitcase.contains($0) }
    }

    /// Where the back button leads from each phase. `nil` = no back button.
    var previousPhase: GamePhase? {
        switch phase {
        case .home, .intro, .closingSuitcase: nil
        case .room: isTutorial ? nil : .suitcase
        case .memory: .room
        case .suitcase:
            // The 3D memory can only be revisited while that item is still out of the suitcase.
            // Otherwise there's no back arrow: the "Room" button already leads back to the room.
            if let last = foundItems.last, !suitcase.contains(last) { .memory(last) } else { nil }
        case .ending: .room   // reopen the suitcase and keep looking
        }
    }

    func goBack() {
        guard let previousPhase else { return }
        phase = previousPhase
    }

    func status(of item: Item) -> ItemStatus {
        if suitcase.contains(item) { return .packed }
        if foundItems.contains(item) { return .available }
        return .notFound
    }

    // MARK: Flow

    func start() { phase = .intro }

    func explore() { phase = .room }

    /// Opens the item's memory. It only counts as found once the player taps "Pack",
    /// so going back from the memory leaves the item in the room.
    func open(_ item: Item) {
        phase = .memory(item)
    }

    /// "Pack" on the memory screen: the item is now found and goes to the suitcase list.
    func pack(_ item: Item) {
        if !foundItems.contains(item) {
            foundItems.append(item)
        }
        phase = .suitcase
    }

    @discardableResult
    func place(_ item: Item, at origin: GridPosition, rotation: Rotation = .zero) -> PlacedItem? {
        suitcase.place(item, at: origin, rotation: rotation)
    }

    /// Called when leaving the suitcase screen: ink follows what was *kept* in the suitcase.
    /// A new kept item gives ink (and the "Draw" hint); removing one takes its ink back.
    private func updateInk() {
        paint.update(keptItems: suitcase.items.count)
    }

    /// Tapping the suitcase in the room.
    func openSuitcase() { phase = .suitcase }

    func backToRoom() { phase = .room }

    func closeSuitcase() {
        guard canCloseSuitcase else { return }
        phase = .closingSuitcase
    }

    func finishClosing() { phase = .ending }

    func restart() {
        foundItems = []
        suitcase.removeAll()
        paint.reset()
        phase = .home
    }
}
