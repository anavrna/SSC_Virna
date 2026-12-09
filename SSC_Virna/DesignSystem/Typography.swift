//
//  Tpografia.swift
//  SSC_Virna
//
//  Created by Vírna Carvalho on 08/12/26.
//

import SwiftUI

enum Tipografia {

    static let titulo = Font.custom(Fonts.fuzzyBubblesBold, size: 35, relativeTo: .title)
    static let instrucao = Font.custom(Fonts.fuzzyBubblesBold, size: 25, relativeTo: .body)
    static let corpo = Font.custom(Fonts.fuzzyBubblesRegular, size: 25, relativeTo: .body)
    static let botao = Font.custom(Fonts.fuzzyBubblesBold, size: 30, relativeTo: .headline)
}
