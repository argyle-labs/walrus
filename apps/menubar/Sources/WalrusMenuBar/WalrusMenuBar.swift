import AppKit
import MenuBarCore
import SwiftUI

@main
struct WalrusMenuBar: App {
    @State private var orca = Orca()

    var body: some Scene {
        MenuBarExtra {
            QuickActions(orca: orca)
        } label: {
            Image(systemName: "circle.fill")
                .foregroundStyle(orca.health.color)
                .task { await orca.poll() }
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
        case .ok: "Mesh healthy"
        case .warn: "Mesh degraded"
        case .problem: "Mesh has problems"
        case .unreachable: "orca unreachable"
        }
    }
}
