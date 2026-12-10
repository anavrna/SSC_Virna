//
//  ButtonAction.swift
//  SSC_Virna
//
//  Created by Vírna Carvalho on 08/12/26.
//

import Foundation

enum ButtonAction: String, CaseIterable, Identifiable, Sendable {
    case start
    case explore
    case pack
    case room
    case close
    case restart

    var id: String { rawValue }

    var title: String {
        switch self {
        case .start: String(localized: "Start")
        case .explore: String(localized: "Explore")
        case .pack: String(localized: "Pack")
        case .room: String(localized: "Room")
        case .close:String(localized: "Close")
        case .restart: String(localized: "Play again")
        }
    }
}
