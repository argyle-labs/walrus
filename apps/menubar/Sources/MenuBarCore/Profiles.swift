import Foundation
import Observation

@MainActor
@Observable
public final class Profiles {
    private static let activeKey = "activeProfile"

    public let installed: Orca
    public let dev: Orca
    private let defaults: UserDefaults

    public var active: Profile {
        didSet { defaults.set(active.rawValue, forKey: Self.activeKey) }
    }

    public init(defaults: UserDefaults = Variant.defaults) {
        self.defaults = defaults
        installed = Orca(profile: .installed, defaults: defaults)
        dev = Orca(profile: .dev, defaults: defaults)
        active = defaults.string(forKey: Self.activeKey).flatMap(Profile.init) ?? .installed
    }

    public var current: Orca { orca(for: active) }

    public func orca(for profile: Profile) -> Orca {
        switch profile {
        case .installed: installed
        case .dev: dev
        }
    }

    public func start() {
        installed.start()
        dev.start()
    }
}
