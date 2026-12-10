//
//  ItemListPaper.swift
//  SSC_Virna
//

import SwiftUI

/// The paper on the right with found items (colored) and still-missing ones (silhouettes).
struct ItemListPaper: View {

    let frame: CGRect
    let itemSide: CGFloat
    let coordinateSpace: String
    let draggingItem: Item?
    let onDrag: (Item, CGPoint) -> Void
    let onDrop: (Item) -> Void

    @Environment(GameState.self) private var game
    @State private var scrollPosition = ScrollPosition()
    @State private var hasMoreAbove = false
    @State private var hasMoreBelow = false

    private let arrowName = "bottomArrow"

    private enum Inset {
        static let top: CGFloat = 0.07
        static let bottom: CGFloat = 0.06
        static let leading: CGFloat = 0.15
        static let trailing: CGFloat = 0.08
    }

    var body: some View {
        VStack(spacing: frame.height * 0.02) {
            ZStack {
                Image("marcador")
                    .resizable()
                    .padding(.top, 10)
                    .frame(width: 180, height: 30)

                Text("Items found")
                    .font(Typography.body)
                    .padding(.horizontal, 8)
                    .padding(.top, 8)
            }
            .padding(.top, 20)

            arrow(up: true, visible: hasMoreAbove)

            ScrollView {
                VStack(spacing: 24) {
                    ForEach(Item.allCases) { item in
                        DraggableItem(
                            item: item,
                            coordinateSpace: coordinateSpace,
                            side: itemSide,
                            status: game.status(of: item),
                            isBeingDragged: draggingItem == item,
                            onDrag: { point in onDrag(item, point) },
                            onDrop: { _ in onDrop(item) }
                        )
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
            }
            .scrollIndicators(.hidden)
            .scrollClipDisabled(draggingItem != nil)
            .scrollPosition($scrollPosition)
            .onScrollGeometryChange(for: Bool.self) { proxy in
                proxy.contentOffset.y > 8
            } action: { _, new in
                hasMoreAbove = new
            }
            .onScrollGeometryChange(for: Bool.self) { proxy in
                proxy.contentOffset.y + proxy.containerSize.height < proxy.contentSize.height - 8
            } action: { _, new in
                hasMoreBelow = new
            }

            arrow(up: false, visible: hasMoreBelow)
        }
        .padding(.top, frame.height * Inset.top)
        .padding(.bottom, frame.height * Inset.bottom)
        .padding(.leading, frame.width * Inset.leading)
        .padding(.trailing, frame.width * Inset.trailing)
        .frame(width: frame.width, height: frame.height)
        .position(x: frame.midX, y: frame.midY)
    }

    private func arrow(up: Bool, visible: Bool) -> some View {
        Image(arrowName)
            .resizable()
            .scaledToFit()
            .frame(width: itemSide * 0.38)
            .rotationEffect(.degrees(up ? 180 : 0))
            .opacity(visible ? 1 : 0)
            .animation(.easeInOut(duration: 0.2), value: visible)
            .contentShape(Rectangle())
            .onTapGesture {
                withAnimation(.snappy(duration: 0.35)) {
                    scrollPosition.scrollTo(edge: up ? .top : .bottom)
                }
            }
            .allowsHitTesting(visible)
            .accessibilityLabel(up ? "See items above" : "See more items")
            .accessibilityHidden(!visible)
    }
}
