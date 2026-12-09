//
//  PrimaryButton.swift
//  SSC_Virna
//
//  Created by Vírna Carvalho on 08/12/26.
//

import SwiftUI
import RealityKit


struct PrimaryButton: View {
    let action: Action
    let acao: () -> Void
    var largura: CGFloat = 170

    @Environment(\.accessibilityReduceMotion) private var semMovimento
    @State private var brilhando = false

    var body: some View {
        Button(action: acao) {
            ZStack {
                Image("primaryButton")
                    .resizable()
                    .scaledToFit()

                Text(action.nome)
                    .font(Tipografia.botao)
                    .foregroundStyle(Color(red: 61/255, green: 62/255, blue: 64/255))
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }
            .frame(width: largura)
            .scaleEffect(brilhando ? 1.01 : 1)
            .animation(
                .easeInOut(duration: 1.2).repeatForever(autoreverses: true),
                value: brilhando
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel(action.nome)
        .onAppear {
            guard !semMovimento else { return }
            brilhando = true
        }
    }
}
