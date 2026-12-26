import AppKit
import MenuBarCore
import SwiftUI

struct QuickActions: View {
    @Bindable var profiles: Profiles

    private var orca: Orca { profiles.current }

    var body: some View {
        Picker("orca", selection: $profiles.active) {
            ForEach(Profile.allCases, id: \.self) { profile in
                Text("\(profile.title): \(profiles.orca(for: profile).health.title)").tag(profile)
            }
        }
        .pickerStyle(.inline)
        Divider()
        Text("\(orca.profile.title): \(orca.health.title)")
        ForEach(orca.errors, id: \.self) { Text($0) }
        Divider()
        Button("Open peacock") { open("") }
        Button("Problems (\(orca.problems))") { open("systems") }
        Button("Actions (\(orca.pendingActions))") { open("actions") }
        Button("Wake…") {}
            .disabled(true)
        Text("Wake isn't available yet")
        if orca.profile == .dev {
            Divider()
            Button("Dev: join mesh") {}
                .disabled(true)
            Button("Dev: leave mesh") {}
                .disabled(true)
            Text("Mesh join for dev needs a newer orca")
        }
        Divider()
        Button("Refresh") { orca.refresh() }
        SettingsLink { Text("Settings…") }
        Button("Quit") { NSApp.terminate(nil) }
    }

    private func open(_ path: String) {
        guard let url = orca.peacockURL?.appending(path: path) else {
            show("The \(orca.profile.title) peacock address in Settings is not an https address.")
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
