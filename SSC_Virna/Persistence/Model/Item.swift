//
//  Items.swift
//  SSC_Virna
//
//  Created by Vírna Carvalho on 08/12/26.
//

import SwiftUI

enum Item: String, CaseIterable, Identifiable, Codable, Sendable {
    case colar

    var id: String { rawValue }

    var nome: String {
        switch self {
        case .colar: String(localized: "Friendship Necklace")
        }
    }

    var memoria: String {
        switch self {
        case .colar: String(localized: "Lorem Ipsum is simply dummy text...")
        }
    }

    var imagem: String {
        switch self {
        case .colar: "colar"
        }
    }

    var modelo3D: String {
        switch self {
        case .colar: "colar3d"
        }
    }

    var posicao: UnitPoint {
        switch self {
        case .colar: UnitPoint(x: 0.72, y: 0.73)
        }
    }

    var larguraNaCena: CGFloat {
        switch self {
        case .colar: 120
        }
    }
}
