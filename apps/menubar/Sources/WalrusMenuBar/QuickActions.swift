import AppKit
import MenuBarCore
import SwiftUI

struct QuickActions: View {
    let orca: Orca

    var body: some View {
        Text(orca.health.title)
        if let error = orca.lastError {
            Text(error)
        }
        Divider()
        Button("Open peacock") { open("") }
        Button("Problems (\(orca.problems))") { open("systems") }
        Button("Actions (\(orca.pendingActions))") { open("actions") }
        Menu("Wake…") {
            if orca.asleep.isEmpty {
                Text("Nothing asleep")
            }
            ForEach(orca.asleep) { member in
                Button(member.name) { Task { await wake(member) } }
            }
        }
        Divider()
        Button("Refresh") { Task { await orca.refresh() } }
        SettingsLink { Text("Settings…") }
        Button("Quit") { NSApp.terminate(nil) }
    }

    private func open(_ path: String) {
        guard let url = orca.peacockURL?.appending(path: path) else { return }
        NSWorkspace.shared.open(url)
    }

    private func wake(_ member: AsleepMember) async {
        do {
            let plan = try await orca.planWake(member.id)
            guard confirm("Wake \(member.name)?", plan) else { return }
            try await orca.wake(member.id)
        } catch {
            NSAlert(error: error).runModal()
        }
    }

    private func confirm(_ title: String, _ plan: String) -> Bool {
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = plan
        alert.addButton(withTitle: "Run")
        alert.addButton(withTitle: "Cancel")
        NSApp.activate()
        return alert.runModal() == .alertFirstButtonReturn
    }
}
