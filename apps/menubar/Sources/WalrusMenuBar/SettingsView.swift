import MenuBarCore
import SwiftUI

struct SettingsView: View {
    let profiles: Profiles

    var body: some View {
        TabView {
            ForEach(Profile.allCases, id: \.self) { profile in
                ProfileSettings(orca: profiles.orca(for: profile))
                    .tabItem { Text(profile.title) }
            }
        }
        .frame(width: 460)
    }
}

struct ProfileSettings: View {
    let orca: Orca
    @State private var api = ""
    @State private var peacock = ""
    @State private var token = ""
    @State private var status: String?

    var body: some View {
        Form {
            TextField("orca API address", text: $api)
            TextField("peacock address", text: $peacock)
            SecureField("API token", text: $token, prompt: Text(orca.hasToken ? "stored in Keychain" : "from `orca auth token create` on that orca"))
            Button("Save") {
                do {
                    try orca.save(api: api, peacock: peacock, token: token)
                    token = ""
                    status = "Saved."
                } catch {
                    status = orca.message(error)
                }
            }
            if let status {
                Text(status)
            }
        }
        .padding()
        .onAppear {
            api = orca.apiAddress
            peacock = orca.peacockAddress
        }
    }
}
