import SwiftUI

@main
struct CaffeinateToggleApp: App {
    @State private var state = AppState()

    var body: some Scene {
        MenuBarExtra {
            MenuView(state: state)
        } label: {
            let symbols = state.activeSymbolNames
            if symbols.isEmpty {
                Image(systemName: Symbol.sleep)
            } else {
                HStack(spacing: 2) {
                    ForEach(symbols, id: \.self) { symbol in
                        Image(systemName: symbol)
                    }
                }
            }
        }
        .menuBarExtraStyle(.window)
    }
}
