//
//  CircleButton.swift
//  SSC_Virna
//
//  Created by Vírna Carvalho on 09/12/26.
//

import SwiftUI

struct CircleButton: View {
    let simbolo: String
    let rotulo: String
    var diametro: CGFloat = 75
    var tamanho: CGFloat = 42
    var paper: String = "paper3"
    let acao: () -> Void

    private static let textColor = Color(red: 61/255, green: 62/255, blue: 64/255)

    var body: some View {
        Button(action: acao) {
            ZStack {
                Image(paper)
                    .resizable()
                    .scaledToFit()

                Image(simbolo)
                    .resizable()
                    .frame(width: tamanho, height: tamanho)
            }
            .frame(width: diametro, height: diametro)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(rotulo)
    }
}
