//
//  SuitcaseGridView.swift
//  SSC_Virna
//
//  Created by Vírna Carvalho on 09/12/26.
//

import SwiftUI

/// Draws the items already in the suitcase and lets the player move, rotate or take them out.
/// Tapping an item selects it and shows the rotate button next to it (double tap also rotates).
struct SuitcaseGridView: View {

    var grid: SuitcaseGrid
    let geometry: SuitcaseGridGeometry
    var incomingDrag: ItemDrag?
    var showsGridLines: Bool = false
    var onRemove: ((PlacedItem) -> Void)?
    @Binding var selectedID: UUID?

    /// Bumped when a rotation doesn't fit, to shake the button.
    @State private var failedRotations = 0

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

            if let selectedID, draggingID == nil, let placed = grid.item(with: selectedID) {
                selectionFrame(for: placed)
            }

            ForEach(grid.items) { placed in
                itemView(placed)
            }

            if let selectedID, draggingID == nil, incomingDrag == nil,
               let placed = grid.item(with: selectedID) {
                rotateButton(for: placed)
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
        let isSelected = selectedID == placed.id && draggingID == nil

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
            .zIndex(isDraggingThis || isSelected ? 1 : 0)
            .animation(.snappy(duration: 0.2), value: isSelected)
            .accessibilityLabel(placed.item.name)
            .accessibilityAction(named: Text("Rotate")) { rotate(placed.id) }
            .onTapGesture(count: 2) {
                selectedID = placed.id
                rotate(placed.id)
            }
            .onTapGesture { selectedID = placed.id }
            .gesture(internalDrag(of: placed))
            .animation(.snappy(duration: 0.18), value: placed.origin)
            .animation(.snappy(duration: 0.18), value: placed.rotation)
    }

    // MARK: Selection

    /// Solid white rounded frame with a light fill around the cells the selected item takes.
    private func selectionFrame(for placed: PlacedItem) -> some View {
        let rect = geometry.rect(origin: placed.origin, size: placed.occupiedSize)
            .insetBy(dx: 4, dy: 4)
        return RoundedRectangle(cornerRadius: 14)
            .fill(Color.white.opacity(0.18))
            .overlay {
                RoundedRectangle(cornerRadius: 14)
                    .strokeBorder(Color.white, lineWidth: 3)
            }
            .frame(width: rect.width, height: rect.height)
            .position(x: rect.midX - geometry.rect.minX, y: rect.midY - geometry.rect.minY)
            .animation(.snappy(duration: 0.18), value: placed.origin)
            .animation(.snappy(duration: 0.18), value: placed.rotation)
            .allowsHitTesting(false)
            .transition(.opacity)
    }

    // MARK: Rotation

    private func rotateButton(for placed: PlacedItem) -> some View {
        let rect = geometry.rect(origin: placed.origin, size: placed.occupiedSize)
        let buttonWidth: CGFloat = 62
        let buttonHeight = buttonWidth * 123 / 128   // rotationArrow artwork ratio

        return Button {
            rotate(placed.id)
        } label: {
            Image("rotationArrow")
                .resizable()
                .frame(width: buttonWidth, height: buttonHeight)
        }
        .buttonStyle(.plain)
        .modifier(Shake(animatableData: CGFloat(failedRotations)))
        // Centered on the selection frame's bottom-right corner.
        .position(
            x: rect.maxX - geometry.rect.minX - 4,
            y: rect.maxY - geometry.rect.minY - 4
        )
        .zIndex(2)
        .transition(.scale.combined(with: .opacity))
        .accessibilityLabel(Text("Rotate \(placed.item.name)"))
    }

    private func rotate(_ id: UUID) {
        if !grid.rotate(id) {
            withAnimation(.linear(duration: 0.3)) { failedRotations += 1 }
        }
    }

    private func internalDrag(of placed: PlacedItem) -> some Gesture {
        DragGesture(minimumDistance: 1)
            .onChanged { value in
                if draggingID != placed.id {
                    draggingID = placed.id
                    selectedID = placed.id
                }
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
                    if selectedID == placed.id { selectedID = nil }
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

    /// Corner radius of the grid's outer border.
    private let gridCornerRadius: CGFloat = 18

    private var gridLines: some View {
        let shape = RoundedRectangle(cornerRadius: gridCornerRadius)
        return Path { path in
            // Inner lines only; the outer border is the rounded rectangle below.
            for column in 1..<geometry.columns {
                let x = CGFloat(column) * geometry.cellWidth
                path.move(to: CGPoint(x: x, y: 0))
                path.addLine(to: CGPoint(x: x, y: geometry.rect.height))
            }
            for row in 1..<geometry.rows {
                let y = CGFloat(row) * geometry.cellHeight
                path.move(to: CGPoint(x: 0, y: y))
                path.addLine(to: CGPoint(x: geometry.rect.width, y: y))
            }
        }
        .stroke(Color.white.opacity(0.35), lineWidth: 1)
        .frame(width: geometry.rect.width, height: geometry.rect.height)
        .clipShape(shape)
        .overlay { shape.strokeBorder(Color.white.opacity(0.35), lineWidth: 1) }
        .allowsHitTesting(false)
    }
}

/// Small horizontal shake, used when an item can't rotate because it wouldn't fit.
private struct Shake: GeometryEffect {
    var animatableData: CGFloat

    func effectValue(size: CGSize) -> ProjectionTransform {
        ProjectionTransform(CGAffineTransform(translationX: 6 * sin(animatableData * .pi * 4), y: 0))
    }
}


