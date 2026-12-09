//
//  MemoryPaper.swift
//  SSC_Virna
//
//  Created by Vírna Carvalho on 08/12/26.
//

import SwiftUI
import RealityKit


struct MemoryPaper: View {
    let item: Item
    var largura: CGFloat = 570
    var rotacao: Double = -1.5

    private static let textColor = Color(red: 61/255, green: 62/255, blue: 64/255)
    private static let nomeAsset = "paper2"

    private var arte: CGSize { Image.tamanhoDoAsset(Self.nomeAsset) }
    private var altura: CGFloat { largura * arte.height / arte.width }

    var body: some View {
        ZStack {
            Image(Self.nomeAsset)
                .resizable()
                .frame(width: largura, height: altura)

            VStack(spacing: largura * 0.03) {
                Text(item.nome)
                    .font(Tipografia.titulo)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)

                Text(item.memoria)
                    .font(Tipografia.corpo)
                    .lineSpacing(2)
            }
            .foregroundStyle(Self.textColor)
            .multilineTextAlignment(.center)
            .frame(width: largura * 0.72)
            .offset(x: -largura * 0.03)
        }
        .frame(width: largura, height: altura)
        .rotationEffect(.degrees(rotacao))
        .accessibilityElement(children: .combine)
    }
}
