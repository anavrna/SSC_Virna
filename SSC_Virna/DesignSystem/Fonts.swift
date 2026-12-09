//
//  Fonts.swift
//  SSC_Virna
//
//  Created by Vírna Carvalho on 08/12/26.
//

import CoreText
import Foundation
import SwiftUI


enum Fonts {
    static let fuzzyBubblesRegular = "FuzzyBubbles-Regular"
    static let fuzzyBubblesBold = "FuzzyBubbles-Bold"

    private static let arquivos = [fuzzyBubblesRegular, fuzzyBubblesBold]


    static func registrar() {
        for nome in arquivos {
            guard let url = Bundle.main.url(forResource: nome, withExtension: "ttf") else {
                assertionFailure("Fonte \(nome).ttf não está no bundle")
                continue
            }
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        }
    }

    static var disponiveis: [String] {
        arquivos.filter { UIFont(name: $0, size: 12) != nil }
    }
}
