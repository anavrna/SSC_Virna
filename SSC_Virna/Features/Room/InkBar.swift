//
//  InkBar.swift
//  SSC_Virna
//

import SwiftUI

/// Vertical ink meter on a paper strip with a brush. The colored scribble empties from the top
/// as the player paints, and fills up again when a new item is kept in the suitcase.
struct InkBar: View {
    /// 0...1
    let fraction: CGFloat
    var width: CGFloat = 98

    // Artwork sizes (points) and where the bar sits on the paper.
    private static let paperSize = CGSize(width: 98, height: 503)
    private static let barSize = CGSize(width: 66, height: 820)
    private static let fillSize = CGSize(width: 61, height: 796)
    /// Bar frame inside the paper, as fractions of the paper.
    private static let barCenterX: CGFloat = 0.47
    private static let barTop: CGFloat = 0.01
    private static let barHeight: CGFloat = 0.83

    private var scale: CGFloat { width / Self.paperSize.width }
    private var paperHeight: CGFloat { Self.paperSize.height * scale }
    private var barHeight: CGFloat { paperHeight * Self.barHeight }
    private var barWidth: CGFloat { barHeight * Self.barSize.width / Self.barSize.height }
    private var fillHeight: CGFloat { barHeight * Self.fillSize.height / Self.barSize.height }
    private var fillWidth: CGFloat { fillHeight * Self.fillSize.width / Self.fillSize.height }

    var body: some View {
        ZStack(alignment: .topLeading) {
            Image("paper5")
                .resizable()
                .frame(width: width, height: paperHeight)

            ZStack {
                Image("fillProgressBar")
                    .resizable()
                    .frame(width: fillWidth, height: fillHeight)
                    .mask(alignment: .bottom) {
                        Rectangle()
                            .frame(height: fillHeight * min(max(fraction, 0), 1))
                    }
                    .frame(width: fillWidth, height: fillHeight, alignment: .bottom)

                Image("progressBar")
                    .resizable()
                    .frame(width: barWidth, height: barHeight)
            }
            .frame(width: barWidth, height: barHeight)
            .offset(x: width * Self.barCenterX - barWidth / 2,
                    y: paperHeight * Self.barTop)
        }
        .frame(width: width, height: paperHeight)
        .animation(.easeOut(duration: 0.25), value: fraction)
        .allowsHitTesting(false)
        .accessibilityElement()
        .accessibilityLabel(Text("Paint left"))
        .accessibilityValue(Text(Double(fraction), format: .percent.precision(.fractionLength(0))))
    }
}

#Preview {
    HStack(spacing: 40) {
        InkBar(fraction: 1)
        InkBar(fraction: 0.5)
        InkBar(fraction: 0.1)
    }
    .padding()
    .background(.gray)
}
