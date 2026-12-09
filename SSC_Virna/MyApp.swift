import SwiftUI

@main
struct MyApp: App {
    init() { Fonts.registrar() }

    var body: some Scene {
        WindowGroup { ContentView() }
    }
}
