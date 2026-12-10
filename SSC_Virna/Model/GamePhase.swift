//
//  GamePhase.swift
//  SSC_Virna
//

import Foundation

/// The single source of truth for which screen is on.
enum GamePhase: Equatable {
    case home
    case intro
    case room
    case memory(Item)
    case suitcase
    case closingSuitcase
    case ending
}
