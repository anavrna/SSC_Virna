//
//  RootView.swift
//  SSC_Virna
//

import SwiftUI

/// Shows the screen for the current `GamePhase`. All navigation goes through `GameState`.
struct RootView: View {
    @Environment(GameState.self) private var game
    @State private var showSettings = false

    var body: some View {
        ZStack {
            switch game.phase {
            case .home: HomeView()
            case .intro: IntroView()
            case .room: RoomView()
            case .memory(let item): MemoryView(item: item)
            case .suitcase: SuitcaseView()
            case .closingSuitcase: ClosingSuitcaseView()
            case .ending: CeilingView()
            }
        }
        .transition(.opacity)
        .animation(.easeInOut(duration: 0.5), value: game.phase)
        .environment(\.openSettings, OpenSettingsAction { showSettings = true })
        .sheet(isPresented: $showSettings) {
            SettingsSheet()
        }
    }
}

/// Lets any screen open the settings sheet without owning its state.
struct OpenSettingsAction {
    let action: () -> Void
    func callAsFunction() { action() }
}

extension EnvironmentValues {
    @Entry var openSettings = OpenSettingsAction {}
}

#Preview {
    RootView()
        .environment(GameState())
        .environment(AudioManager())
}
