//
//  MemoryPaper.swift
//  SSC_Virna
//
//  Created by Vírna Carvalho on 08/12/26.
//

import SwiftUI

struct MemoryPaper: View {
    let item: Item
    var width: CGFloat = 570
    var rotation: Double = -1.5

    private static let assetName = "paper2"

    private var art: CGSize { Image.assetSize(Self.assetName) }
    private var height: CGFloat { width * art.height / art.width }

    var body: some View {
        ZStack {
            Image(Self.assetName)
                .resizable()
                .frame(width: width, height: height)

            VStack(spacing: width * 0.03) {
                Text(item.name)
                    .font(Typography.title)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)

                Text(item.content.story)
                    .font(Typography.body)
                    .lineSpacing(2)
            }
            .foregroundStyle(Color.ink)
            .multilineTextAlignment(.center)
            .frame(width: width * 0.72)
            .offset(x: -width * 0.03)
        }
        .frame(width: width, height: height)
        .rotationEffect(.degrees(rotation))
        .accessibilityElement(children: .combine)
    }
}
