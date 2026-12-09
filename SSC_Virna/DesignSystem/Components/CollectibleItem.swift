//
//  CollectibleItem.swift
//  SSC_Virna
//
//  Created by Vírna Carvalho on 08/12/26.
//

import SwiftUI
import RealityKit


struct CollectibleItem: View {
    let item: Item
    let acao: () -> Void

    @Environment(\.accessibilityReduceMotion) private var semMovimento
    @State private var brilhando = false

    var body: some View {
        Button(action: acao) {
            Image(item.imagem)
                .resizable()
                .scaledToFit()
                .frame(width: item.larguraNaCena)
                .shadow(color: .white.opacity(brilhando ? 0.9 : 0.35),
                        radius: brilhando ? 16 : 6)
                .scaleEffect(brilhando ? 1.04 : 1)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(item.nome)
        .accessibilityHint(Text("Toque para ver a memória"))
        .onAppear {
            guard !semMovimento else { return }
            withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) {
                brilhando = true
            }
        }
    }
}
