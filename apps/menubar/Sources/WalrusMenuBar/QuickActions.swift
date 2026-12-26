import AppKit
import MenuBarCore
import SwiftUI

struct QuickActions: View {
    let orca: Orca

    var body: some View {
        Text(orca.health.title)
        ForEach(orca.errors, id: \.self) { Text($0) }
        Divider()
        Button("Open peacock") { open("") }
        Button("Problems (\(orca.problems))") { open("systems") }
        Button("Actions (\(orca.pendingActions))") { open("actions") }
        Button("Wake…") {}
            .disabled(true)
        Text("Wake waits for plan.apply in OrcaKit's client")
        Divider()
        Button("Refresh") { orca.refresh() }
        SettingsLink { Text("Settings…") }
        Button("Quit") { NSApp.terminate(nil) }
    }

    private func open(_ path: String) {
        guard let url = orca.peacockURL?.appending(path: path) else {
            show("The peacock address in Settings is not an https address.")
            return
        }
        NSWorkspace.shared.open(url)
    }

    private func show(_ message: String) {
        let alert = NSAlert()
        alert.messageText = "walrus"
        alert.informativeText = message
        NSApp.activate()
        alert.runModal()
    }
}
