import Foundation
import MenuBarCore
import Testing

@MainActor
struct ProfileTests {
    private func scratchDefaults() -> UserDefaults {
        let suite = "walrus.tests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        return defaults
    }

    @Test func profilesUseDistinctStorage() {
        #expect(Profile.installed.keychainAccount != Profile.dev.keychainAccount)
        #expect(Profile.installed.apiKey != Profile.dev.apiKey)
        #expect(Profile.installed.peacockKey != Profile.dev.peacockKey)
    }

    @Test func addressesStaySeparate() {
        let defaults = scratchDefaults()
        defaults.set("https://dev.example", forKey: Profile.dev.apiKey)
        let profiles = Profiles(defaults: defaults)
        #expect(profiles.dev.apiAddress == "https://dev.example")
        #expect(profiles.installed.apiAddress == "https://orca.scottkey.me")
    }

    @Test func devStartsUnconfigured() {
        let profiles = Profiles(defaults: scratchDefaults())
        #expect(profiles.dev.apiAddress == "")
        #expect(throws: MenuBarError.self) { try profiles.dev.save(api: "", peacock: "", token: "") }
    }

    @Test func activeProfilePersists() {
        let defaults = scratchDefaults()
        Profiles(defaults: defaults).active = .dev
        let reloaded = Profiles(defaults: defaults)
        #expect(reloaded.active == .dev)
        #expect(reloaded.current.profile == .dev)
    }
}
