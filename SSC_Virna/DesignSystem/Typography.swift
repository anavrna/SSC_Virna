//
//  Typography.swift
//  SSC_Virna
//
//  Created by Vírna Carvalho on 08/12/26.
//

import SwiftUI

enum Typography {
    static let title = Font.custom(Fonts.fuzzyBubblesBold, size: 35, relativeTo: .title)
    static let instruction = Font.custom(Fonts.fuzzyBubblesBold, size: 25, relativeTo: .body)
    static let body = Font.custom(Fonts.fuzzyBubblesRegular, size: 25, relativeTo: .body)
    static let button = Font.custom(Fonts.fuzzyBubblesBold, size: 30, relativeTo: .headline)
}
