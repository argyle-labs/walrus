import Foundation

/// The two orcas this Mac runs: the installed rc/stable one and a dev one that may join and leave the mesh.
public enum Profile: String, CaseIterable, Sendable {
    case installed
    case dev

    public var title: String {
        switch self {
        case .installed: "Installed"
        case .dev: "Dev"
        }
    }

    public var keychainAccount: String {
        switch self {
        case .installed: "orca-token"
        case .dev: "orca-token-dev"
        }
    }

    public var apiKey: String { key("api") }
    public var peacockKey: String { key("peacock") }

    /// The dev orca has no well-known address; it stays unconfigured until one is entered.
    public var defaultEndpoint: String? {
        switch self {
        case .installed: "https://orca.scottkey.me"
        case .dev: nil
        }
    }

    private func key(_ name: String) -> String {
        switch self {
        case .installed: name
        case .dev: "dev.\(name)"
        }
    }
}
