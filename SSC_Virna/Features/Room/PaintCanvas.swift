//
//  PaintCanvas.swift
//  SSC_Virna
//

import SwiftUI

/// Colored version of the room, revealed only where the player has painted.
/// Sits on top of the gray room artwork and receives the drag that paints.
struct PaintCanvas: View {
    let sceneRect: CGRect
    let coloredSceneName: String

    @Environment(GameState.self) private var game

    private let brushWidth: CGFloat = 0.06   // fraction of the artwork width

    private var paint: PaintProgress { game.paint }

    var body: some View {
        coloredScene
            .frame(width: sceneRect.width, height: sceneRect.height)
            .position(x: sceneRect.midX, y: sceneRect.midY)
            .mask { strokesMask }
            .contentShape(Rectangle())
            .gesture(paintGesture)
            .allowsHitTesting(paint.hasInk)
            .accessibilityHidden(true)
    }

    private var coloredScene: some View {
        Image(coloredSceneName).resizable()
    }

    private var strokesMask: some View {
        Canvas { context, _ in
            for stroke in paint.strokes {
                var path = Path()
                path.addLines(stroke.map(toScreen))
                if stroke.count == 1, let p = stroke.first.map(toScreen) {
                    path.addEllipse(in: CGRect(x: p.x, y: p.y, width: 0, height: 0).insetBy(dx: -1, dy: -1))
                }
                context.stroke(
                    path,
                    with: .color(.black),
                    style: StrokeStyle(lineWidth: brushWidth * sceneRect.width, lineCap: .round, lineJoin: .round)
                )
            }
        }
        // Soft edge so the color blends into the gray room.
        .blur(radius: 6)
    }

    private var paintGesture: some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { value in
                let point = toArtwork(value.location)
                if value.translation == .zero {
                    paint.beginStroke(at: point)
                } else {
                    paint.continueStroke(to: point)
                }
            }
    }

    private func toArtwork(_ point: CGPoint) -> CGPoint {
        CGPoint(x: (point.x - sceneRect.minX) / sceneRect.width,
                y: (point.y - sceneRect.minY) / sceneRect.height)
    }

    private func toScreen(_ point: CGPoint) -> CGPoint {
        CGPoint(x: sceneRect.minX + point.x * sceneRect.width,
                y: sceneRect.minY + point.y * sceneRect.height)
    }
}
