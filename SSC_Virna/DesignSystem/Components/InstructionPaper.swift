//
//  InstructionPaper.swift
//  SSC_Virna
//
//  Created by Vírna Carvalho on 08/12/26.
//

import SwiftUI

struct InstructionPaper: View {
    let instruction: String
    var width: CGFloat = 560

    var body: some View {
        Text(instruction)
            .font(Typography.instruction)
            .foregroundStyle(Color.ink)
            .multilineTextAlignment(.center)
            .frame(width: width, alignment: .topLeading)
            .fixedSize(horizontal: true, vertical: true)
            .padding(EdgeInsets(top: 26, leading: 70, bottom: 26, trailing: 60))
            .background {
                Image("paper1")
                    .resizable()
            }
            .accessibilityElement()
            .accessibilityLabel(instruction)
    }
}
