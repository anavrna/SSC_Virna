//
//  InstructionPaper.swift
//  SSC_Virna
//
//  Created by Vírna Carvalho on 08/12/26.
//

import SwiftUI
import RealityKit


struct InstructionPaper: View {
    let instrucao: String
    var largura: CGFloat = 560

    private static let textColor = Color(red: 61/255, green: 62/255, blue: 64/255)

    var body: some View {
        Text(instrucao)
            .font(Tipografia.instrucao)
            .foregroundStyle(Self.textColor)
            .multilineTextAlignment(.center)
            .frame(width: largura, alignment: .topLeading)
            .fixedSize(horizontal: true, vertical: true)
            .padding(EdgeInsets(top: 26, leading: 70, bottom: 26, trailing: 60))
            .background {
                Image("paper1")
                    .resizable()
            }
            .accessibilityElement()
            .accessibilityLabel(instrucao)
    }
}
