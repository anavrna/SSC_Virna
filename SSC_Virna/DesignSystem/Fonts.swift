//
//  Fonts.swift
//  SSC_Virna
//
//  Created by Vírna Carvalho on 08/12/26.
//

import CoreText
import UIKit

enum Fonts {
    static let fuzzyBubblesRegular = "FuzzyBubbles-Regular"
    static let fuzzyBubblesBold = "FuzzyBubbles-Bold"

    private static let files = [fuzzyBubblesRegular, fuzzyBubblesBold]

    static func register() {
        for name in files {
            guard let url = Bundle.main.url(forResource: name, withExtension: "ttf") else {
                assertionFailure("Font \(name).ttf is not in the bundle")
                continue
            }
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        }
    }

    static var available: [String] {
        files.filter { UIFont(name: $0, size: 12) != nil }
    }
}
