import SwiftUI

@main
struct CaffeinateToggleApp: App {
    @State private var state = AppState()

    var body: some Scene {
        MenuBarExtra {
            MenuView(state: state)
        } label: {
            // Vorgerendertes NSImage: SwiftUI-Views im MenuBarExtra-Label werden
            // auf die Breite beim ersten Rendern festgelegt und abgeschnitten,
            // sobald mehrere Icons aktiv sind.
            Image(nsImage: StatusIcon.compose(state.activeSymbolNames))
        }
        .menuBarExtraStyle(.window)
    }
}
