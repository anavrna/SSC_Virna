import SwiftUI

@main
struct MyApp: App {
    @State private var game = GameState()
    @State private var audio = AudioManager()

    init() { Fonts.register() }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(game)
                .environment(audio)
        }
    }
}
