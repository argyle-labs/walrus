import AppKit
import MenuBarCore
import SwiftUI

@main
struct WalrusMenuBar: App {
    @State private var profiles: Profiles

    init() {
        Keychain.removeLegacyToken()
        let profiles = Profiles()
        profiles.start()
        _profiles = State(initialValue: profiles)
    }

    var body: some Scene {
        MenuBarExtra {
            QuickActions(profiles: profiles)
        } label: {
            HStack(spacing: 2) {
                Image(systemName: Variant.isDev ? "hammer.circle.fill" : "circle.fill")
                    .foregroundStyle(profiles.current.health.color)
                if profiles.active == .dev {
                    Text("DEV")
                }
            }
        }
        Settings {
            SettingsView(profiles: profiles)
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
