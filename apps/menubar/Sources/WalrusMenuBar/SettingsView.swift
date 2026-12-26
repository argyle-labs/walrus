import MenuBarCore
import SwiftUI

struct SettingsView: View {
    let orca: Orca
    @State private var endpoint = ""
    @State private var token = ""

    var body: some View {
        Form {
            TextField("orca address", text: $endpoint)
            SecureField("API token", text: $token, prompt: Text(Keychain.token() == nil ? "orca auth token create" : "stored in Keychain"))
            Button("Save") {
                orca.endpoint = endpoint.isEmpty ? Orca.defaultEndpoint : endpoint
                if !token.isEmpty { Keychain.setToken(token) }
                token = ""
                Task { await orca.refresh() }
            }
        }
        .padding()
        .frame(width: 420)
        .onAppear { endpoint = orca.endpoint }
    }
}
