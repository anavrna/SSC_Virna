//
//  DraggableItem.swift
//  SSC_Virna
//
//  Created by Vírna Carvalho on 09/12/26.
//

import SwiftUI

/// Item art: the stroke silhouette with the colored image on top when `colored`.
struct ItemArt: View {

    let item: Item
    let side: CGFloat
    var colored: Bool = true

    private var strokeSize: CGSize { Image.assetSize(item.content.listStroke) }
    private var coloredSize: CGSize { Image.assetSize(item.content.listImage) }

    private var scale: CGFloat {
        let width = max(strokeSize.width, coloredSize.width)
        let height = max(strokeSize.height, coloredSize.height)
        guard width > 0, height > 0 else { return 0 }
        return min(side / width, side / height)
    }

    var body: some View {
        ZStack {
            layer(item.content.listStroke, size: strokeSize)

            layer(item.content.listImage, size: coloredSize)
                .opacity(colored ? 1 : 0)
        }
        .frame(width: side, height: side)
    }

    @ViewBuilder
    private func layer(_ name: String, size: CGSize) -> some View {
        if scale > 0 {
            Image(name)
                .resizable()
                .frame(width: size.width * scale, height: size.height * scale)
        } else {
            Image(name)
                .resizable()
                .scaledToFit()
                .frame(width: side, height: side)
        }
    }
}

struct DraggableItem: View {

    let item: Item
    let coordinateSpace: String
    var side: CGFloat = 80
    let status: ItemStatus
    var isBeingDragged: Bool = false

    var onDrag: (CGPoint) -> Void
    var onDrop: (CGPoint) -> Void

    private var showsColored: Bool {
        status == .available && !isBeingDragged
    }

    private var canDrag: Bool {
        status == .available
    }

    var body: some View {
        VStack(spacing: 2) {
            ItemArt(item: item, side: side, colored: showsColored)

            Text(status == .notFound ? "???" : item.name)
                .font(Typography.body)
                .multilineTextAlignment(.center)
                .frame(width: side)
        }
        .animation(.easeInOut(duration: 0.2), value: showsColored)
        .gesture(drag, including: canDrag ? .all : .subviews)
        .accessibilityLabel(status == .notFound ? Text("Unknown item") : Text(item.name))
        .accessibilityValue(statusLabel)
        .accessibilityHint(canDrag ? Text("Drag into the suitcase") : Text(""))
    }

    private var statusLabel: Text {
        switch status {
        case .notFound: Text("Not found yet")
        case .available: Text("Found")
        case .packed: Text("In the suitcase")
        }
    }

    private var drag: some Gesture {
        DragGesture(minimumDistance: 8, coordinateSpace: .named(coordinateSpace))
            .onChanged { value in onDrag(value.location) }
            .onEnded { value in onDrop(value.location) }
    }
}
