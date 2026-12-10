//
//  RoomView.swift
//  SSC_Virna
//

import SwiftUI

struct RoomView: View {
    @Environment(GameState.self) private var game
    @Environment(AudioManager.self) private var audio

    private let sceneName = "cenario1"
    /// Colored room revealed where the player paints. Same size and framing as `cenario1`.
    private let coloredSceneName = "cenario3"

    private var showsPaintHint: Bool {
        // `phase == .room` matters: when you pick an item the room is still fading out,
        // and without it the hint would flash during that transition.
        // Shows every time a new item in the suitcase unlocks ink, until the first stroke.
        game.phase == .room && game.paint.hasFreshInk && game.paint.hasInk
    }

    /// Where the open suitcase sits in `cenario1` (center + width, as fractions of the artwork).
    private let suitcaseCenter = UnitPoint(x: 0.475, y: 0.822)
    private let suitcaseWidth: CGFloat = 0.29

    private var instruction: String {
        if game.isTutorial {
            String(localized: "Pick up the necklace and discover its story")
        } else if showsPaintHint {
            String(localized: "Paint your room and see it come back to life")
        } else if game.itemsLeftInRoom.isEmpty {
            String(localized: "Paint your room, then close the suitcase")
        } else {
            String(localized: "Find more items or close the suitcase")
        }
    }

    var body: some View {
        GeometryReader { proxy in
            let scene = SceneLayout.imageRect(sceneName, in: proxy.size)

            ZStack {
                Image(sceneName)
                    .resizable()
                    .frame(width: scene.width, height: scene.height)
                    .position(x: scene.midX, y: scene.midY)

                PaintCanvas(sceneRect: scene, coloredSceneName: coloredSceneName)

                if game.canCloseSuitcase {
                    RoomSuitcase { game.openSuitcase() }
                        .frame(width: suitcaseWidth * scene.width)
                        .position(
                            x: scene.minX + suitcaseCenter.x * scene.width,
                            y: scene.minY + suitcaseCenter.y * scene.height
                        )
                        .transition(.opacity)
                }

                ForEach(game.itemsLeftInRoom) { item in
                    CollectibleItem(item: item) {
                        audio.playEffect(item.content.sound)
                        game.open(item)
                    }
                    .position(
                        x: scene.minX + item.content.roomPosition.x * scene.width,
                        y: scene.minY + item.content.roomPosition.y * scene.height
                    )
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .clipped()
        }
        .ignoresSafeArea()
        .overlay {
            if showsPaintHint {
                PaintHint()
                    .ignoresSafeArea()
                    .transition(.opacity)
            }
        }
        .animation(.easeOut(duration: 0.4), value: showsPaintHint)
        .overlay(alignment: .top) {
            InstructionPaper(instruction: instruction)
                .padding(.top, 60)
        }
        .overlay(alignment: .topLeading) {
            BackButton().padding(60)
        }
        .overlay(alignment: .topTrailing) {
            SettingsButton().padding(60)
        }
        .overlay(alignment: .bottomTrailing) {
            if game.canCloseSuitcase {
                PrimaryButton(action: .close) { game.closeSuitcase() }
                    .padding(60)
            }
        }
    }
}

#Preview {
    RoomView()
        .environment(GameState())
        .environment(AudioManager())
}
