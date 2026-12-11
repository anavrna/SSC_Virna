//
//  SuitcaseView.swift
//  SSC_Virna
//
//  Created by Vírna Carvalho on 09/12/26.
//

import SwiftUI

struct SuitcaseView: View {

    private let sceneName = "cenario2"
    private let paperName = "paper4"
    private let coordinateSpace = "suitcase"

    private let gridArea = NormalizedArea(x: 0.111, y: 0.323, width: 0.583, height: 0.462)
    private let paperArea = NormalizedArea(x: 0.755, y: 0.25, width: 0.26)

    private let showsGridLines = true

    @Environment(GameState.self) private var game
    @State private var drag: ItemDrag?
    /// Item in the suitcase showing the rotate button.
    @State private var selectedID: UUID?

    private var paperAspectRatio: CGFloat {
        let size = Image.assetSize(paperName)
        return size.height > 0 ? size.width / size.height : 0.7
    }

    var body: some View {
        GeometryReader { proxy in
            let scene = SceneLayout.imageRect(sceneName, in: proxy.size)
            let geometry = SuitcaseGridGeometry(
                rect: gridArea.rect(in: scene),
                columns: game.suitcase.columns,
                rows: game.suitcase.rows
            )
            let paper = paperArea.rect(in: scene, aspectRatio: paperAspectRatio)
            let itemSide = paper.width * (1 - 0.15 - 0.08) * 0.62
            let listFrame = CGRect(
                x: paper.minX,
                y: paper.minY,
                width: paper.width,
                height: min(paper.maxY, proxy.size.height) - paper.minY
            )

            ZStack {
                Image(sceneName)
                    .resizable()
                    .scaledToFill()
                    .frame(width: proxy.size.width, height: proxy.size.height)
                    .clipped()
                    // Tapping anywhere else hides the rotate button.
                    .onTapGesture { selectedID = nil }

                Image(paperName)
                    .resizable()
                    .frame(width: paper.width, height: paper.height)
                    .position(x: paper.midX, y: paper.midY)
                    .allowsHitTesting(false)

                ItemListPaper(
                    frame: listFrame,
                    itemSide: itemSide,
                    coordinateSpace: coordinateSpace,
                    draggingItem: drag?.item,
                    onDrag: { item, point in updateDrag(item: item, center: point, geometry: geometry) },
                    onDrop: { item in drop(item) }
                )

                PrimaryButton(action: .room) { game.backToRoom() }
                    .position(SceneLayout.returnButtonPosition(in: scene))

                SuitcaseGridView(
                    grid: game.suitcase,
                    geometry: geometry,
                    incomingDrag: drag,
                    showsGridLines: showsGridLines,
                    selectedID: $selectedID
                )

                draggedItem(side: itemSide)
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .coordinateSpace(name: coordinateSpace)
        }
        .ignoresSafeArea()
        .overlay(alignment: .topLeading) {
            BackButton().padding(60)
        }
        .overlay(alignment: .topTrailing) {
            SettingsButton().padding(60)
        }
        .overlay(alignment: .top) {
            InstructionPaper(instruction: String(localized: "Drag the items into the suitcase. Tap one to rotate it."))
                .padding(.top, 60)
        }
    }

    @ViewBuilder
    private func draggedItem(side: CGFloat) -> some View {
        if let drag {
            ItemArt(item: drag.item, side: side)
                .shadow(color: .black.opacity(0.3), radius: 12, y: 8)
                .position(drag.center)
                .allowsHitTesting(false)
        }
    }

    private func updateDrag(item: Item, center: CGPoint, geometry: SuitcaseGridGeometry) {
        if drag == nil { selectedID = nil }
        var new = drag ?? ItemDrag(item: item, center: center)
        new.item = item
        new.center = center

        let size = new.occupiedSize

        if geometry.toleranceArea.contains(center) {
            let target = geometry.origin(forCenter: center, size: size)
            new.target = target
            new.isValid = game.suitcase.fits(size: size, at: target)
        } else {
            new.target = nil
            new.isValid = false
        }

        drag = new
    }

    private func drop(_ item: Item) {
        defer { drag = nil }
        guard let current = drag, let target = current.target, current.isValid else { return }
        // The item just placed gets selected, so the rotate button shows up right away.
        selectedID = game.place(item, at: target, rotation: current.rotation)?.id
    }
}
