import SwiftUI

@main
struct CaffeinateToggleApp: App {
    @State private var state = AppState()

    var body: some Scene {
        MenuBarExtra {
            MenuView(state: state)
        } label: {
            Image(nsImage: state.statusIcon)
        }
        .menuBarExtraStyle(.window)
    }
}
