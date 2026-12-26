import AppKit
import MenuBarCore
import SwiftUI

@main
struct WalrusMenuBar: App {
    @State private var orca: Orca

    init() {
        let orca = Orca()
        orca.start()
        _orca = State(initialValue: orca)
    }

    var body: some Scene {
        MenuBarExtra {
            QuickActions(orca: orca)
        } label: {
            HStack(spacing: 2) {
                Image(systemName: Variant.isDev ? "hammer.circle.fill" : "circle.fill")
                    .foregroundStyle(orca.health.color)
                if Variant.isDev {
                    Text("DEV")
                }
            }
        }
        Settings {
            SettingsView(orca: orca)
        }
    }
}

extension MeshHealth {
    var color: Color {
        switch self {
        case .ok: .green
        case .warn: .yellow
        case .problem: .red
        case .unreachable: .gray
        }
    }

    var title: String {
        switch self {
        case .ok: "Every system is healthy"
        case .warn: "A system has gone stale"
        case .problem: "A system can't be reached"
        case .unreachable: "orca can't be reached"
        }
    }
}
