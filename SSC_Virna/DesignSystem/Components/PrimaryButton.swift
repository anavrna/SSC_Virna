//
//  PrimaryButton.swift
//  SSC_Virna
//
//  Created by Vírna Carvalho on 08/12/26.
//

import SwiftUI

struct PrimaryButton: View {
    let action: ButtonAction
    var width: CGFloat = 170
    let perform: () -> Void

    var body: some View {
        Button(action: perform) {
            ZStack {
                Image("primaryButton")
                    .resizable()
                    .scaledToFit()

                Text(action.title)
                    .font(Typography.button)
                    .foregroundStyle(Color.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }
            .frame(width: width)
            .pulse()
        }
        .buttonStyle(.plain)
        .accessibilityLabel(action.title)
    }
}
