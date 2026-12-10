//
//  SuitcaseGridView.swift
//  SSC_Virna
//
//  Created by Vírna Carvalho on 09/12/26.
//

import SwiftUI

/// Draws the items already in the suitcase and lets the player move, rotate (double tap) or take them out.
struct SuitcaseGridView: View {

    var grid: SuitcaseGrid
    let geometry: SuitcaseGridGeometry
    var incomingDrag: ItemDrag?
    var showsGridLines: Bool = false
    var onRemove: ((PlacedItem) -> Void)?

    @State private var draggingID: UUID?
    @State private var offset: CGSize = .zero
    @State private var preview: GridPosition?
    @State private var previewIsValid: Bool = true
    @State private var isLeavingSuitcase: Bool = false

    var body: some View {
        ZStack(alignment: .topLeading) {
            if showsGridLines {
                gridLines
            }

            if let incomingDrag, let target = incomingDrag.target {
                highlight(origin: target, size: incomingDrag.occupiedSize, isValid: incomingDrag.isValid)
            }

            if let preview, let draggingID, let placed = grid.item(with: draggingID), !isLeavingSuitcase {
                highlight(origin: preview, size: placed.occupiedSize, isValid: previewIsValid)
            }

            ForEach(grid.items) { placed in
                itemView(placed)
            }
        }
        .frame(width: geometry.rect.width, height: geometry.rect.height)
        .position(x: geometry.rect.midX, y: geometry.rect.midY)
    }

    @ViewBuilder
    private func itemView(_ placed: PlacedItem) -> some View {
        let baseSize = placed.item.content.gridSize
        let width = CGFloat(baseSize.columns) * geometry.cellWidth
        let height = CGFloat(baseSize.rows) * geometry.cellHeight
        let center = geometry.center(of: placed)
        let isDraggingThis = draggingID == placed.id

        Image(placed.item.content.listImage)
            .resizable()
            .scaledToFit()
            .padding(min(geometry.cellWidth, geometry.cellHeight) * 0.12)
            .frame(width: width, height: height)
            .rotationEffect(.degrees(placed.rotation.degrees))
            .scaleEffect(isDraggingThis ? 1.06 : 1)
            .opacity(isDraggingThis && isLeavingSuitcase ? 0.45 : 1)
            .shadow(color: .black.opacity(isDraggingThis ? 0.35 : 0), radius: 10, y: 6)
            .position(
                x: center.x - geometry.rect.minX + (isDraggingThis ? offset.width : 0),
                y: center.y - geometry.rect.minY + (isDraggingThis ? offset.height : 0)
            )
            .zIndex(isDraggingThis ? 1 : 0)
            .accessibilityLabel(placed.item.name)
            .accessibilityAction(named: Text("Rotate")) { grid.rotate(placed.id) }
            .onTapGesture(count: 2) { grid.rotate(placed.id) }
            .gesture(internalDrag(of: placed))
            .animation(.snappy(duration: 0.18), value: placed.origin)
            .animation(.snappy(duration: 0.18), value: placed.rotation)
    }

    private func internalDrag(of placed: PlacedItem) -> some Gesture {
        DragGesture(minimumDistance: 1)
            .onChanged { value in
                if draggingID != placed.id { draggingID = placed.id }
                offset = value.translation

                let proposed = proposedCenter(of: placed, translation: value.translation)
                isLeavingSuitcase = !geometry.toleranceArea.contains(proposed)

                guard !isLeavingSuitcase else {
                    preview = nil
                    return
                }

                let target = geometry.origin(forCenter: proposed, size: placed.occupiedSize)
                preview = target
                previewIsValid = grid.fits(size: placed.occupiedSize, at: target, ignoring: placed.id)
            }
            .onEnded { _ in
                if isLeavingSuitcase {
                    grid.remove(placed.id)
                    onRemove?(placed)
                } else if let target = preview, previewIsValid {
                    grid.move(placed.id, to: target)
                }
                draggingID = nil
                preview = nil
                isLeavingSuitcase = false
                offset = .zero
            }
    }

    private func proposedCenter(of placed: PlacedItem, translation: CGSize) -> CGPoint {
        let center = geometry.center(of: placed)
        return CGPoint(x: center.x + translation.width, y: center.y + translation.height)
    }

    private func highlight(origin: GridPosition, size: GridSize, isValid: Bool) -> some View {
        let r = geometry.rect(origin: origin, size: size)
        let color = isValid ? Color.white : Color.red
        return RoundedRectangle(cornerRadius: 10)
            .fill(color.opacity(0.22))
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .strokeBorder(color, lineWidth: 3)
            )
            .frame(width: r.width, height: r.height)
            .position(x: r.midX - geometry.rect.minX, y: r.midY - geometry.rect.minY)
            .allowsHitTesting(false)
    }

    private var gridLines: some View {
        Path { path in
            for column in 0...geometry.columns {
                let x = CGFloat(column) * geometry.cellWidth
                path.move(to: CGPoint(x: x, y: 0))
                path.addLine(to: CGPoint(x: x, y: geometry.rect.height))
            }
            for row in 0...geometry.rows {
                let y = CGFloat(row) * geometry.cellHeight
                path.move(to: CGPoint(x: 0, y: y))
                path.addLine(to: CGPoint(x: geometry.rect.width, y: y))
            }
        }
        .stroke(Color.white.opacity(0.35), lineWidth: 1)
        .allowsHitTesting(false)
    }
}
