//
//  Item.swift
//  SSC_Virna
//
//  Created by Vírna Carvalho on 08/12/26.
//

import SwiftUI

/// Every piece of content an item needs. Adding a new item = adding a case + filling this.
struct ItemContent {
    let name: String
    let story: String
    /// Image placed in the room.
    let sceneImage: String
    /// `.usdz` model shown in the memory screen.
    let modelName: String
    /// Colored image used in the paper list and inside the suitcase.
    let listImage: String
    /// Silhouette shown in the paper list while the item hasn't been found.
    let listStroke: String
    /// Sound played when the item is picked up (empty = none yet).
    let sound: String
    /// Normalized position inside the room artwork.
    let roomPosition: UnitPoint
    let roomWidth: CGFloat
    /// Footprint inside the suitcase grid.
    let gridSize: GridSize
}

enum Item: String, CaseIterable, Identifiable, Codable, Sendable {
    case necklace
    case diary
    case teddyBear

    /// Items that already have artwork in the room.
    static let inRoom: [Item] = [.necklace]

    var id: String { rawValue }

    var content: ItemContent {
        switch self {
        case .necklace:
            ItemContent(
                name: String(localized: "Friendship Necklace"),
                story: String(localized: "Lorem Ipsum is simply dummy text..."),
                sceneImage: "colarCenario",
                modelName: "colar3d",
                listImage: "colar",
                listStroke: "colarStroke",
                sound: "",
                roomPosition: UnitPoint(x: 0.72, y: 0.73),
                roomWidth: 120,
                gridSize: GridSize(columns: 2, rows: 2)
            )
        case .diary:
            ItemContent(
                name: String(localized: "Diary"),
                story: String(localized: "Lorem Ipsum is simply dummy text..."),
                sceneImage: "colarCenario",
                modelName: "colar3d",
                listImage: "colar",
                listStroke: "colarStroke",
                sound: "",
                roomPosition: UnitPoint(x: 0.60, y: 0.46),
                roomWidth: 120,
                gridSize: GridSize(columns: 2, rows: 3)
            )
        case .teddyBear:
            ItemContent(
                name: String(localized: "Teddy Bear"),
                story: String(localized: "Lorem Ipsum is simply dummy text..."),
                sceneImage: "colarCenario",
                modelName: "colar3d",
                listImage: "colar",
                listStroke: "colarStroke",
                sound: "",
                roomPosition: UnitPoint(x: 0.15, y: 0.78),
                roomWidth: 120,
                gridSize: GridSize(columns: 3, rows: 2)
            )
        }
    }

    var name: String { content.name }
}

enum ItemStatus {
    case notFound
    case available
    case packed
}
