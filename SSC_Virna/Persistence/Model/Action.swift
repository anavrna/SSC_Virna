//
//  Actions.swift
//  SSC_Virna
//
//  Created by Vírna Carvalho on 08/12/26.
//

import SwiftUI

enum Action: String, CaseIterable, Identifiable, Codable, Sendable {
    case pack
    case room

    var id: String { rawValue }

    var nome: String {
        switch self {
        case .pack: "Pack"
        case .room: "Room"
        }
    }
    
    

}
