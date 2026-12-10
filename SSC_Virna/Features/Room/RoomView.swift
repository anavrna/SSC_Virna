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

    /// Blocks taps on the suitcase, items and Finish while drawing and for a moment after,
    /// so a stroke that ends over them never opens them by accident.
    @State private var interactionsLocked = false
    private let unlockDelay: Duration = .milliseconds(500)

    /// Shown once, right after the very first stroke.
    @State private var showsReflection = false
    private let reflectionDuration: Duration = .seconds(4)

    private var instruction: String {
        let paint = game.paint
        return if game.isTutorial {
            String(localized: "Pick up the necklace and discover its story")
        } else if showsReflection {
            String(localized: "I was so excited to leave, I forgot how much I loved it here.")
        } else if showsPaintHint || (paint.hasInk && !game.canCloseSuitcase) {
            String(localized: "Every memory brings a little color back. Paint your room.")
        } else if !game.canCloseSuitcase {
            String(localized: "Find more memories to bring back more color.")
        } else if !game.itemsLeftInRoom.isEmpty {
            String(localized: "Find more items, open your suitcase, or close it when you're ready.")
        } else {
            String(localized: "Open your suitcase to check it, or close it when you're ready.")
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

                if game.hasPackedItems {
                    RoomSuitcase { game.openSuitcase() }
                        .frame(width: suitcaseWidth * scene.width)
                        .position(
                            x: scene.minX + suitcaseCenter.x * scene.width,
                            y: scene.minY + suitcaseCenter.y * scene.height
                        )
                        .transition(.opacity)
                        .allowsHitTesting(!interactionsLocked)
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
                    .allowsHitTesting(!interactionsLocked)
                }

                if game.canCloseSuitcase {
                    PrimaryButton(action: .finish) { game.closeSuitcase() }
                        .position(SceneLayout.nextButtonPosition(in: scene))
                        .transition(.opacity)
                        .allowsHitTesting(!interactionsLocked)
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
        .overlay(alignment: .trailing) {
            if game.phase == .room && game.paint.hasInk {
                InkBar(fraction: game.paint.inkFraction)
                    .padding(.trailing, 70)
                    .offset(y: 60)
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: game.canCloseSuitcase)
        .animation(.easeInOut(duration: 0.4), value: game.paint.hasInk)
        .task(id: game.paint.isDrawing) {
            if game.paint.isDrawing {
                interactionsLocked = true
            } else if interactionsLocked {
                try? await Task.sleep(for: unlockDelay)
                if !Task.isCancelled { interactionsLocked = false }
            }
        }
        .onChange(of: game.paint.hasPainted) { wasPainted, isPainted in
            guard !wasPainted, isPainted else { return }
            showsReflection = true
        }
        .task(id: showsReflection) {
            guard showsReflection else { return }
            try? await Task.sleep(for: reflectionDuration)
            showsReflection = false
        }
    }
}

#Preview {
    RoomView()
        .environment(GameState())
        .environment(AudioManager())
}
